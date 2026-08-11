# Hello Chat

A messaging client built with Flutter, structured around Clean Architecture with a feature-first module layout.

It is a UI-and-architecture project: there is no chat server behind it. The data layer is a local, reactive, persisted store shaped deliberately like a remote one — asynchronous, latency-bearing and stream-based — so that swapping in a real backend is a change to the data layer and the DI registration, and to nothing above them.

---

## Features

- **Conversations** — live list with pinning, muting, unread counts, archive with undo, and delete behind a confirmation.
- **Search, filter, sort** — full-text search across titles and message previews; All / Unread / Groups filters; pinned-first, then most-recent ordering.
- **Threads** — day separators, consecutive-message grouping, quoted replies, copy, soft delete, and sent → delivered → read receipts.
- **Messages persist.** Sending a message updates the open thread *and* the conversation list preview from one write, and survives an app restart.
- **Contacts** — alphabetically sectioned, searchable by name or by phone number ignoring separators. Tapping a contact opens or creates their thread.
- **Call history** — with an All / Missed filter.
- **Light and dark themes**, each designed rather than inverted, plus **English and Arabic** with full RTL. Both preferences persist.
- **Responsive** — bottom navigation on phones, a navigation rail from 600dp, and content width capped so lists do not stretch on tablets.
- **Every state is handled** — loading skeletons, empty states that distinguish "nothing yet" from "nothing matched", and typed error states that only offer a retry when retrying could actually help.

---

## Architecture

Clean Architecture, organised feature-first. Dependencies point inward: `presentation → domain ← data`.

```mermaid
flowchart TD
    subgraph P[Presentation]
        UI[Pages & Widgets]
        C[Cubits + State]
    end
    subgraph D[Domain]
        E[Entities & Rules]
        UC[Use Cases]
        RC[Repository Contracts]
    end
    subgraph DA[Data]
        RI[Repository Impls]
        DS[Data Sources]
        M[Models / DTOs]
    end

    UI --> C
    C --> UC
    C --> E
    UC --> RC
    RI -.implements.-> RC
    RI --> DS
    DS --> M
    M -.maps to.-> E

    style D fill:#0f766e22,stroke:#0f766e
```

The domain layer imports no Flutter UI, no `shared_preferences`, and no JSON. It is plain Dart: entities, business rules, repository contracts, and use cases.

The arrow that matters is `RI -.implements.-> RC`. The contract lives in `domain/`, the implementation in `data/`. That inversion is what lets the current in-memory source be replaced without touching a single file above the data layer.

### Layer responsibilities

| Layer | Holds | Never holds |
|---|---|---|
| **Presentation** | Pages, widgets, cubits, UI state, localisation of failures | Business rules, storage access |
| **Domain** | Entities, validation, filtering/sorting rules, repository contracts, use cases | Flutter, JSON, storage APIs |
| **Data** | Repository implementations, data sources, DTOs, serialisation, mapping | Business rules |
| **Core** | DI, routing, theming, l10n, `Result`/`Failure`, logging, shared widgets | Feature-specific logic |

---

## Project structure

```
lib/
├── app/                       # Root widget, bootstrap, navigation shell
├── core/
│   ├── config/                # Build constants
│   ├── data/                  # RepositoryBoundary: exceptions → Results
│   ├── di/                    # Composition root (get_it)
│   ├── error/                 # Failure hierarchy, AppException
│   ├── extensions/            # BuildContext shorthands
│   ├── l10n/                  # ARB files, generated delegates, failure→copy
│   ├── logging/               # AppLogger contract + dart:developer impl
│   ├── result/                # Sealed Result<T>
│   ├── routing/               # Routes and GoRouter config
│   ├── theme/                 # Tokens, ChatColors extension, light/dark
│   ├── utils/                 # Avatar identity, timestamp formatting
│   └── widgets/               # Avatar, state views, search field, dialogs
└── features/
    ├── chat/                  # Conversations + threads
    │   ├── data/              # models, datasources, repositories
    │   ├── domain/            # entities, repositories, usecases
    │   └── presentation/      # conversations/, thread/, shared widgets
    ├── contacts/
    ├── calls/
    └── settings/
```

---

## Tech stack

| Concern | Choice | Why |
|---|---|---|
| State management | `flutter_bloc` (Cubit) | Interactions map to direct method calls; a full Bloc event log would be ceremony here. |
| Dependency injection | `get_it` | Touched only in the composition root and the router. Everything else uses constructor injection. |
| Routing | `go_router` | Declarative, typed path helpers, `StatefulShellRoute` for tabs, real unknown-route handling. |
| Persistence | `shared_preferences` | The whole store is small JSON. A database would be weight without benefit at this size. |
| Equality | `equatable` | Content-based state comparison, which is what makes Cubit's emit de-duplication work. |
| Localisation | `flutter_localizations` + ARB | Standard tooling, compile-checked keys, real plural support. |
| Testing | `flutter_test`, `bloc_test`, `mocktail` | No code generation. |

