# Google Play listing

Copy each block into **Grow users > Store presence > Main store listing**.

## App name (30 at most)

```
Becoming: Video Habit Tracker
```

## Short description (80 at most)

```
Build daily habits with 5-second video proof. Keep your streak and earn belts.
```

## Full description (4,000 at most)

```
Becoming is a habit tracker with proof. Pick one small habit, do it every day, film up to five seconds of it, and earn belts from white to black.

Most habit apps give you a checkbox. Becoming gives you a video diary of the person you are turning into.

HOW IT WORKS
1. Choose a small daily habit: drink water, read ten pages, go for a run, cook at home.
2. Do it. Film a short clip, pick one from your album, or just tap Done.
3. Come back tomorrow. Watch your days, your streak and your belt grow.

EARN SIX BELTS
Every habit has its own path. White on day 1, yellow on day 7, orange on day 30, teal on day 100, brown on day 365 and black on day 1,000. Only days you really did count, so each belt is earned.

A STREAK THAT FORGIVES
Life happens. Miss one day and your streak drops by one, not to zero. Miss two in a row and it starts again. Your belts and your finished days are never taken away.

SEE YOURSELF CHANGE
Play your clips back in order as a recap: the last week, your first month, your first year. Day 1 next to day 100 is hard to argue with.

MADE TO KEEP YOU GOING
• Goals of 100, 365 or 1,000 days, or your own number
• Milestones along the way, in your own words
• Up to three daily reminders: morning, afternoon and evening
• A calendar of every day you showed up
• A video or a photo each day, with a filter
• A home screen widget with your streak
• Notes for the days you want to remember
• Track several habits, and pause one when you need to
• Dark and light mode
• A small coach who is always on your side

PRIVATE BY DESIGN
No account. No ads. Your habits, notes and clips stay on your phone and are never uploaded. The app only sends crash reports and simple usage numbers, and you can turn that off. If you delete the app, your clips are deleted too, so save the ones you love to your album.

Good for a 100-day challenge, a morning routine, fitness, reading, study, practice, or any small thing you want to become good at.

Day 1 starts today. Who are you becoming?
```

## Release notes for 1.0.0

```
The first version of Becoming. Pick a small habit, film it every day, keep your streak and earn your belts.
```

## Pictures (in `store/graphics/`)

| Field | File |
|---|---|
| App icon | `icon-512.png` |
| Feature graphic | `feature-graphic.png` |
| Phone screenshots | `screenshot-1` to `screenshot-6`, in that order |
| 7-inch tablet screenshots | `tablet-7` files, in this order: 3, 4, 6, 1 |
| 10-inch tablet screenshots | `tablet-10` files, in this order: 3, 4, 6, 1 |

Filming is what makes this app different, so add two real screenshots from your phone: filming a habit, and a recap playing. Put them second and third. Only film yourself or someone who agrees to be shown.

`flutter test tool/store_graphics.dart` draws the pictures again after a redesign.

## Category and tags

- App or game: **App**
- Category: **Productivity**, a common home for habit trackers
- Tags: choose up to five that Play offers and that are true, such as habit tracker, goal setting, self-improvement, diary

## Search plan

| Search | Where it is used | Chance for a new app |
|---|---|---|
| video habit tracker, habit tracker with proof | Name, short description, first line | Best: few apps do this |
| video diary, 100-day challenge | Full description | Good |
| daily habits, streak, daily reminders | Short and full description | Medium |
| habit tracker | Name | Hard at first: large apps own it |

The last column is a judgement, not measured search data. After launch, use the search terms in Play Console's store statistics instead.

Don't add word lists or repeat keywords. Google says it can suspend apps for that and that it does not help ranking.

## After launch, in this order

1. **Keep people for a week.** Day 1, day 7 and the yellow belt matter most. If people stop on day 2, fix that before anything else.
2. **Keep crashes low.** Check Android vitals every week.
3. **Ask for honest reviews** and answer each one. Never buy, swap or reward them.
4. **Test one thing at a time** with store listing experiments: icon first, then the first screenshot, then the short description. They need visitors to give a clear answer.
5. **Bring your own visitors.** Post your own day 1, 7 and 30 clips with the store link.
6. **Translate** the listing only when the app is translated too.

### Short descriptions to test

```
Film 5 seconds a day. Watch your habits, your streak and yourself grow.
```

```
One small habit a day. Film the proof, keep your streak, earn a black belt.
```
