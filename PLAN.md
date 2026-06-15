# Sastra LLM — Build & Deployment Plan

> Guided spiritual learning app for kids (6–14). Duolingo-style interactive,
> gamified, with 4 pillars: **Lessons, Explore, Listen, Sadhana**.

## Tech Stack

| Layer | Choice | Why |
|-------|--------|-----|
| Mobile app | **Flutter** (Dart) | Native Android/iOS + web from one codebase, rich animations |
| State mgmt | **Riverpod** | Compile-safe, testable, scales |
| Navigation | **go_router** | Declarative, deep links |
| Networking | **dio** | Interceptors for JWT |
| Backend | **FastAPI** (Python) | Fast, async, auto OpenAPI docs |
| ORM/DB | **SQLModel + PostgreSQL** | Typed models, prod-grade DB (SQLite for local dev) |
| Auth | **JWT** (access + refresh) | Stateless, mobile-friendly |
| Chatbot | **External service** (built by teammate) | We integrate via pluggable `ChatClient` (stubbed now) |
| Deploy | Backend → Docker on Render/Railway · DB → managed Postgres · App → APK + web | Easy, free-tier friendly |

## Architecture

```
vedyam_app/
├── backend/                 # FastAPI service
│   ├── app/
│   │   ├── main.py          # app factory, CORS, routers
│   │   ├── core/            # config, db, security
│   │   ├── models/          # SQLModel tables
│   │   ├── schemas/         # Pydantic request/response
│   │   ├── routers/         # auth, content, progress, quiz, chat, sadhana
│   │   └── seed/            # lesson/course/quiz content (Mahabharata etc.)
│   ├── Dockerfile
│   ├── requirements.txt
│   └── render.yaml
└── mobile/                  # Flutter app
    └── lib/
        ├── core/            # theme, router, api client, constants
        ├── features/
        │   ├── auth/
        │   ├── lessons/     # streams → courses → lessons → revise → quiz
        │   ├── explore/     # AI chat (voice-first)
        │   ├── listen/      # audio stories
        │   └── sadhana/     # daily habits, streaks, leaderboard
        └── shared/          # widgets (mascot, progress path, XP bar, streak flame)
```

## Data Model (core)

- **User** — id, email, name, age, xp, streak_count, last_active
- **Stream** — Mahabharata, Ramayana, Gita, Upanishads
- **Course** — belongs to Stream (e.g. "Dharma & Duty"), ~15 lessons, theme
- **Lesson** — belongs to Course, order, blocks (story/explanation/visual/interaction)
- **Quiz** — belongs to Course block, questions (MCQ/image/scenario)
- **Progress** — user × lesson, status (locked/available/done), score
- **SadhanaActivity** + **SadhanaLog** — chanting/meditation/reflection, daily streaks

## Unlock & Gamification Logic

- 3–4 lessons available at a time per course.
- Next block unlocks only after **Revise** (chat) + **Quiz** passed.
- XP per lesson/quiz · daily streak flame · course progress bar · completion badges.

## Phases

- [x] **Phase 0** — Repo scaffold, plan, tooling check
- [x] **Phase 1** — Backend: models, auth, content + progress + quiz APIs, seed data, Dockerized & runnable (verified end-to-end via curl)
- [x] **Phase 2** — Flutter: theme/design system, auth screens, lessons map (Duolingo path), lesson player, revise, quiz, gamification (compiles; web build OK)
- [x] **Phase 3 (UI)** — Explore (chat → pluggable chatbot seam), Listen (browse library), Sadhana (habits + streak + leaderboard)
- [ ] **Phase 3 (depth)** — Real audio playback (just_audio), voice input in Explore (speech_to_text), more seeded content for all 4 streams
- [ ] **Phase 4** — Deploy backend (Render) + DB (managed Postgres) + build APK/web; wire app to live API  *(render.yaml + Dockerfile + docker-compose ready)*
- [ ] **Phase 5** — Polish: parent dashboard, safety filters, push notifications, analytics
- [ ] **Integration** — Replace chat stub with teammate's chatbot via `CHAT_SERVICE_URL`

## Deployment Steps (target)

1. `backend/` → Docker image → Render Web Service; env: `DATABASE_URL`, `SECRET_KEY`, `CHAT_SERVICE_URL`.
2. Managed PostgreSQL (Render/Supabase/Neon) → run migrations + seed.
3. Flutter: `flutter build apk --release` (Android) and `flutter build web` (demo); set `API_BASE_URL`.
4. CI later: GitHub Actions for backend image + APK artifact.
