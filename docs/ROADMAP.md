# Cairn: implementation roadmap

Build in thin, testable slices. After every phase there is an installable APK
that the friends can try. Never start a phase before the previous one works on a
real phone.

## Who does what

| Who | Can do | Cannot do |
| --- | --- | --- |
| **Claude (with GitHub and Supabase connected)** | create the repo, push commits and branches, open PRs and issues, read CI check results; create a Supabase project, run migrations and SQL, read tables, advisors and logs, read the project URL and anon key | run or compile Flutter, install or test the app on a device, add GitHub Actions secrets, push tags or create releases, change Supabase dashboard settings (auth options), generate the signing key |
| **You** | add GitHub secrets, generate and back up the signing key, change Supabase auth settings, create tags, install and test APKs, give feedback | n/a |
| **Agents (coding)** | write code in PRs following `AGENTS.md` | skip CI or the docs |

Because nothing can be compiled in the chat, **CI is the compiler**. Every PR
runs format, analyze and tests, and the result is read before merging.

## Phase 0: before any code

Goal: accounts, project and pipeline ready.

1. Create the private GitHub repo `cairn` and push these docs. (Claude) **Done.**
2. Create a new Supabase project, run `supabase/schema.sql`, and note the project
   URL and anon key. Check security advisors afterwards. (Claude) **Done.**
3. In the Supabase dashboard, Authentication, Providers, Email: turn **off**
   "Confirm email" so friends can sign up without a mail server. (You)
4. Generate the signing key and add the 6 GitHub secrets listed in
   `docs/RELEASE.md`. (You)
5. Scaffold the Flutter project with the one-time workflow
   `.github/workflows/bootstrap-flutter.yml` (run it once from the Actions tab,
   then merge the `scaffold/flutter` branch). (Claude and You)
6. Add `ci.yml` (format, analyze, test on every PR). **Done.**

Done when: repo exists, schema is live, secrets are set, an empty app builds in CI.

## Phase 1: foundation (`v0.1.0-alpha.1`)

Goal: the pipeline works end to end with a nearly empty app.

- Theme tokens, bundled Inter font, dark `ThemeData` from an explicit `ColorScheme`
- App shell with `go_router` and the bottom bar (placeholder tabs)
- Supabase initialization from `--dart-define`
- `analysis_options.yaml` with strict settings
- Shared widgets: `CairnButton`, text field, `StatusIcon`

Done when: tagging `v0.1.0-alpha.1` produces an APK that installs on a phone and
shows the themed shell.

## Phase 2: accounts and rooms (`v0.2.0-alpha.1`)

Goal: two people can sign in and share a room.

Screens, in order:

1. Splash and redirect (decides auth, room gate or Today)
2. Sign up (name, email, password)
3. Log in
4. Room gate (create room, or join with invite code)
5. Settings (basic): display name, invite code with copy button, log out

Done when: two phones, two accounts, both inside one room, and a stranger account
cannot read the room's data (check with a third account).

## Phase 3: the core loop, text only (`v0.3.0-alpha.1`)

Goal: plan a day and tick it off. This is the heart of the app.

Screens and parts, in order:

1. Today screen: my tasks, friend's tasks, empty state
2. Add task sheet (text only)
3. Status cycling on the task row (pending, done, partial, missed), optimistic
4. Task detail: edit title, delete
5. Two-lane day bar
6. Pull to refresh and refresh on app resume

Done when: both friends add tasks and see each other's progress within a
refresh, with no jank.

## Phase 4: photos (`v0.4.0-alpha.1`)

Goal: add a sticky-note photo to a task.

1. Image picker (camera and gallery)
2. Compress and thumbnail in an isolate (about 300 KB, 400 px thumbnail)
3. Upload to the private bucket, save paths on the task
4. Thumbnails in the task row, signed-URL full image in task detail
5. Failure handling: retry, and a task is still saved if the photo fails

Done when: a photo from a real camera shows for the friend, and storage use per
photo is under about 350 KB including the thumbnail.

## Phase 5: review and history (`v0.5.0-alpha.1`)

Goal: close the day and look back.

1. Review screen: day summary, note, mood, save
2. History: day picker, read-only day view for me or a friend
3. Copy unfinished tasks to today (one tap)

Done when: a full day (plan, tick, review) works, and last week can be browsed.

## Phase 6: reminders (`v0.6.0-alpha.1`)

Goal: the app nudges you without a server.

1. Notification permission flow (Android 13+) with a short explanation
2. Morning and night local notifications (default 8:00 and 21:00)
3. Reminder times in Settings
4. Reschedule after reboot and after a time change

Done when: both reminders fire on a real phone with the app closed, including
after a restart.

## Phase 7: polish and hardening (`v1.0.0`)

1. Empty, loading and error states on every screen, with proper copy
2. 1.3x font scale and a screen-reader pass
3. Profile-mode performance pass against the budgets in `docs/ENGINEERING.md`
4. App icon (three stones) and launcher name
5. Security pass: Supabase advisors, RLS tests with a non-member account
6. Backup: export my tasks and reviews to a file (free plan has no backups)
7. One week of real use with the friends, then fix what annoys

Done when: a week of daily use produces no crashes and no "I forgot to check"
failures, then tag `v1.0.0`.

## Page order at a glance

| # | Page | Phase |
| --- | --- | --- |
| 1 | Splash and redirect | 2 |
| 2 | Sign up | 2 |
| 3 | Log in | 2 |
| 4 | Room gate | 2 |
| 5 | Settings | 2 (basic), 6 (reminders) |
| 6 | Today | 3 |
| 7 | Add task sheet | 3 (text), 4 (photo) |
| 8 | Task detail | 3 (edit), 4 (photo) |
| 9 | Review | 5 |
| 10 | History | 5 |

## Rules for every phase

- One feature branch and PR per item. CI must be green before merge.
- Update the docs in the same PR if behavior or rules change.
- Test with two real accounts on two real phones before tagging.
- Tag only from `main`. Alpha tags until v1.0.0.

## After v1.0.0 (ideas, not commitments)

Streaks and a weekly summary, reactions on a friend's task, app lock,
on-device OCR for sticky notes, a study timer.
