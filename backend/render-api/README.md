# Yemen Law OpenRouter API (Render)

A small Node.js HTTP API that keeps the OpenRouter API key on the server. The Flutter app must never contain the OpenRouter key.

## Endpoints

- `GET /` and `GET /health`: health/configuration status. These endpoints never reveal secrets.
- `POST /api/chat` or `POST /api/legal/ask`: accepts `question` (or `message`), optional `history`, optional `sources`, and optional `conversation_id`.

Example request:

```json
{
  "question": "ما شروط الطلاق؟",
  "sources": [
    {
      "law_name": "قانون الأحوال الشخصية",
      "article_number": "…",
      "article_text": "نص المادة المستخرج من قاعدة التطبيق"
    }
  ]
}
```

## Render configuration

- Runtime: Node
- Root Directory: `backend/render-api`
- Build Command: `npm install`
- Start Command: `npm start`
- Health Check Path: `/health`
- Plan: Free (cold starts apply)

Set these environment variables in Render Dashboard:

- `OPENROUTER_API_KEY`: secret key from OpenRouter (never commit it to Git).
- `OPENROUTER_MODEL`: `openrouter/free` by default. The server rejects model IDs that are not the free router or end in `:free`.
- `REQUESTS_PER_MINUTE`: optional per-IP request cap (default 15).
- `MAX_QUESTION_CHARS`: optional request/prompt length cap (set to 45000 for the app).\n- `MAX_BODY_BYTES`: optional JSON request limit (set to 98304).
- `ALLOWED_APP_VERSION`: optional exact app version check.

## Security notes

- The API key is read only from the server environment and is never returned by health checks or error responses.
- Request size, question length, history, source count, and per-IP request rate are bounded.
- The API rejects configured paid model IDs and handles payment-required responses without retrying a paid model.
- Local legal text is supplied by the app as `sources`; the server does not claim to have its own legal database.
- Per-IP throttling is a basic abuse barrier, not user authentication. For stronger per-user protection, integrate Firebase Authentication/App Check before public production use.
- Render Free services can sleep after inactivity; the first request after sleep may be delayed.
