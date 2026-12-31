# Workouts: user manual

A workout log for iPhone. Each day you add the exercises you did and log their sets (reps, and the weight for the
machines and plates). You can look back at any day in **History** and see how an exercise is trending in **Progress**.
Everything stays on the phone: there's no account, no sync and no network access.

The screenshots were taken on the iPhone Xs Max simulator, using the sets from my own log with generic notes in place of
my own, and with Today set to Tuesday 12/29/2026. The app is built for that phone's 414×896 screen, in portrait.

---

## The day screen

<img src="images/today.png" width="320" alt="Today, with five exercises logged">

The app opens on **Today**. Top to bottom:

1. **Edit** and the **gear** (Settings) at the top right,
2. the day's title and date, with **‹** and **›** beside them,
3. a pill adding up the day,
4. a card for each exercise,
5. **Add exercise**, and below it the day's notes.

The tabs at the bottom are **Today**, **History** and **Progress**. Each tab stays where you left it. Tapping the tab
you're already on takes you back to its first screen.

![The top of the day screen](images/crop-day-header.png)

Under the title is the full date. Tap it to open a calendar and go to another day (see [Other days](#other-days)). The
pill counts the day's exercises, sets and reps. Reps can have decimals, so the total can too.

![An exercise card](images/crop-card.png)

Each card shows the exercise, its equipment tag, and every set in order. Bodyweight exercises (pull-ups and dips) show
reps, with any added weight after a plus: `4.8+10` is 4.8 reps with 10 lb added. Weighted exercises show reps × lb:
`20×25` is 20 reps of 25 lb. Under the sets are the set and rep counts, and the first line of the exercise's note, if
it has one. Tap a card to open the exercise.

---

## Adding an exercise

<img src="images/add-exercise.png" width="320" alt="The Add exercise sheet">

**Add exercise** lists all ten exercises in a fixed order: Pull-ups, Barbell Squats, Hip Abduction, Dips, Lateral Raise,
Deltoid Raise, Triceps, Shrugs, Hip Thrust and Hip Abduction Crunch. Each one shows when you last did it and what you
did ("Last: Fri 12/11 — 10×145 · 10×145 · 10×145"), so you can pick up where you left off.

An exercise that's already in the day has a check and reads **Already in this workout**. Picking it again opens the
existing one rather than adding a second copy. **Cancel**, or swiping the sheet down, closes it without adding
anything.

---

## Logging sets

<img src="images/exercise.png" width="320" alt="Pull-ups, with four sets logged">

An exercise's screen has the last session at the top, the day's sets in the middle and the composer at the bottom.

![The last session](images/crop-last-session.png)

**Last** is the most recent earlier day you did this exercise, with all its sets. It's there for reference, so you
can match or beat it. If you wrote a note for the exercise that day, it's shown under the banner as **Last note**. An
exercise you've never done before has no banner.

![The composer](images/crop-composer.png)

The composer holds the next set:

- **−** and **+** under **Reps** change the reps by 1.
- **−** and **+** under the weight change it by the **weight step**, 5 lb unless you change it in
  [Settings](#settings).
- **Hold** either button to keep changing the number.
- **Tap** the number to type it. Reps take decimals (6.3), kept exactly as you type them.
- **Log set** adds the set to the list, and the composer keeps the same numbers for the next one. It stays greyed out
  until there's at least one rep.

For bodyweight exercises the weight is optional and reads **BW** when it's empty. Any weight you add is counted as
extra pounds: **+ LB**.

The composer starts from your last set of the day. On the first set of the day it starts from the first set last
time. For an exercise you've never done, it starts at 6 reps for pull-ups and dips, 8 × 115 lb for squats, and 15
reps at a starting weight for the rest.

### Changing a set

<img src="images/set-sheet.png" width="320" alt="Changing a set">

Tap a logged set to change its reps or weight, add a note to it ("Drop set", "Extra set after 1 hour"), or delete it.
**Save** keeps the changes and **Cancel** drops them. The note is shown under the set in the list.

---

## Exercise notes

<img src="images/exercise-notes.png" width="320" alt="The exercise's notes">

Under the sets, each exercise on each day has its own **Exercise notes** box, for form cues, machine settings, rest
times or how it felt. While you type, the composer moves out of the way. **Done** above the keyboard puts it back.

The note appears in two other places. The day's card shows its first line. The next time you do the exercise, it's
under the last-session banner as **Last note**, so a cue you wrote one week is in front of you the next.

---

## Day notes

<img src="images/day-notes.png" width="320" alt="The day's notes">

Below **Add exercise** is a notes box for the whole day: warmup, what you ate, sleep, energy, anything else.

---

## Rearranging and removing

<img src="images/today-edit.png" width="320" alt="Edit mode">

**Edit** puts the day in edit mode. **▲** and **▼** move an exercise up or down, and the red **−** removes it, with
its sets and notes. **Done** leaves edit mode. Moving to another day leaves it too.

---

## Other days

Every day works the same way: past days have the same cards, composer and notes as Today, and you can add and change
anything on them.

**‹** goes to the day before and **›** to the day after. Swiping right or left anywhere on the day does the same, even
when the swipe starts on a card. **›** is faded on Today, since there's no day after it. Settings can make ‹ › skip to
the nearest day with a workout instead of going one day at a time.

<img src="images/date-picker.png" width="320" alt="The date picker">

Tap the date under the title to open **Go to date**. Days with a workout have a dot, the day you're on is filled in,
and future days can't be picked. Tap a day to go there.

<img src="images/past-day.png" width="320" alt="A past day, Sunday 12/27">

A past day opened from Today has **← Today** at the top left, which brings you back to today. In History, **Log past
workout** opens the same calendar, for a workout you forgot to log on the day.

---

## History

<img src="images/history.png" width="320" alt="History">

History lists every day you logged, newest first, with each exercise and its sets. Tap a day to open it. It opens as
a normal day screen, with **← History** to go back. ‹ › and swiping still change the day there. A swipe that starts at
the very left edge of the screen goes back to History instead.

Days with no exercises and no notes aren't kept. If you add an exercise and remove it again, the day disappears from
History.

---

## Progress

<img src="images/progress.png" width="320" alt="Progress for pull-ups">

Pick an exercise from the row of chips at the top. Scroll the row sideways for the last few. Hip Abduction Crunch's
chip reads **HA Crunch**.

![The top of the Progress screen](images/crop-progress-top.png)

The card shows the latest value, and below it the change since the exercise's first session, in green when it's up
and red when it's down. The switch on the right picks what's measured:

- **Best set**: the most reps in one set that day.
- **Total**: all the day's reps added up.
- **Volume**: reps × lb, added up over the sets. Only weighted exercises have it.

<img src="images/progress-volume.png" width="320" alt="Volume for hip abduction">

The chart has a point for every session. Drag a finger across it to read any one of them. Below the chart is every
session, newest first, with its sets and value. Tap one to open that day.

The metric you pick stays picked when you switch exercises. If you pick Volume and then switch to a bodyweight
exercise, it shows Best set instead.

---

## Settings

<img src="images/settings.png" width="320" alt="Settings">

The gear at the top right of a day opens Settings. Every change applies straight away and is remembered.

- **Appearance**: four themes, which change the whole app. **Blue** is the default. **Dark** is navy with a brighter
  blue, **Drip** is dark purple and pink, and **Ember** is near-black brown with a warm orange.
- **‹ › buttons go to**: **Every day**, one day at a time, or **Workout days**, which skips to the nearest day with a
  workout. Swiping follows the same setting.
- **Weight step**: how much the weight's − and + change it, from 1 to 25 lb: in ones up to 5, then in fives.

<table>
  <tr>
    <td align="center"><img src="images/theme-dark.png" width="240" alt="Dark"></td>
    <td align="center"><img src="images/theme-drip.png" width="240" alt="Drip"></td>
    <td align="center"><img src="images/theme-ember.png" width="240" alt="Ember"></td>
  </tr>
  <tr>
    <td align="center"><b>Dark</b></td>
    <td align="center"><b>Drip</b></td>
    <td align="center"><b>Ember</b></td>
  </tr>
</table>

The theme is set here, not from the phone's light or dark mode.

---

## What the app remembers

Everything you type is saved as you type it: sets, notes and changes. There's no save button and nothing to lose by
leaving the app halfway through.

The log is a single file, `workouts.json`, in the app's own storage on the phone. Settings are kept separately. None
of it leaves the phone.

On a fresh install the app starts with a sample log, from 9/22 to 11/30/2026. Reinstalling the app from Xcode keeps
your log, but **deleting the app from the phone deletes the log** with it.

---

## If something doesn't look right

**The app won't open.** With a free Apple account, an installed app stops opening after 7 days. Connect the phone and
run it from Xcode again. Your log is kept.

**› is faded.** You're on Today, and there's no day after it.

**‹ › skip days.** **‹ › buttons go to** is set to **Workout days** in Settings. Switch it to **Every day** to step
through days without workouts too.

**Log set is greyed out.** Reps is 0 or empty. Set at least one rep.

**There's no Volume in Progress.** Pull-ups and dips are bodyweight exercises, so only Best set and Total apply.

**A day is missing from History.** Days with no exercises and no notes aren't kept. An exercise with no sets still
counts, so add one or write a note to keep the day.

**A swipe went back instead of changing the day.** On a day opened from History or Progress, a swipe that starts at
the left edge of the screen goes back. Start the swipe further in.

**Today shows the wrong day.** Check the phone's date and time. Today follows them, and moves on at midnight
even with the app open.

---

## Installing it on the phone

The app is installed from Xcode, with the phone plugged in to the Mac: open `WorkoutTracker.xcodeproj`, pick the phone
as the run destination and press ⌘R. The steps are in the [README](../README.md#running-on-the-iphone).
