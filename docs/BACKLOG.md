# Cairn: backlog

Ideas that are decided or designed but not started. Do not build these until the
roadmap reaches them or the owner asks.

## AI note scanning (after Phase 4, photos)

A photo of a handwritten note becomes a list of tasks.

**Flow** (designed in the canvas, screens "Scan a note" and "Suggested tasks"):
Add task, then Scan a note, then take or pick a photo, then a list of suggested
tasks with checkboxes. Doubtful ones are tagged "Check". A **Tasks | Note** toggle
shows the original photo. The person edits, then taps "Add N tasks". Nothing is
added without that tap.

**How it works**
- One Gemini vision request replaces OCR plus parsing. Plain OCR is poor on
  handwriting.
- The app calls a **Supabase Edge Function**, never Gemini directly. The Gemini
  key is a Supabase secret and never ships in the app or the repository.
- The function checks the caller's JWT and enforces a daily cap per person
  (for example 10 scans) with a small `scan_usage` table.
- Photos are resized on the device first (longest edge 1600 px, JPEG quality 80).
- Result shape: `{ "tasks": [{ "title", "raw", "unsure" }], "skipped_other_dates": n }`.
  `raw` is the text as written, `unsure` drives the "Check" tag, and
  `skipped_other_dates` lets the screen say "3 tasks for other days were skipped".
- Thinking level should be low or minimal: this is reading, not reasoning.

**Prompt rules that worked in testing** (v2 script, kept outside the repository):
one task per object; expand shorthand only when the meaning is clear, otherwise
keep the words and set unsure; skip headings, bare dates, doodles and items that
are crossed out or ticked; sub-items become their own tasks naming the parent
("Charges, revise"); order by margin numbers if present; tasks under a handwritten
date other than today are skipped and counted; dates printed on the page are
ignored; remove duplicates across images.

**Open questions**
- Speed. The v2 script timed out after 90 seconds on `gemini-3.8-flash` with
  thinking set to low. Measure with the `ping` mode, with thinking off, and with a
  lighter model before committing. Aim for under 20 seconds, or show clear progress.
- Free tier limits change. Check them in Google AI Studio before relying on them.
- Privacy. Free-tier requests may be used by Google to improve products. Show one
  line about it in the app and confirm in their terms.
- Rotate any API key that was ever pasted into a chat.

## Sign in with Google (designed, not started)

Shown on Log in and Sign up in the canvas, but left out of the app until it works.
It removes forgotten passwords, which matters because password reset is not built.

Needs: a Google Cloud OAuth client for Android registered with the release
keystore's SHA-1, the Google provider enabled in Supabase, and `google_sign_in`
with `signInWithIdToken`. Keep email and password as well. Use Google's official
button artwork, not the plain "G" from the mockup.

## Designed, not built

- Password reset, and the "Forgot password?" link on Log in
- Reminders section in Settings (with Phase 6, reminders)
- Task detail with status, photo and delete
- History as a month heat map with the day's tasks and review below
- Friends' full task lists
