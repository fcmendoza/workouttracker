# workouttracker

A workout log for iPhone. Log each exercise's sets (reps and weight) on the **Today** tab, look back at any past day in **History**, and see how an exercise is trending in **Progress**.

It's a native SwiftUI build of the Claude Design prototype `Workout Tracker.dc.html` (kept in `design/`), with the same screens, palette, type and data. It starts with the full log from the prototype, 9/22 to 11/30/2026. Everything stays on the phone: there's no account, no network access and no analytics.

<table>
  <tr>
    <td align="center"><img src="notes/today-logged-iphonexsmax-ios18.png" width="200" alt="Today"></td>
    <td align="center"><img src="notes/exercise-composer-iphonexsmax-ios18.png" width="200" alt="Logging sets"></td>
    <td align="center"><img src="notes/history-iphonexsmax-ios18.png" width="200" alt="History"></td>
    <td align="center"><img src="notes/progress-pullups-iphonexsmax-ios18.png" width="200" alt="Progress"></td>
  </tr>
  <tr>
    <td align="center"><b>Today</b>: the day's exercises and totals</td>
    <td align="center"><b>Log sets</b>: last session above, steppers below</td>
    <td align="center"><b>History</b>: every workout day</td>
    <td align="center"><b>Progress</b>: one exercise's trend</td>
  </tr>
  <tr>
    <td align="center"><img src="notes/settings-drip-iphonexsmax-ios18.png" width="200" alt="Settings"></td>
    <td align="center"><img src="notes/day-drip-iphonexsmax-ios18.png" width="200" alt="A day in Drip"></td>
    <td align="center"><img src="notes/exercise-drip-iphonexsmax-ios18.png" width="200" alt="Logging sets in Drip"></td>
    <td align="center"><img src="notes/progress-drip-iphonexsmax-ios18.png" width="200" alt="Progress in Drip"></td>
  </tr>
  <tr>
    <td align="center"><b>Settings</b>: theme, ‹ ›, weight step</td>
    <td align="center" colspan="3">The <b>Drip</b> theme</td>
  </tr>
  <tr>
    <td align="center"><img src="notes/day-dark-iphonexsmax-ios18.png" width="200" alt="A day in Dark"></td>
    <td align="center"><img src="notes/progress-dark-iphonexsmax-ios18.png" width="200" alt="Progress in Dark"></td>
    <td align="center"><img src="notes/day-ember-iphonexsmax-ios18.png" width="200" alt="A day in Ember"></td>
    <td align="center"><img src="notes/history-ember-iphonexsmax-ios18.png" width="200" alt="History in Ember"></td>
  </tr>
  <tr>
    <td align="center" colspan="2">The <b>Dark</b> theme</td>
    <td align="center" colspan="2">The <b>Ember</b> theme</td>
  </tr>
</table>

For a walkthrough of every screen, see the [user manual](docs/manual.md).

## Features

