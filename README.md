# Sastra LLM 🕉️

A Duolingo-style, guided **spiritual learning app for kids (6–14)** built on the
four pillars **Learn · Explore · Listen · Sadhana**. Interactive lessons,
gamified streaks/XP, a conversational AI, story audio, and daily practice.

> Mobile app in **Flutter** · API in **FastAPI + PostgreSQL** · the conversational
> chatbot is a **separate teammate service** integrated through a pluggable seam.

```
vedyam_app/
├── backend/    FastAPI service (auth, content, progress, quiz, chat proxy, sadhana)
├── mobile/     Flutter app (Android + web)
├── docker-compose.yml   local full stack (api + postgres)
└── PLAN.md     roadmap & phases
```

---

## 1. Run the backend

### Option A — quick (SQLite, no Docker)
```bash
cd backend
python -m venv .venv
.venv/Scripts/activate            # Windows  (source .venv/bin/activate on mac/linux)
pip install -r requirements.txt
python -m app.seed.seed_data      # creates sastra.db + seed content
uvicorn app.main:app --reload --port 8077
```
API docs: <http://127.0.0.1:8077/docs>

### Option B — Docker (Postgres, prod-like)
```bash
docker compose up --build
```
This starts Postgres + the API (auto-seeds on boot) on port 8077.

**Demo login** (after seeding): `test@kid.com` / `pass1234`, or register a new one.

---

## 2. Run the mobile app

```bash
cd mobile
flutter pub get

# Android emulator (reaches host via 10.0.2.2 — the built-in default):
flutter run

# Web / desktop (point at localhost):
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8077
```

Build artifacts:
```bash
flutter build apk --release      # Android APK
flutter build web                # static web bundle (build/web)
```

---

## 3. Integrating the real chatbot

The conversational AI is owned by a teammate. The backend calls it through one
seam — `backend/app/chat_client.py`. Set two env vars and it's wired in; until
then a child-safe stub responder keeps Explore & Revise fully working.

```
CHAT_SERVICE_URL=https://<teammate-service>/chat
CHAT_SERVICE_API_KEY=<key>
```
Expected response JSON: `{ "reply": "...", "suggestions": ["...", "..."] }`
(the client also accepts `message`/`content`). The app sends
`{ message, history[], context{} }`.

---

## 4. Deploy

### Backend → Render (Docker + managed Postgres)
`backend/render.yaml` is a blueprint: it provisions a free Postgres and a web
service, auto-generates `SECRET_KEY`, and wires `DATABASE_URL`.
1. Push this repo to GitHub.
2. Render → New → Blueprint → pick the repo → apply.
3. Set `CHAT_SERVICE_URL` / `CHAT_SERVICE_API_KEY` when the chatbot is ready.
   (Railway/Fly.io work the same way using the Dockerfile.)

### Mobile
- **Android:** `flutter build apk --release --dart-define=API_BASE_URL=https://<your-api>`
  → upload to Play Console (internal testing track first).
- **Web demo:** `flutter build web --dart-define=API_BASE_URL=https://<your-api>`
  → host `build/web` on Vercel/Netlify/Firebase Hosting.

---

## Tech stack
Flutter · Riverpod · go_router · dio · google_fonts · flutter_animate · confetti
· FastAPI · SQLModel · PostgreSQL/SQLite · JWT (python-jose) · Docker.

See [PLAN.md](PLAN.md) for architecture, data model, and the phased roadmap.
