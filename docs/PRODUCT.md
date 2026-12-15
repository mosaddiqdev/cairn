# Cairn: product

## Name

**Cairn** (say "kairn"). Tagline: *Say what you'll do. Own what you did.*

A cairn is a small stack of stones that walkers add to, one at a time, to mark
the way. That is the app: each finished task is a stone, each day adds to the
pile, and friends can see the trail the other has built.

How the name was chosen, following common naming advice for apps: one short
word (5 letters, 1 syllable, well under the 11 characters that truncate on a
phone home screen), evocative rather than descriptive, a real word with no
creative misspelling, and broad enough to grow beyond "study" later.

Android package id: `app.cairn.study`.

Backups if it is ever taken: **Tandem** (two people moving together),
**Pace** (keeping pace with a friend), **Dusk** (the evening review).

For a private APK there is no conflict. Only check for naming clashes if the
app is ever published to the Play Store.

## App icon

Three stacked stones as a simple geometric mark: three rounded shapes of
decreasing width, in near-white on charcoal (`#131415`). No gradient, no glow.
Provide an Android adaptive icon (foreground and background layers).

## Users and loop

Users: the owner and a few close friends. Everyone trusts each other, so the app
optimizes for low friction, not for moderation.

The daily loop:

1. **Morning**: add today's tasks (type, or photo of a note). Reminder at 8:00.
2. **Day**: tick tasks as done, partial, or missed. See the friend's progress.
3. **Night**: write a short review. Reminder at 21:00.
4. **Next day**: unfinished tasks can be copied forward with one tap.

## Scope

### v1 (build this)

- Sign up and log in (email and password), display name
- Create a room, get an invite code, join a room by code
- Today screen: my tasks and my friends' tasks, with the two-lane day bar
- Add a task by text, by camera photo, or from the gallery
- Set status: pending, done, partial, missed
- End-of-day review: free note and a 1 to 5 mood, with a summary of the day
- Past days: browse any earlier day for me or a friend
- Local reminders (morning and night), times editable in settings
- Pull to refresh, plus refresh when the app returns to the foreground

### Later (do not build yet)

- Streaks and a weekly summary
- Reactions or comments on a friend's task
- Biometric or PIN app lock
- OCR of sticky-note photos (on device)
- Study timer

### Out of scope

- Live chat, public profiles, ads, payments, iOS, web, Play Store release

## Screens

1. Auth (log in, sign up)
2. Room gate (create room, or enter code), shown only when the user has no room
3. Today (main tab)
4. Add task (bottom sheet)
5. Task detail (photo full screen, status, edit, delete)
6. Review (end of day)
7. History (day picker, then the same layout as Today, read-only)
8. Settings (name, reminder times, invite code, log out)

Navigation: bottom bar with Today, History, Settings.

## Data model

Full SQL, policies and storage rules are in `supabase/schema.sql`.

- `profiles`: id (= auth user id), display_name
- `rooms`: id, name, invite_code (unique)
- `room_members`: room_id, user_id
- `tasks`: id, room_id, user_id, day, title, photo_path, thumb_path, status, position
- `reviews`: room_id, user_id, day, note, mood (primary key is all three of room, user, day)

Rules:

- `day` is a calendar date in the user's local time zone, chosen by the client.
  Never derive "today" from UTC on the server.
- A user can create, edit and delete only their own tasks and reviews.
  Friends can read them.
- Creating and joining rooms go through the `create_room` and `join_room`
  database functions, because non-members cannot read the `rooms` table.
- Photos live in the private `task-photos` bucket under
  `{room_id}/{user_id}/{uuid}.jpg`, with a small thumbnail next to it.
  They are shown through short-lived signed URLs.

## Photo rules

- Resize on device before upload: longest edge 1600 px, JPEG quality 80,
  target under 300 KB.
- Also upload a 400 px thumbnail. Lists show the thumbnail only.
- The free plan has 1 GB of file storage, so compression is required, not optional.

## Copy and tone

Plain, short, sentence case. Describe what happens. See "Writing" in
`docs/DESIGN.md`.
