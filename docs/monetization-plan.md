# ClassSpark — Elementary Monetization & Multi-Grade Plan

> **Branch:** `feature/multi-grade-store`  
> **Strategy:** Single Xcode project & repo (`ClassSpark`), free core app + **\$0.99 / \$1.99** non-consumable Spark Packs + **\$4.99 Grade-Band Bundles** (no lifetime pass for now), focused on **Elementary (Pre-K & K, Grades 1–2, Grades 3–5)**.

---

## 1. Project Structure
- **Single Xcode project (`ClassSpark.xcodeproj`)** — all scheduling, notifications, Watch actions, timers, streaks, charts, widgets, and pack infrastructure stay shared.
- Keep your wife unlocked for free via TestFlight Internal (sandbox purchases are free) or App Store Promo Codes.

## 2. Elementary Grade Bands
- **Pre-K & Kindergarten (`earlyChildhood`, Ages 4–6):** 24 free starter sparks + 4 paid packs + \$4.99 bundle.
- **Grades 1–2 (`earlyElementary`, Ages 6–8):** 30 free starter sparks + 4 paid packs + \$4.99 bundle.
- **Grades 3–5 (`upperElementary`, Ages 8–11):** 24 free starter sparks + 4 paid packs + \$4.99 bundle.
- Multi-select supported for specials teachers (Art, Music, PE, Library) who teach across Elementary grades.

## 3. StoreKit 2 Product Catalog (16 Non-Consumable IAPs)

### Grade-Band Bundles (\$4.99 each — unlocks all 4 packs for that band)
- `com.classspark.bundle.prek` — **Complete Pre-K & K Bundle** (\$4.99)
- `com.classspark.bundle.grades12` — **Complete Grades 1–2 Bundle** (\$4.99)
- `com.classspark.bundle.grades35` — **Complete Grades 3–5 Bundle** (\$4.99)

### Individual Packs (\$0.99 Mini/Seasonal · \$1.99 Subject/Skill)
- **Pre-K & K:** `prek.indoor` (\$0.99), `prek.calm` (\$0.99), `prek.letters` (\$1.99), `prek.numbers` (\$1.99)
- **Grades 1–2:** `g12.indoor` (\$0.99), `g12.calm` (\$0.99), `g12.phonics` (\$1.99), `g12.math` (\$1.99)
- **Grades 3–5:** `g35.indoor` (\$0.99), `g35.mindful` (\$0.99), `g35.stem` (\$1.99), `g35.writing` (\$1.99)
- **All Elementary Seasonal:** `seasonal.winter` — *Winter & Holiday Fun* (\$0.99)

## 4. Guardrails & App Store Compliance
- **Export lock on Store-purchased packs:** User-created custom sparks remain freely shareable via `.classspark` AirDrop/Messages; StoreKit-purchased packs cannot be exported as raw files.
- **Education category (Teacher Tool), NOT Kids Category:** Age rating `4+`, zero student data, 100% on-device.
- **Small Business Program:** Enroll for 15% Apple commission.