No `dartz`/`fpdart` — `Result` is ~60 lines of sealed classes. No `freezed` — `copyWith` on a handful of states did not justify a build step.

---

## Architecture decisions

**Failures carry no text.** `Failure` is a sealed hierarchy with no `message` field. The same `NetworkFailure` must read differently in English and Arabic, and differently again in a snackbar versus a full-screen view. `FailureL10n` maps type → copy at the presentation boundary. `isRetryable` lives there too, so a "Try again" button never appears on an error that retrying cannot fix.

**Use cases only where they earn their place.** The chat feature has them; contacts and calls do not. The justification is least privilege: `ChatRepository` has eleven members, and injecting the whole thing into `ThreadCubit` would hand the thread screen the ability to delete conversations. `ContactRepository` has one member and one consumer — a use case there could only forward the call. `SendMessage` exists for a second reason: it is the choke point every send must pass through, so validation cannot be bypassed by a new call site.

**`await for`, not `yield*`, in the stream boundary.** `yield*` forwards a source stream's errors directly to the output stream, bypassing the enclosing `try`/`catch`. A data-source error would have surfaced as an unhandled stream error instead of a `Failed` value. A test caught this; the fix is documented at the call site so it does not regress.

**Commands return `Result`; reads emit state.** A failed pin raises a snackbar. It does not replace a perfectly good list with an error screen. So mutation methods hand their `Result` back to the widget, which decides how to surface it; only the subscription drives screen-level state.

**One source of truth for the list.** Swipe-to-archive performs the write and then returns `false` from `confirmDismiss`. The row disappears because the repository stream re-emits without it — never because the widget removed it locally.

**Optimistic settings with rollback.** A theme tap repaints immediately, then reverts if the write fails. Waiting for the disk would feel laggy; silently keeping an unsaved preference would come back wrong on the next launch.

---

## Getting started

**Requirements** — Flutter 3.38+ / Dart 3.10+ (developed on Flutter 3.38.9, Dart 3.10.8).

```bash
flutter pub get
flutter gen-l10n      # regenerate localisations after editing any .arb file
flutter run
```

There is nothing else to configure. The app has no backend, no API keys, and no `.env` file; `lib/core/config/app_config.dart` holds the only build constants. Secret-bearing paths are git-ignored up front so that adding a backend later cannot leak one accidentally.

---

## Testing

```bash
flutter test
flutter test --coverage
```

**121 tests**, weighted toward logic that can actually be wrong:

- **Domain** — filtering, searching and sort ordering including tie-break stability; message validation at the exact length boundary; day-bucketing across midnight, month and year boundaries; avatar initials for empty, emoji-leading and Arabic names.
- **Data** — DTO → entity mapping, the last-message join, and every exception type mapping to its typed failure.
- **Cubits** — emission sequences, that filtering re-derives from cache without re-subscribing, that a retry cancels the abandoned subscription before resubscribing, and that optimistic settings roll back on a failed write.
- **Widgets** — the four list states, empty-search versus empty-inbox copy, retry shown only for retryable failures, unread badge capping, tombstones for deleted messages, send disabled on whitespace, and that a conversation row is announced as one semantics node and stays activatable through it.

---

## Code quality

`flutter analyze` reports **zero issues** under an `analysis_options.yaml` that enables `strict-casts`, `strict-inference` and `strict-raw-types`, and escalates unused code, dead code and `use_build_context_synchronously` to errors.

---

## Screenshots

| Chats | Thread | Contacts |
|---|---|---|
| _Add `docs/screenshots/chats.png`_ | _Add `docs/screenshots/thread.png`_ | _Add `docs/screenshots/contacts.png`_ |

| Dark theme | Arabic (RTL) | Tablet |
|---|---|---|
| _Add `docs/screenshots/dark.png`_ | _Add `docs/screenshots/arabic.png`_ | _Add `docs/screenshots/tablet.png`_ |

---

## Future improvements

Honest about what is not here:

- **A real backend.** No server, so no authentication, no sync, no push, and no true realtime. Delivery receipts are simulated by a timer in the data source — the one piece with no counterpart in a real system, and the first thing to delete when a server arrives.
- **Voice, media and attachments.** Deliberately absent rather than stubbed: the previous composer had emoji, attachment, camera and microphone buttons wired to empty callbacks, and controls that look enabled but ignore the tap are worse than absent ones. The same reasoning removed a drawer whose six items all did nothing.
- **Placing calls.** The call log is fixture data; there is no telephony or WebRTC layer.
- **Tablet two-pane layout.** The rail and width caps are in place, but list-plus-thread side by side is not.
- **Integration tests.** Unit and widget coverage is real; an `integration_test/` driving create → send → complete → delete is not written yet.
- **R8 minification** for release builds, and a proper keystore via `key.properties`.
- **Message pagination.** Threads load in full, which is fine at fixture scale and would not be against a server.