- **Today**: add exercises from the list of ten (v6 added Barbell Squats; v7 moved Hip Abduction up to third and renamed Lateral Dumbbell Raise to Lateral Raise; v10 added Hip Thrust, just before Hip Abduction Crunch). Each one shows when it was last done and what you did. One that's already in the workout gets a check, and picking it again opens it. A pill at the top of the list adds up the exercises, sets and reps. **Edit** lets you remove exercises or move them up and down. There's a notes box for the day.
- **Logging sets**: the last session of that exercise sits at the top for reference, and the sets you've logged are listed below it. The bar at the bottom holds the next set: **−** and **+** change the reps by 1 and the weight by the weight step, 5 lb unless changed in Settings (hold to repeat), or tap the number to type it. It starts from your last set, or from the first set last time (for a first-ever set: 6 reps for pull-ups and dips, 8 × 115 lb for squats, 15 at a starting weight for the rest). **Log set** adds it. Tap a logged set to change it, add a note ("Extra set after 1 hour", "Drop set") or delete it.
- **Exercise notes**: each exercise on each day has its own notes box under the sets, for form cues, machine settings or how it felt. The day's card shows the first line, and the next time you do that exercise the note is shown under the last-session banner ("Last note: …"). The bar at the bottom moves out of the way while you type a note.
- **Reps accept decimals** (6.3) and are kept exactly as typed.
- **Bodyweight exercises** (pull-ups and dips) treat the weight as optional added pounds ("6+10"). Weighted ones show reps × lb ("30×100").
- **History**: every day you logged, newest first, with each exercise's sets. Tap a day to see or change it.
- **Past days**: tap the date under a day's title ("Monday, 11/30/2026 ▾") to open a calendar and go to any other day, or tap **Log past workout** in History. Days with a workout have a dot, and future days can't be picked. A past day works just like Today: add exercises, log sets, write notes. From Today, **‹ Today** takes you back.
- **Move between days**: on any workout day, tap **‹** or **›** beside the title for the day before or after, or swipe right or left anywhere on the day. The new day slides in as the old one slides out, like opening a screen; the buttons stay put. **›** is faded on today, so you can't go past it. Settings can make them skip to the nearest day with a workout instead. A swipe that starts on a card or button changes the day without opening it. On a day opened from History or Progress, a swipe from the screen's left edge still goes back.
- **Progress**: pick an exercise to see its latest value, the change since the first session, a chart and every session. The chart can show the **Best set** (the most reps in one set) or **Total** reps, and weighted exercises can also show **Volume** (reps × lb). Drag across the chart to read any session, and tap a session in the list to open that day. Hip Abduction Crunch's chip reads **HA Crunch** (from v10).
- **Settings** (the gear at the top right of a day, from v7): pick one of four themes, which changes the whole app at once: **Blue**, **Dark** (navy, with a brighter blue), **Drip** (dark purple and pink) or **Ember** (near-black browns and a warm orange, from v9; it replaced v8's Drip Alt, and a saved Drip Alt opens as Ember); whether ‹ › go to **Every day** or **Workout days** only; and the **Weight step** for the −/+ buttons, from 1 to 25 lb (in ones up to 5, then fives). The choices are remembered.
- Everything you type is saved as you type it.

## Differences from the prototype

- **Today is the real date.** The prototype was pinned to Mon 11/30/2026.
- **Sets are logged with the stepper bar**, the design's v2 choice. The prototype's other review tools (Tweaks: an inline table for entering sets, "Reset sample data") weren't built. Its other Tweaks became v7's Settings, which are built.
- **Weight step**: − and + are faded at 1 and 25 lb. The prototype just stops there.
- **No "Show last session" switch**: the prototype's Settings can hide the last-session banner; here it's always shown.
- **The calendar always has six rows**, so the sheet doesn't change height between months.
- **Log set** is greyed out until there's at least one rep. The prototype ignored the tap.
- **Swiping between days**: v6 took it out of the design; it's back here because I asked for it, doing what ‹ › do.
- **Native navigation**: swipe from the left edge to go back, and swipe sheets down to close them. Rows and cards highlight while pressed, in place of the prototype's hover colours. Tapping the tab you're on goes back to its first screen. Otherwise each tab stays where you left it.
- "1 set", not "1 sets".
- The theme is picked in Settings, not from the phone's light or dark mode. Portrait only, like the design. The launch screen is always Blue's colour.

## Target device

Built for an **iPhone Xs Max on iOS 18.7.3** (414×896 pt). The project is iPhone-only, with iOS 18.0 as the minimum. Test on the **iPhone Xs Max (iOS 18.6)** simulator.

## Running on the iPhone

1. Open `WorkoutTracker.xcodeproj` in Xcode 26.3.
2. Signing is set up for my Personal Team, with bundle ID `com.fcmendoza.WorkoutTracker`.
3. Connect the iPhone, pick it as the run destination and press ⌘R. The first install needs the developer certificate trusted on the phone: Settings → General → VPN & Device Management.
4. Press Stop in Xcode before unplugging the phone.

With a free Apple account the app stops opening after 7 days, and you need to run it from Xcode again to reinstall it. Reinstalling keeps your log, but **deleting the app from the phone deletes the log**. At most three of your own apps can be installed at once.

## Tests

`WorkoutTrackerTests` has unit tests for number parsing and formatting, the set and day summaries, dates, calendar months and the day ‹ › go to, the seed log, the weight step, the themes (and that a saved Drip Alt becomes Ember), exercise order and names, where ‹ › go with each setting, every store change (and that empty days aren't kept), saving and loading (including logs saved before exercise notes), importing an exported log, and the Progress arithmetic, checked against the numbers the prototype shows. `WorkoutTrackerUITests` logs a workout from scratch, edits a set, writes an exercise note, reorders and removes exercises, relaunches to check it was saved, goes to past days from the date picker and History and logs one, steps between days with ‹ › and by swiping (on a card too, without opening it, and with the left-edge back swipe still going back), logs squats, changes every setting (the Drip theme, workout days only, a 10 lb step) and checks they're remembered after a relaunch, picks Dark and Ember from the grid of themes, opens a day from Progress, walks through History and Progress (including Hip Thrust and the HA Crunch chip), and attaches a screenshot of each screen. Its `ManualScreenshots` test, which takes the manual's pictures, is skipped unless it's given a log (see Notes).

Run them with ⌘U in Xcode, or from the terminal:

```
xcodebuild test -project WorkoutTracker.xcodeproj -scheme WorkoutTracker \
  -destination 'platform=iOS Simulator,name=iPhone Xs Max (iOS 18.6)'
```

## Notes

- `design/` is the Claude Design export (v10: v3 added the date picker, v4 swiping between days and opening a day from Progress, v5 the ‹ › day buttons and exercise notes, v6 Barbell Squats and dropped swiping, v7 Settings, the Drip theme and the new exercise order, v8 the Dark and Drip Alt themes, v9 Ember in place of Drip Alt, v10 Hip Thrust, with a workout on 11/30, and the HA Crunch chip): open `Workout Tracker.dc.html` in a browser to try the prototype.
- `docs/manual.md` is the user manual. Its pictures in `docs/images` were taken from my own sets, with generic notes in place of mine, by `sh scripts/manual-screenshots.sh <workouts.json>`, which draws the iPhone frame round them with `scripts/frame-screenshot.swift`. The log itself isn't in the repo.
- `scripts/make-seed.sh` regenerates the starting log from the prototype. `scripts/make-icon.swift` draws the app icon.
- Open Sans and Inter are bundled from Google Fonts (SIL Open Font License).
