# Cat Feeder — Clean Architecture Migration (Design Spec)

**Date:** 2026-05-30
**Status:** Approved for planning
**Scope:** Flutter app only. Device/firmware out of scope (IoT impact *foreseen and documented*, not implemented).
**Reference (read-only, never modified):** `URewards-Software-Development-Services/notes_app` — used purely to learn the clean-architecture pattern.

---

## 1. Goal & Context

The cat feeder app currently lives entirely in a single 516-line `lib/main.dart`: UI, state (`setState`), and Firebase Realtime Database (RTDB) calls are all mixed together. There is no login, and the RTDB is world-readable/writable.

The `pubspec.yaml` already declares the clean-architecture toolkit (`get_it`, `injectable`, `flutter_bloc`, `go_router`, `json_serializable`, `build_runner`) but none of it is wired up.

This migration:

1. Restructures the app into **clean architecture** (mirroring `notes_app`'s layering).
2. Makes the **data layer swappable via `.env`** behind a stable interface (Firebase remains the only *real* implementation now; a `fake` implementation ships for dev/tests).
3. Adds a **Firebase Auth account system** as an app-level gate.
4. Improves **secrets hygiene / safety** (config out of source, secure storage, typed error boundary).
5. Defers **UI fixes** to an optional later phase.
6. Documents **realtime-cloud alternatives** (AWS IoT Core, Appwrite, Cloudflare) for future learning and a possible second data-source implementation.

### Decisions locked during brainstorming

- **Backend strategy:** Abstract now, **Firebase only** as the real backend. `.env` switches config + a `fake` data source. A second real cloud can be added later without touching domain/UI.
- **Security:** Add **full user auth** (Firebase Authentication) plus secrets hygiene.
- **Device scope:** **App only.** Document the new per-user paths/auth the firmware *would* need — do not change firmware.
- **Migration method:** **Incremental strangler (Approach B)** targeting the full notes_app-style end state. App stays runnable at every step.
- **Data model:** **Unchanged paths** (`cat_feeder/...`) so the device keeps working. No `users/{uid}/` restructure in this effort.
- **Cloud learning focus:** AWS IoT Core + Appwrite/Cloudflare.

---

## 2. Target Architecture & Folder Layout

Three layers per feature. Dependencies point **inward only**: `presentation → domain ← data`. The `domain` layer knows nothing about Firebase or Flutter.

```
lib/
  main.dart                     # thin: load .env, init Firebase, configure DI, runApp
  app.dart                      # MaterialApp + go_router + auth-gated routes
  core/
    config/
      app_config.dart           # typed view of .env values
      flavor.dart               # Environment enum: dev / prod
    di/
      injection.dart            # get_it + @InjectableInit
      injection.config.dart     # GENERATED (build_runner)
    error/
      failures.dart             # Failure types (domain-facing)
      exceptions.dart           # Exception types (data-facing)
    result/
      result.dart               # Result<T> = Success | Failure (no throwing across layers)
    usecases/
      usecase.dart              # abstract UseCase<Out, Params> + NoParams
    storage/
      secure_storage.dart       # wraps flutter_secure_storage (sensitive local state)
    router/
      app_router.dart
  features/
    auth/
      data/
        datasources/  auth_remote_data_source.dart (abstract) · firebase_auth_data_source.dart (impl)
        models/        user_model.dart
        repositories/  auth_repository_impl.dart
      domain/
        entities/      app_user.dart
        repositories/  auth_repository.dart (abstract)
        usecases/      sign_in.dart · sign_up.dart · sign_out.dart · watch_auth_state.dart
      presentation/
        bloc/          auth_bloc.dart · auth_event.dart · auth_state.dart
        pages/         login_page.dart · register_page.dart
    feeder/
      data/
        datasources/
          feeder_remote_data_source.dart    # ABSTRACT — the swap seam
          firebase_feeder_data_source.dart  # impl #1 (real, Firebase RTDB)
          fake_feeder_data_source.dart      # impl #2 (in-memory; DATA_SOURCE=fake / tests)
        models/        schedule_model.dart · feed_event_model.dart   (json_serializable)
        repositories/  feeder_repository_impl.dart
      domain/
        entities/      schedule.dart · feed_event.dart
        repositories/  feeder_repository.dart (abstract)
        usecases/      feed_now · watch_schedules · add_schedule · toggle_schedule · delete_schedule · watch_history
      presentation/
        bloc/          feed_control_bloc · schedule_bloc · history_bloc   (each event/state)
        pages/         home_page.dart
        widgets/       feed_now_card · schedule_list · history_list
```

### Key adaptation vs. notes_app

`notes_app` is REST + `dio` + token refresh (`fresh`). This app is **Firebase realtime streams**. Therefore:

- The abstract `FeederRemoteDataSource` exposes **`Stream<...>`** for schedules/history (not one-shot fetches), plus command methods (`feedNow`, `addSchedule`, `toggleSchedule`, `deleteSchedule`).
- The repository converts data-layer streams/exceptions into domain `Stream`s and `Result`s.
- Where notes_app uses `dio`/`fresh`, this app uses `firebase_auth` + `firebase_database` — **same shape, different transport.**

The entire feeder is **one feature with three blocs** (not three features), since all parts share one data source and one DB subtree — matching how notes_app keeps one feature with multiple blocs.

Where notes_app's ceremony does not pay off at this app's size (e.g. multiple redundant mapper layers), we fold it down and call it out in the plan rather than copying boilerplate verbatim.

---

## 3. Data-Layer Swap Seam + `.env` Config

### The seam

Nothing above the data layer ever names "Firebase." Concrete implementations are chosen **once, in DI**, from `.env`.

```
presentation(bloc) → usecase → FeederRepository(abstract) → FeederRemoteDataSource(abstract)
                                                                 ├── FirebaseFeederDataSource  (DATA_SOURCE=firebase)
                                                                 └── FakeFeederDataSource       (DATA_SOURCE=fake)
```

Swapping Firebase → another cloud later = write one new `XyzFeederDataSource implements FeederRemoteDataSource`, register it, flip one env var. No UI, bloc, usecase, or repository changes.

### `.env` files

Use `flutter_dotenv`. Templates committed; real values gitignored.

```
.env.example   # committed: keys with blank/placeholder values (documentation)
.env.dev       # gitignored: real dev values
.env.prod      # gitignored: real prod values
```

Loaded in `main.dart` before DI. `AppConfig` exposes typed getters; DI reads `AppConfig` to pick implementations.

Proposed keys:

```
APP_ENV=dev                 # dev | prod  -> flavor.dart
DATA_SOURCE=firebase        # firebase | fake -> selects FeederRemoteDataSource impl
FIREBASE_DB_URL=...         # RTDB url
FIREBASE_API_KEY=...        # + remaining firebase_options fields
LOG_LEVEL=debug
```

### Selection in DI

Use `injectable` `@Environment` tags + a registration module: `DATA_SOURCE=firebase` binds `FirebaseFeederDataSource`; `=fake` binds the in-memory one (offline dev + deterministic tests, like notes_app's `fake_notes_api.dart`).

### Security / "safe" pieces in this layer

1. **Secrets out of source.** Firebase config moves from the checked-in `firebase_options.dart` into `.env*` (gitignored), read at runtime — or injected at release build with `--dart-define`. `.env.example` documents keys without values.
2. **`flutter_secure_storage`** (`core/storage`) for sensitive local state (Keychain/Keystore-backed). Never `SharedPreferences` for secrets.
3. **Result/Failure boundary.** Data-layer exceptions never escape raw; the repository maps them to typed `Failure`s, so the UI cannot leak stack traces and handles errors predictably.

> **Honest caveat (recorded so it is not over-trusted):** a Flutter app is a *client*. Values shipped in the binary (`.env` / `--dart-define`, including the Firebase API key) are **extractable** — they are not truly secret. The real protection for data is **Firebase Security Rules + Auth** (Section 4), not hiding the key. `.env` here buys clean config-swapping and keeping values out of *source control*, not client-side secrecy.

---

## 4. Auth (App-Level Gate), Security Rules & Data Model

### Auth feature

- **Method:** Firebase Authentication, **email/password** (+ optional **anonymous** sign-in, upgradeable to a real account later).
- **Domain:** `AppUser { uid, email, isAnonymous }`; usecases `signIn`, `signUp`, `signOut`, `watchAuthState` (`Stream<AppUser?>`).
- **Data:** `AuthRemoteDataSource` (abstract) → `FirebaseAuthDataSource` (impl). Session handled by the Firebase SDK; nothing sensitive persisted by us except via `secure_storage` if needed.
- **Presentation:** `AuthBloc` drives `LoginPage` / `RegisterPage`. `go_router` redirect gates the app: unauthenticated → `/login`; authenticated → `/home`. The router listens to `watchAuthState`.
- This is purely an **app concern** and touches nothing on the device.

### Data model — UNCHANGED

Keep existing paths exactly as the firmware expects:

```
cat_feeder/feeder_control/feed_now   (bool)
cat_feeder/schedules/{id}            { time, isEnabled, label, created_at }
cat_feeder/history/{id}              { timestamp, action, status, label }
```

The migration **wraps** these in the clean-architecture data layer; it does **not** move them. **No `users/{uid}/` restructure.** Device untouched.

### Security Rules & IoT foresight (flagged, not built)

The one place app decisions can affect the device is **RTDB Security Rules**. Today the DB is world-open and the device reads it unauthenticated. If rules are locked to `auth != null`, the device must also authenticate or it stops working.

For **this** migration, choose one (decide at implementation time; default = keep device working):

- **Option A (default for now):** Leave rules permissive enough that the existing device keeps reading, while the app still requires login for humans. Lowest risk to the running device.
- **Option B:** Give the device a **dedicated Firebase account** (anonymous or email/pass) so rules can require `auth != null`. Requires a one-time firmware change (out of scope here) — document it.

### Future phase — true per-user/per-device isolation (out of scope)

If later you want data partitioned (e.g. `devices/{deviceId}/...` with user access grants), the **firmware impact** is:

- Device must read/write the new path instead of `cat_feeder/...`.
- Device must authenticate (dedicated account / custom token) to satisfy locked rules.
- A mapping of users → devices must exist (e.g. `users/{uid}/devices/{deviceId}`).

This is documented for foresight only and is **not** part of this migration.

---

## 5. Migration Phases (Approach B — Always Runnable)

Each phase leaves the app building and behaving like today. Old `main.dart` code is retired only as each slice lands.

- **Phase 0 — Scaffolding.** Add deps (`flutter_dotenv`, `flutter_secure_storage`, a Result type — `dartz` or hand-rolled). Create `core/` (config, di, error, result, usecases, storage, router). Wire `injectable` + `build_runner`. Load `.env`. App still runs the old screen.
- **Phase 1 — Auth feature.** `auth` data/domain/presentation; login/register; `go_router` gate. Old home becomes the post-login screen.
- **Phase 2 — Feeder data seam.** `FeederRemoteDataSource` (abstract) + `FirebaseFeederDataSource` + `FakeFeederDataSource`; `FeederRepository` + impl; models; DI selects impl from `DATA_SOURCE`. No UI change yet — repository sits behind the old screen.
- **Phase 3 — Feeder blocs.** Replace `setState`/direct-`_database` logic with `FeedControlBloc`, `ScheduleBloc`, `HistoryBloc` reading the repository. Extract widgets (`feed_now_card`, `schedule_list`, `history_list`).
- **Phase 4 — Retire monolith.** `main.dart` becomes thin (init + DI + runApp); `app.dart` owns MaterialApp/router. Delete dead code.
- **Phase 5 — Tests.** Unit-test usecases + repository (using `FakeFeederDataSource`); bloc tests with `bloc_test`; a couple of widget tests.

### Behavior-parity acceptance checks (verified each relevant phase)

- **Feed Now:** sets `feeder_control/feed_now = true`, resets to `false` after ~500ms, with a 5-second button cooldown.
- **Schedules:** sorted by `time` ascending; add (time picker + label dialog) writes `{time, isEnabled, label, created_at}`; toggle flips `isEnabled`; delete confirms then removes.
- **History:** sorted by `timestamp` descending; capped at 10 displayed; success/error status icon.

---

## 6. Optional UI Fixes (Deferred Phase)

Optional; only after the architecture lands. Backlog:

- **Loading / error / empty states tied to real async** — proper `loading / loaded / error` bloc states + `SnackBar` on failure.
- **Robust date/time formatting** — replace brittle `substring(11)` / `toString().substring(0,16)` with `intl` `DateFormat`.
- **Feed Now feedback** — success/failure confirmation after the write.
- **Theming consolidation** — move scattered hard-coded colors (`Colors.grey[50]`, `Colors.red[400]`, …) into `ThemeData`/color scheme; enable dark mode.
- **Accessibility/polish** — semantics labels on icon buttons, larger tap targets.

None are required for the migration.

---

## 7. Appendix — Realtime Cloud Learning (Not Built Now)

Documented so you can practice and later plug one in behind `FeederRemoteDataSource`. Changing cloud always changes firmware — a device-impact line is noted for each.

### 1. AWS IoT Core — production-grade IoT

- **What:** Managed **MQTT** broker + **Device Shadows** (synced desired/reported JSON state — ideal for `feed_now` and schedules) + rules engine.
- **Fit:** How real IoT products are built; `feed_now` becomes a shadow desired-state the device reconciles. Most resume-relevant.
- **Sign up / create:** AWS account (card required). In IoT Core: create a **Thing**, generate **device certificates**, attach an **IoT policy**, note the **ATS endpoint**. App talks MQTT-over-WebSocket with Cognito/IAM creds.
- **Cost:** 12-month free tier; pay-as-you-go after (tiny at hobby scale, not subscription-free forever).
- **Seam fit:** `AwsIotFeederDataSource implements FeederRemoteDataSource` — subscribe to shadow/topic streams, publish commands.
- **Device impact:** firmware uses an MQTT client + certs + shadow reconciliation instead of the Firebase SDK.

### 2a. Appwrite — open-source Firebase alternative

- **What:** Auth + Databases + **Realtime subscriptions** (WebSocket) + Functions. Appwrite Cloud (generous free tier, no card) or self-host (Docker).
- **Fit:** Closest 1:1 mental swap for Firebase — collections for schedules/history, Realtime channels replace RTDB `onValue`. Could replace Firebase Auth later too.
- **Sign up / create:** Appwrite Cloud account → create Project → Database + Collections (schedules, history) + a control doc → endpoint/API keys. Or `docker run` to self-host.
- **Seam fit:** `AppwriteFeederDataSource implements FeederRemoteDataSource`.
- **Device impact:** firmware uses Appwrite's REST/Realtime client.

### 2b. Cloudflare (Workers + Durable Objects + WebSockets) — modern edge realtime

- **What:** A Durable Object holds feeder state; clients connect via WebSocket; generous free tier, no card for free plan.
- **Fit:** Great for learning edge/serverless realtime, but **you build the protocol yourself** (more DIY than Appwrite).
- **Sign up / create:** Cloudflare account → enable Workers → `wrangler` CLI → deploy a Worker + Durable Object → WebSocket endpoint.
- **Seam fit:** `CloudflareFeederDataSource implements FeederRemoteDataSource`.
- **Device impact:** firmware needs a WebSocket/HTTP client speaking your custom protocol.

### Learning steer

- **AWS IoT Core** — teaches the real-world IoT model (MQTT + shadows); most complex, most industry-relevant.
- **Appwrite** — gentlest path, most direct Firebase swap.
- **Cloudflare** — most "build-it-yourself"; best for edge/serverless, least IoT-conventional.

---

## 8. Out of Scope

- Firmware/device code changes (documented only).
- `users/{uid}/` or `devices/{deviceId}/` data restructure.
- Building a second real cloud backend (only the `fake` impl ships now).
- UI fixes (Section 6) unless explicitly pulled in.
