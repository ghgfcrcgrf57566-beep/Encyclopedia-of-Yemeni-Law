import http from "node:http";
import { randomUUID } from "node:crypto";

const PORT = Number(process.env.PORT || 10000);
const OPENROUTER_API_KEY = (process.env.OPENROUTER_API_KEY || "").trim();
const OPENROUTER_MODEL = (process.env.OPENROUTER_MODEL || "openrouter/free").trim();
const APP_TITLE = "Yemen Law Encyclopedia";
const MAX_BODY_BYTES = 96 * 1024;
const MAX_PROMPT_CHARS = 18000;
const MAX_HISTORY_ITEMS = 8;
const MAX_HISTORY_CHARS = 9000;
const RATE_WINDOW_MS = 10 * 60 * 1000;
const RATE_MAX_REQUESTS = 30;
const requestWindows = new Map();
let activeRequests = 0;
const MAX_CONCURRENT_REQUESTS = 4;

const jsonHeaders = {
  "Content-Type": "application/json; charset=utf-8",
  "Cache-Control": "no-store",
  "X-Content-Type-Options": "nosniff",
  "Referrer-Policy": "no-referrer",
};

function sendJson(res, status, payload, requestId) {
  res.writeHead(status, {
    ...jsonHeaders,
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Headers": "Content-Type, X-App-Client",
    "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
    ...(requestId ? { "X-Request-Id": requestId } : {}),
  });
  res.end(JSON.stringify(payload));
}

function clientAddress(req) {
  const forwarded = req.headers["x-forwarded-for"];
  if (typeof forwarded === "string" && forwarded.trim()) {
    return forwarded.split(",")[0].trim().slice(0, 100);
  }
  return req.socket.remoteAddress || "unknown";
}

function isRateLimited(ip) {
  const now = Date.now();
  const prior = requestWindows.get(ip) || [];
  const recent = prior.filter((timestamp) => now - timestamp < RATE_WINDOW_MS);
  if (recent.length >= RATE_MAX_REQUESTS) {
    requestWindows.set(ip, recent);
    return true;
  }
  recent.push(now);
  requestWindows.set(ip, recent);

  if (requestWindows.size > 2000) {
    for (const [key, timestamps] of requestWindows) {
      const active = timestamps.filter((timestamp) => now - timestamp < RATE_WINDOW_MS);
      if (active.length) requestWindows.set(key, active);
      else requestWindows.delete(key);
    }
  }
  return false;
}

async function readJsonBody(req) {
  let size = 0;
  const chunks = [];
  for await (const chunk of req) {
    size += chunk.length;
    if (size > MAX_BODY_BYTES) {
      const error = new Error("حجم الطلب أكبر من الحد المسموح.");
      error.statusCode = 413;
      throw error;
    }
    chunks.push(chunk);
  }
  try {
    return JSON.parse(Buffer.concat(chunks).toString("utf8"));
  } catch {
    const error = new Error("صيغة الطلب غير صحيحة.");
    error.statusCode = 400;
    throw error;
  }
}

function normalizeMessages(body) {
  if (!body || typeof body !== "object" || Array.isArray(body)) {
    throw new Error("بيانات الطلب غير صحيحة.");
  }

  const prompt = typeof body.prompt === "string" ? body.prompt.trim() : "";
  if (!prompt) throw new Error("نص السؤال فارغ.");
  if (prompt.length > MAX_PROMPT_CHARS) {
    const error = new Error("السؤال أطول من الحد المسموح.");
    error.statusCode = 413;
    throw error;
  }

  const historyInput = Array.isArray(body.history) ? body.history : [];
  if (historyInput.length > MAX_HISTORY_ITEMS) {
    throw new Error("عدد رسائل المحادثة السابقة يتجاوز الحد المسموح.");
  }

  const messages = [{
    role: "system",
    content: [
      "أنت مساعد بحث قانوني داخل موسوعة القانون اليمني.",
      "أجب بالعربية الواضحة وبأسلوب قانوني دقيق.",
      "لا تختلق نصوص قوانين أو أرقام مواد أو أحكاماً قضائية أو مصادر.",
      "عندما تُقدّم لك مواد قانونية محلية، اعتبرها المصدر الأساسي ولا تنسب إليها ما لا تتضمنه.",
      "ميّز بين النص القانوني والشرح والاستنتاج، وصرّح بعدم اليقين عند الحاجة.",
      "لا تدّعِ أنك تحققت من إصدار قانون أو تعديله ما لم تكن البيانات المقدمة تثبت ذلك.",
    ].join("\n"),
  }];

  for (const item of historyInput) {
    if (!item || typeof item !== "object") continue;
    const role = item.role === "assistant" ? "assistant" : item.role === "user" ? "user" : null;
    const content = typeof item.content === "string" ? item.content.trim() : "";
    if (!role || !content) continue;
    if (content.length > MAX_HISTORY_CHARS) {
      throw new Error("إحدى رسائل المحادثة السابقة أطول من الحد المسموح.");
    }
    messages.push({ role, content });
  }

  messages.push({ role: "user", content: prompt });
  const temperature = Number.isFinite(Number(body.temperature))
    ? Math.max(0, Math.min(1, Number(body.temperature)))
    : 0;

  return { messages, temperature };
}

