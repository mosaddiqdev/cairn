# Cairn: instructions for AI agents

Read this file first on every task. Then read only the docs the task needs.

Cairn is a private Android app for a small group of friends (2 to 5). Each morning
everyone posts their study tasks (typed, or a photo of a sticky note). During the
day they mark tasks done. At night everyone writes a short review. Friends can
see each other's day. It is built for personal use, not for the Play Store.

## Stack (decided, do not swap without asking)

- Flutter (stable) and Dart 3, Android first
- UI library: `package:material_ui` (never `package:flutter/material.dart`)
- State: `flutter_riverpod`. Routing: `go_router`
- Backend: Supabase free plan (Auth, Postgres, Storage). No custom server
- Reminders: `flutter_local_notifications` (scheduled on the phone, no server)
- Build and distribution: GitHub Actions to a signed APK on GitHub Releases

## Docs

| File | Read it when you |
| --- | --- |
| `docs/DECISIONS.md` | want to know where the code differs from the other docs (it wins), and for the link to the approved design canvas |
| `docs/ROADMAP.md` | need to know what to build next and in what order |
| `docs/BACKLOG.md` | want ideas that are decided or designed but parked |
| `docs/PRODUCT.md` | need scope, screens, data model, naming |
| `docs/DESIGN.md` | build or change any UI |
| `docs/ENGINEERING.md` | write any code (architecture, speed, quality rules) |
| `docs/RELEASE.md` | touch CI, signing, versions or releases |
| `supabase/schema.sql` | touch the database, policies or storage |

## Non-negotiable rules

1. No secrets in the repo. Never commit keystores, `key.properties`, API keys or
   the Supabase `service_role` key. The app only ever uses the public client key.
2. Every table has Row Level Security. Only room members can read a room's data.
3. UI values (colors, spacing, radii, type) come from the theme tokens in
   `lib/core/theme/`. No hard-coded hex values or magic numbers in widgets.
4. No new dependency without a one-line justification in the PR description.
   Prefer the standard library and Flutter itself.
5. Keep it small. No speculative abstractions, no unused code, no feature the
   task did not ask for.
6. The design must not look AI-generated. Follow the design canvas and
   `docs/DESIGN.md`, including its "Avoid" list.
7. Do not edit `.github/workflows/` or signing config unless the task is about
   release work.
8. Fonts are downloaded, not committed. Run `bash tool/fetch_fonts.sh` before
   running or testing locally.

## Definition of done

A task is done only when all of these are true:

- `flutter analyze` (zero issues) and `flutter test` pass. `dart format` is
  applied (CI also fixes formatting on pull requests)
- Behavior was run on a real device or emulator, not only compiled
- New UI matches the design canvas and works at 1.3x font scale
- No new `print`, `TODO`, commented-out code or dead code
- Long lists use lazy builders, and nothing slow runs inside `build()`
- The PR description states assumptions, what changed, and how it was tested

## Working style

- One concern per PR. Conventional commit messages (`feat:`, `fix:`, `chore:`).
- If a requirement is ambiguous, pick the simplest reading, state the
  assumption in the PR, and continue. Do not stall.
- Match existing patterns before inventing new ones.
