export default function handler(req, res) {
  res.setHeader("Cache-Control", "no-store");
  res.setHeader("Content-Type", "application/json; charset=utf-8");
  if (req.method !== "GET") {
    return res.status(405).json({ ok: false, error: "الطريقة غير مدعومة." });
  }
  return res.status(200).json({
    ok: true,
    service: "yemen-law-ai",
    api_version: "1",
    gemini_configured: Boolean(process.env.GEMINI_API_KEY?.trim()),
    gateway_configured: Boolean(process.env.AI_GATEWAY_API_KEY?.trim()),
    free_fallback_models: [
      "nvidia/nemotron-3.5-lightning-free",
      "recursive/flint-v1.1",
      "reflection/beam-contributor",
      "stealth/glyph-cluster",
      "scaledown/toolcall"
    ],
    paid_fallbacks_enabled: false
  });
}
