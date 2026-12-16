# Cairn: design

Read this before building or changing any UI.

## Intent

Cairn is opened every day, twice, for under a minute. The design should feel
calm, dense, fast and precise, like a good tool, not like a landing page or a
demo. The interface gets out of the way; the tasks are the content.

## Philosophy (inspired by Linear, not copied from it)

Linear's redesigns focus on less visual noise, tight alignment, and a clearer
hierarchy at higher density. We take the same principles:

1. **Reduce noise.** Remove any border, shadow, icon or label that carries no
   information. If removing it changes nothing, remove it.
2. **Hierarchy through contrast, not decoration.** Importance comes from text
   brightness, weight and position. Not from color blocks, gradients or boxes.
3. **Alignment is the design.** One 4 pt grid. Icons, labels and text baselines
   line up across rows. Misalignment of 1 to 2 px is a bug.
4. **Density with air.** Rows are compact, but groups are separated clearly.
   Tighter than default Material, never cramped.
5. **Few variables generate everything.** The theme is built from a handful of
   tokens (base, accent, contrast, semantic colors). Never invent a one-off color.
6. **Speed is a design property.** Instant feedback, optimistic updates, no
   spinners for things that can be shown immediately.
7. **Sustained focus.** Dark, low-glare, one accent, no motion for show.

Do not copy Linear's look literally. Its style has become a template many
products share. Cairn needs its own identity, set by the signature elements below.

## Signature elements

Two memorable things. Everything else stays quiet.

**The two-lane day bar.** A thin horizontal bar pair at the top of Today and
Review: one lane for **you** (accent color) and one for **your friend** (muted
neutral). Each lane is split into one segment per task (the stones of the cairn)
and fills as tasks are completed. It shows at a glance who is ahead without any
numbers or labels. With three or more people, add one lane per person (neutral
shades), keeping "you" in the accent.

**The stone in the tab bar.** A small accent stone hangs from the top edge of the
tab bar and glides to the selected tab. It is the same stone as the day bar
segments.

Do not add other decorative or "hero" elements.

## Color

Dark only in v1. Charcoal, not pure black. Monochrome neutrals, one accent, and
semantic colors that are used only to mean something.

### Neutrals

| Token | Hex | Use |
| --- | --- | --- |
| `canvas` | `#131415` | app background |
| `surface` | `#1A1B1D` | grouped areas, tab bar |
| `raised` | `#212224` | sheets, inputs, pressed rows |
| `overlay` | `#28292C` | menus, dialogs |
| `borderSubtle` | `#2A2B2E` | dividers between rows |
| `border` | `#36373B` | input outlines, strong dividers |
| `text` | `#E8E9EB` | primary text |
| `textMuted` | `#9A9CA2` | secondary text |
| `textFaint` | `#65676D` | hints, disabled |

### Accent

| Token | Hex | Use |
| --- | --- | --- |
| `accent` | `#7C9AE6` | your lane, the tab stone, focus ring, links |
| `accentMuted` | `accent` at 16% | selected backgrounds |
| `onAccent` | `#0F1012` | text on accent fills |

The primary button is a **near-white fill (`text`) with dark text**, not an
accent fill. Accent is for state and identity ("this is you"), used sparingly.

### Semantic (status only)

| Token | Hex | Meaning |
| --- | --- | --- |
| `success` | `#4FBF8B` | task done |
| `warning` | `#E0A54A` | partial |
| `danger` | `#EF5B5B` | missed, destructive actions, errors |

Each has a muted background at 14% opacity for chips and banners.

Rules:

- Semantic colors mean status. Never use them as decoration or for branding.
- Never rely on color alone. Pair with an icon or word (check, half-circle, x).
- Pending tasks are neutral. There is no "info" color; use `accent` or neutral.
- Text contrast is at least 4.5:1 against its background.

## Typography

Two families from the same designers, chosen to work together.

- **Instrument Serif** for screen titles only (Today, History, Settings and
  similar). 32 sp, regular weight, never bold, never italic. This is the one
  place the app shows warmth.
- **Instrument Sans** for everything else: rows, buttons, labels, body. A variable
  font, used at weights 400, 500 and 600.
- Scale (sp): 12, 13, 14 (body default), 16, 20, 32. Nothing outside this scale.
- Weights: 400 body, 500 labels and rows, 600 section titles and the selected tab
  label. No 700.
- Section titles (20 sp and smaller) are Instrument Sans 600, not serif.
- Use tabular figures for counts and times (`FontFeature.tabularFigures()`).
- Sentence case everywhere. No ALL CAPS labels, no tracked-out eyebrow text.
- Both fonts are downloaded by `tool/fetch_fonts.sh`, not fetched at runtime.
- Build text styles with `CairnType.sans` and `CairnType.serif`.

## Icons

One set: **Phosphor** (`phosphoricons_flutter`).

- Regular weight at rest. **Fill** for the selected tab and for status icons.
- 20 px in rows, 24 px in bars. Never mix in Material or emoji icons.
- An icon without a visible label gets a screen-reader label.

## Spacing, shape, depth