async function handleChat(req, res, requestId) {
  if (!OPENROUTER_API_KEY) {
    return sendJson(res, 503, {
      error: "لم يُضف مفتاح OpenRouter إلى إعدادات الخادم بعد.",
      code: "PROVIDER_NOT_CONFIGURED",
    }, requestId);
  }

  const ip = clientAddress(req);
  if (isRateLimited(ip)) {
    return sendJson(res, 429, {
      error: "تم تجاوز عدد الطلبات المؤقت المسموح من هذا الاتصال. حاول بعد قليل.",
      code: "LOCAL_RATE_LIMIT",
    }, requestId);
  }

  if (activeRequests >= MAX_CONCURRENT_REQUESTS) {
    return sendJson(res, 503, {
      error: "المساعد مشغول حالياً. أعد المحاولة بعد قليل.",
      code: "SERVER_BUSY",
    }, requestId);
  }

  let body;
  try {
    body = await readJsonBody(req);
  } catch (error) {
    return sendJson(res, error.statusCode || 400, { error: error.message }, requestId);
  }

  let normalized;
  try {
    normalized = normalizeMessages(body);
  } catch (error) {
    return sendJson(res, error.statusCode || 400, { error: error.message }, requestId);
  }

  activeRequests += 1;
  const startedAt = Date.now();
  try {
    const upstream = await fetch("https://openrouter.ai/api/v1/chat/completions", {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${OPENROUTER_API_KEY}`,
        "Content-Type": "application/json",
        "HTTP-Referer": process.env.PUBLIC_BASE_URL || "https://yemen-law-openrouter-api.onrender.com",
        "X-Title": APP_TITLE,
      },
      body: JSON.stringify({
        model: OPENROUTER_MODEL,
        messages: normalized.messages,
        temperature: normalized.temperature,
        max_tokens: 1800,
        stream: false,
      }),
      signal: AbortSignal.timeout(85000),
    });

    const responseText = await upstream.text();
    let data;
    try {
      data = JSON.parse(responseText);
    } catch {
      data = null;
    }

    if (!upstream.ok) {
      const providerMessage = data?.error?.message;
      const message = typeof providerMessage === "string"
        ? providerMessage.slice(0, 350)
        : "تعذر على مزود النموذج معالجة الطلب.";
      const status = upstream.status === 429 ? 429 : upstream.status >= 500 ? 503 : 502;
      console.warn(JSON.stringify({
        event: "provider_error",
        requestId,
        status: upstream.status,
        durationMs: Date.now() - startedAt,
      }));
      return sendJson(res, status, {
        error: message,
        code: upstream.status === 429 ? "PROVIDER_RATE_LIMIT" : "PROVIDER_ERROR",
      }, requestId);
    }

    const content = data?.choices?.[0]?.message?.content;
    const answer = typeof content === "string"
      ? content.trim()
      : Array.isArray(content)
        ? content.map((part) => typeof part?.text === "string" ? part.text : "").join("").trim()
        : "";

    if (!answer) {
      return sendJson(res, 502, {
        error: "أعاد مزود الذكاء الاصطناعي استجابة فارغة.",
        code: "EMPTY_PROVIDER_RESPONSE",
      }, requestId);
    }

    console.info(JSON.stringify({
      event: "chat_success",
      requestId,
      model: data?.model || OPENROUTER_MODEL,
      durationMs: Date.now() - startedAt,
    }));

    return sendJson(res, 200, {
      text: answer,
      model: data?.model || OPENROUTER_MODEL,
      provider: "openrouter",
      requestId,
    }, requestId);
  } catch (error) {
    const timeout = error?.name === "TimeoutError" || error?.name === "AbortError";
    console.warn(JSON.stringify({
      event: "upstream_failure",
      requestId,
      kind: timeout ? "timeout" : "network",
      durationMs: Date.now() - startedAt,
    }));
    return sendJson(res, 504, {
      error: timeout
        ? "انتهت مهلة انتظار النموذج. حاول مرة أخرى."
        : "تعذر الاتصال بمزود الذكاء الاصطناعي حالياً.",
      code: timeout ? "UPSTREAM_TIMEOUT" : "UPSTREAM_UNAVAILABLE",
    }, requestId);
  } finally {
    activeRequests -= 1;
  }
}

const server = http.createServer(async (req, res) => {
  const requestId = randomUUID();
  const url = new URL(req.url || "/", "http://localhost");

  if (req.method === "OPTIONS") {
    res.writeHead(204, {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Headers": "Content-Type, X-App-Client",
      "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
      "Access-Control-Max-Age": "600",
    });
    return res.end();
  }

  if (req.method === "GET" && (url.pathname === "/healthz" || url.pathname === "/api/health")) {
    return sendJson(res, 200, {
      status: "ok",
      service: "yemen-law-openrouter-proxy",
      provider: "openrouter",
      providerConfigured: Boolean(OPENROUTER_API_KEY),
      model: OPENROUTER_MODEL,
    }, requestId);
  }

  if (req.method === "POST" && url.pathname === "/api/chat") {
    return handleChat(req, res, requestId);
  }

  return sendJson(res, 404, { error: "المسار غير موجود." }, requestId);
});

server.listen(PORT, "0.0.0.0", () => {
  console.info(JSON.stringify({
    event: "server_started",
    port: PORT,
    provider: "openrouter",
    model: OPENROUTER_MODEL,
    providerConfigured: Boolean(OPENROUTER_API_KEY),
  }));
});
