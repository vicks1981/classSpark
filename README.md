# ClassSpark

An iOS 17+ **SwiftUI & SwiftData** first-grade classroom prompt app inspired by `HourlyFitness` — scheduling randomized hourly learning, teamwork, movement, and creative sparks across the school day with interactive **iPhone & Apple Watch notifications** (`Done`, `Roll Again`, `Skip`), a read-aloud **Teacher Prompt Card** with a built-in countdown timer, custom classroom activities, weekend-aware school-day streaks, Swift Charts analytics, and Home/Lock Screen widgets.

## Features

- **30 Zero-Prep First-Grade Sparks** across 3 categories:
  - **Teamwork & Kindness** (10 prompts) — Compliment Spark, Silent Line-Up, Partner Mirror, Group Statue, and more.
  - **Movement & Brain Breaks** (10 prompts) — Animal Parade, Freeze Statue, Shake-Out Countdown, Balloon Breathing, and more.
  - **Creative & Storytelling** (10 prompts) — Pass the Story, 30-Second Squiggle, Sound Effects Story, Silly Invention, and more.
- **Ready-to-Call-Out Teacher Card:** Read-aloud instructions, quick mood filter (`Any Mix`, `Teamwork`, `Movement`, `Creative`), built-in countdown timer with haptics, **Roll Again**, and one-tap **Done!**.
- **School-Day Hourly Prompts:** 4-day rolling schedule firing between `:00` and `:15` of each school hour (default **Mon–Fri, 8:00 AM–3:00 PM**), plus a **No School / Pause Rest of Today** toggle and an **Afternoon Classroom Wrap-Up**.
- **Interactive iPhone & Apple Watch Actions:** Tap **Done** to log in the background, **Roll Again** for a fresh prompt, or tap the notification banner to open directly to that Spark Card and timer.
- **Weekend-Aware Class Streak & Swift Charts Dashboard:** Tracks consecutive school days without breaking streaks over weekends, displays **Today / This Week / This Month** totals and **By Category / Daily Trend** charts, and supports CSV export.
- **Custom Classroom Sparks & Offline Spark Packs:** Add unlimited custom activities, import themed `.classspark` / `.json` packs via **AirDrop, iMessage, Files, or Clipboard**, toggle seasonal packs on/off in one tap, and share your custom sparks with fellow teachers.
- **Starter Packs Included (`docs/packs/`):**
  - `Winter-Holiday-Fun.classspark` (10 sparks)
  - `Rainy-Day-Indoor-Recess.classspark` (8 sparks)
  - `Sight-Words-and-Phonics-Fun.classspark` (8 sparks)
  - `Calm-Down-and-Reset.classspark` (8 sparks)
- **Teacher Walkthrough PDF:** Printable 2-page quick-start guide in `docs/ClassSpark-Walkthrough.pdf`.
- **Home Screen & Lock Screen Widgets:** Powered by App Group `group.com.classspark.app` (`Small`, `Medium`, `Circular`, `Rectangular`, and `Inline`).

## Requirements & Running Locally

- iPhone or iPad running **iOS 17.0+** (paired Apple Watch optional)
- Xcode 15.0+
- Open `ClassSpark.xcodeproj` in Xcode, press **`⌘U`** to run `ClassSparkTests`, or **`⌘R`** to run on Simulator or device.