- Spacing: multiples of 4 (4, 8, 12, 16, 24, 32). Screen padding 16.
- Radius: 6 for inputs and buttons, 10 for sheets and image thumbnails,
  full only for avatars. Do not put one radius on everything.
- Depth: **no drop shadows.** Separate layers by stepping surface color
  (`canvas`, `surface`, `raised`, `overlay`) and by 1 px borders where needed.
- Lists are rows divided by hairlines, not stacks of identical cards.

## Motion

- Motion answers an action: a tab change, a sheet opening, a task being checked,
  a lane filling.
- Small things (pressed state, icon swap, the tab stone) take 120 to 180 ms.
  Changing tab takes 260 ms. All use ease-out (`CairnMotion`). Nothing loops,
  bounces or pulses.
- No entrance animations on screen load, no staggered fade-ups, no hover-style
  effects.
- Zero duration when the system asks to remove animations (`CairnMotion.resolve`).

## Navigation

The bottom bar is custom (`CairnTabBar`), not Material's `NavigationBar`.

- Three tabs, each with an icon above a label. Labels are always visible.
- A 20 x 3 accent stone hangs from the top hairline and glides to the selected
  tab (180 ms).
- The selected tab swaps its icon from Regular to Fill with a quick fade and
  scale, and its label brightens and moves from weight 500 to 600.
- Pressing a tab scales it to 94 percent. Changing tab gives a light haptic tick.
- Tab content (`TabPages`) uses the Material **fade through** pattern, which is
  the one Material recommends for bottom navigation. The old tab fades out first
  (about 90 ms), then the new tab fades in while growing from 97 to 100 percent.
  Only the incoming tab scales. There is no sideways slide, because sliding
  suggests the tabs can be swiped between. All tabs stay alive, so scroll
  position and input are kept.
- Tapping the selected tab returns it to its first screen.

## Components

**Task row**: 48 dp minimum height. Left: status control (tap to cycle, long
press for menu). Middle: title (one line, ellipsis; two lines max in detail).
Right: small thumbnail if a photo exists. Status is shown by icon and color
together. Completed tasks dim to `textMuted`, no strikethrough animation.

**Buttons**: primary (near-white fill), secondary (`raised` fill, `border`
outline), ghost (text only), destructive (`danger` text, confirm in a sheet).
One primary per screen. Minimum touch target 48 x 48 dp.

**Inputs**: `raised` fill, `border` outline, accent focus ring. Label above,
error text below in `danger` with an icon.

**Bottom sheets**: add task, task actions. Drag handle, `raised` fill, 10 radius top.

**Empty states**: one line saying what to do plus the action. No illustrations.
Example: "No tasks yet. Add what you'll do today."

**Errors**: say what went wrong and what to do. No apologies, no vague text.
Example: "Photo didn't upload. Check your connection and try again."

## Writing

- Sentence case, plain verbs, active voice. Name things how users think.
- A button says what happens: "Save review", not "Submit".
- Keep names consistent across the flow: the button "Add task" leads to a
  confirmation that says "Task added".
- Avoid filler, exclamation marks, and cute copy.

## Avoid (the "made by AI" tells)

Do not ship any of these:

- Purple or blue-to-purple gradients, gradient text, gradient washes, glowing borders
- Glassmorphism and blurred translucent panels as a default look, including a
  floating blurred pill as the navigation bar
- A near-black background with one neon accent (acid green, vermilion)
- Stacks of identical rounded cards with the same soft grey shadow
- A single word accented in a headline; all-caps tracked eyebrow labels over every title
- Emoji or sparkles in UI or copy; "Welcome back!"-style greetings with emoji
- Meta strings joined with middle dots, labels like `WORD - fragment`, arrows
  appended to buttons
- Big number plus tiny label plus gradient "stat hero" blocks
- Fade-and-slide-up on every element, hover-style transitions everywhere
- Default Material 3 purple seed colors. Define the `ColorScheme` explicitly
- Everything centered. Left-align text; center only single-purpose empty states and auth
- Numbered markers (01, 02, 03) unless the content is truly a sequence

Self-check before finishing any screen: would this look identical in an app about
a different subject? If yes, make a more specific choice. Then remove one
decoration.

## Accessibility floor

- Touch targets at least 48 dp. Visible focus for keyboard and switch access.
- Works at 1.3x font scale without clipping or overlap.
- Status is never color-only. Screen-reader labels on icon-only controls.

## Implementation rules (Flutter)

- All tokens live in `lib/core/theme/` as constants (`CairnColors`, `CairnSpace`,
  `CairnRadius`, `CairnMotion`, `CairnType`) and one `ThemeData` built from an
  explicit `ColorScheme`. Widgets read tokens from these.
- No `Color(0x...)`, raw font sizes or raw paddings in feature code.
- Shared widgets (`TaskRow`, `DayBar`, `StatusIcon`, `CairnButton`,
  `CairnTabBar`) live in `lib/core/widgets/`. Build a shared widget only when a
  second use appears.
- Before finishing UI work, view it on a real phone, in the dark, at arm's length.
