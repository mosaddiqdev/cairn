# Cairn: engineering

How to write code that stays fast, small and readable. Read before writing any code.

## Principles

1. **Simple beats clever.** Pick the most boring solution that works.
2. **Delete before adding.** The best change removes code.
3. **Measure, don't guess.** Performance claims need a profile-mode run.
4. **One way to do each thing.** Match the existing pattern before inventing one.

## Architecture

Feature-first folders. No layer-first dumping grounds.

```
lib/
  main.dart
  app.dart                  # MaterialApp.router, theme, providers bootstrap
  core/
    theme/                  # tokens, ThemeData (see DESIGN.md)
    widgets/                # shared UI used by 2+ features
    supabase/               # client setup, typed table helpers
    notifications/          # local reminder scheduling
    utils/                  # small pure helpers (dates, image compression)
  features/
    auth/
    rooms/
    tasks/                  # data/ (repository), state/ (providers), ui/
    review/
    history/
    settings/
test/                       # mirrors lib/
```

Per feature: `ui/` (widgets), `state/` (Riverpod providers), `data/` (repository
talking to Supabase). UI never calls Supabase directly. Repositories return plain
Dart models, not raw maps.

Rules:

- Models are small immutable classes written by hand (`final` fields, `copyWith`,
  `fromMap`). No code generation in v1: it slows builds and hides logic.
- Dependencies point one way: `ui` to `state` to `data`.
- A file over about 300 lines, a widget `build()` over about 80 lines, or a
  function over about 40 lines is a signal to split.
- No global mutable state, no singletons outside Riverpod.

## Performance (the codebase must stay fast)

Flutter is fast by default; the framework's guidance is to avoid common pitfalls.
Follow these:

**Rebuild only what changes**

- Use `const` constructors everywhere possible. Enable `flutter_lints` so the
  analyzer reminds you.
- Split large widgets by how they change. `setState` rebuilds the whole subtree
  below it, so keep it low in the tree and keep it small.
- Prefer small `StatelessWidget` classes over helper methods that return widgets.
- With Riverpod, watch the narrowest value: `ref.watch(p.select((s) => s.x))`,
  not the whole object. Split state by concern (tasks, review, settings).

**Never do heavy work in `build()`**

- No sorting, filtering, parsing, date math or image work inside `build()`.
  Compute in the provider or repository and expose the result.
- No network or database calls from `build()`.

**Lists and images**

- Use `ListView.builder` (or `SliverList.builder`) for any list that can grow.
  Never `ListView(children: items.map(...).toList())` for dynamic data.
- Give list items stable keys (`ValueKey(task.id)`).
- Lists show **thumbnails** only. Full images load only in the detail view.
- Cache network images. Set `cacheWidth` or `cacheHeight` so images decode at the
  size shown, not full resolution.
- Compress and resize before upload (see PRODUCT.md). Do it in an isolate
  (`compute`) so the UI thread never janks.
- Avoid `Opacity`, `ShaderMask`, `ColorFilter` and `saveLayer`-triggering
  widgets in scrolling lists. Avoid intrinsic-size widgets in lists.

**Data access**

- Select only the columns you need. Filter on the server by `room_id` and `day`.
  Never download a whole table and filter on the device.
- Fetch one day at a time. Paginate History.
- Indexes exist for every filter column (see `schema.sql`).
- Use optimistic updates for status taps: update the UI first, then write, and
  roll back with an error message if the write fails.
- No realtime subscriptions in v1. Use pull to refresh and refetch on app resume.
  If realtime is added later, use one channel per room, scoped to one day.
- Do not poll on a timer.

**Startup**

- Initialize only what the first screen needs. Defer notification setup and
  anything else until after the first frame.
- Cold start target: first frame in under 2 seconds on a mid-range phone.

**Budgets (check before release)**

- 60 fps scrolling in profile mode on a real device
- Release APK under 25 MB
- No jank frames while adding a task or marking one done

Always profile in **profile mode** (`flutter run --profile`) with Flutter
DevTools. Debug mode numbers are meaningless.

## Dependencies

Allowed core set: `flutter_riverpod`, `go_router`, `supabase_flutter`,
`flutter_local_notifications` (plus `timezone`), `image_picker`,
`flutter_image_compress` or the `image` package, `cached_network_image`,
`intl`, `flutter_lints`.

Anything else needs a one-line justification in the PR: what it does, why the
standard library or Flutter cannot, and its maintenance status. Check pub.dev
for recent releases and Android support. Fewer dependencies means faster builds,
a smaller APK and fewer breakages.

## Code quality

Write code a human can review in a minute.

**Do**

- Name things by what they mean (`pendingTasks`, not `list2`).
- Keep functions single-purpose. Return early to avoid nesting.
- Handle errors where they can be acted on. Show a useful message in the UI.
- Add a comment only to explain *why* something non-obvious is done.
- Test pure logic (day boundaries, status cycling, image size math) with unit tests.

**Don't** (common AI-generated code smells)

- Don't leave dead code, unused imports, commented-out blocks or `TODO`s.
- Don't write comments that restate the code.
- Don't create abstractions with a single use (base classes, generic
  "managers", service locators, factories with one product).
- Don't wrap everything in try/catch that swallows errors. Never an empty `catch`.
- Don't duplicate helpers. Search the repo first.
- Don't use `dynamic`, `!` null assertions as a shortcut, or `late` to dodge design.
- Don't add configurability nobody asked for.
- Don't copy large snippets without understanding them. If you can't explain a
  line, rewrite it.

**Analyzer**: `analysis_options.yaml` includes `package:flutter_lints/flutter.yaml`
and enables `strict-casts`, `strict-inference` and `strict-raw-types`. CI fails on any issue.

## Security

- Row Level Security on every table and on storage (`schema.sql`).
- Only the anon key ships in the app, passed with `--dart-define`.
  Never `service_role`.
- Validate input lengths on the client, and enforce them in the database too.
- Photos are private and shown through signed URLs.
- Log nothing sensitive. No `print`; use a tiny logger that is silent in release.

## Notifications

- Schedule with `flutter_local_notifications` and the `timezone` package.
- Use inexact scheduling so no exact-alarm permission is needed.
- Request the notification permission (Android 13+) at a sensible moment, with a
  one-line explanation, not on first launch.
- Reschedule after reboot and after the user changes reminder times.

## Testing

- `flutter test` runs in CI on every push and before every release.
- Unit tests for pure logic. A few widget tests for the task row and add-task sheet.
- Manual check on a real device before tagging a release (see `RELEASE.md`).

## Git

- Small branches, conventional commits, squash merge.
- CI must pass before merge.
