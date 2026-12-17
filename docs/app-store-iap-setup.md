# App Store Connect — 16 Non-Consumable IAP Setup Plan

> **Purpose:** Copy-paste checklist to create all 16 ClassSpark v1.1 In-App Purchases in App Store Connect when you're ready for Sandbox TestFlight / App Store release.  
> **App Store Category:** Education (Teacher Productivity Tool — **do NOT select Made for Kids**; Age Rating `4+`).  
> **Privacy Policy URL:** `https://github.com/vicks1981/classSpark/blob/main/docs/privacy-policy.md`

---

## 1. Prerequisites in App Store Connect (One-Time)
1. **Agreements, Tax, and Banking:** Make sure your **Paid Apps Agreement** is Active (required before StoreKit products return live prices in TestFlight/Production).
2. **App Store Small Business Program:** Enroll at `developer.apple.com/app-store/small-business-program/` to qualify for the **15% commission** instead of 30%.
3. **Family Sharing:** Turn **On** for each Non-Consumable IAP (matches `familyShareable: true` in `ClassSpark.storekit`).

---

## 2. All 16 Non-Consumable IAPs to Create
In **App Store Connect → ClassSpark Classroom Prompts → Monetization → In-App Purchases → `+` → Non-Consumable**:

### Grade-Band Bundles (3 × \$4.99)
| Product ID | Reference Name | Price (USD) | Display Name | Description |
| :--- | :--- | :---: | :--- | :--- |
| `com.classspark.bundle.prek` | Complete Pre-K & K Bundle | **\$4.99** | Complete Pre-K & K Bundle | Unlocks all 4 Pre-K & Kindergarten Spark Packs (36 sparks). |
| `com.classspark.bundle.grades12` | Complete Grades 1-2 Bundle | **\$4.99** | Complete Grades 1-2 Bundle | Unlocks all 4 Grades 1-2 Spark Packs (36 sparks). |
| `com.classspark.bundle.grades35` | Complete Grades 3-5 Bundle | **\$4.99** | Complete Grades 3-5 Bundle | Unlocks all 4 Grades 3-5 Spark Packs (36 sparks). |

### Pre-K & Kindergarten Packs (4)
| Product ID | Reference Name | Price (USD) | Display Name | Description |
| :--- | :--- | :---: | :--- | :--- |
| `com.classspark.pack.prek.indoor` | Pre-K Indoor Play | **\$0.99** | Wiggle & Giggle Indoor Play | 8 joyful indoor recess movement and giggle games for Pre-K & K. |
| `com.classspark.pack.prek.calm` | Pre-K Cozy Calm | **\$0.99** | Cozy Calm & Little Breaths | 8 gentle reset and soothing transition sparks for Pre-K & K. |
| `com.classspark.pack.prek.letters` | Pre-K ABC & Rhymes | **\$1.99** | ABC, Rhymes & Sound Play | 10 zero-prep letter, rhyme, and phonics play sparks for Pre-K & K. |
| `com.classspark.pack.prek.numbers` | Pre-K Count & Shapes | **\$1.99** | Count, Sort & Shape Games | 10 playful early-math counting and shape sparks for Pre-K & K. |

### Grades 1–2 Packs (4)
| Product ID | Reference Name | Price (USD) | Display Name | Description |
| :--- | :--- | :---: | :--- | :--- |
| `com.classspark.pack.g12.indoor` | Grades 1-2 Indoor Recess | **\$0.99** | Rainy Day Indoor Recess | 8 classroom-safe indoor recess favorites for Grades 1-2. |
| `com.classspark.pack.g12.calm` | Grades 1-2 Calm-Down | **\$0.99** | Calm-Down & Reset | 8 gentle afternoon mindfulness and transition sparks for Grades 1-2. |
| `com.classspark.pack.g12.phonics` | Grades 1-2 Phonics Fun | **\$1.99** | Sight Words & Phonics Fun | 10 playful reading, rhyming, and phonics game sparks for Grades 1-2. |
| `com.classspark.pack.g12.math` | Grades 1-2 Math Facts | **\$1.99** | Math Facts & Number Talks | 10 active mental-math and counting teamwork sparks for Grades 1-2. |

### Grades 3–5 Packs (4)
| Product ID | Reference Name | Price (USD) | Display Name | Description |
| :--- | :--- | :---: | :--- | :--- |
| `com.classspark.pack.g35.indoor` | Grades 3-5 Indoor Strategy | **\$0.99** | Indoor Recess Strategy Games | 8 clever, zero-prep indoor recess games for Grades 3-5. |
| `com.classspark.pack.g35.mindful` | Grades 3-5 Focus Reset | **\$0.99** | Focus Reset & Chill Breaks | 8 low-cringe focus, stretch, and calm-down resets for Grades 3-5. |
| `com.classspark.pack.g35.stem` | Grades 3-5 STEM Sprints | **\$1.99** | Quick STEM & Logic Sprints | 10 brain-teasing math, science, and engineering sparks for Grades 3-5. |
| `com.classspark.pack.g35.writing` | Grades 3-5 Story Sparks | **\$1.99** | Story Sparks & Wordplay | 10 quick creative writing, vocabulary, and improv sparks for Grades 3-5. |

### Cross-Elementary Seasonal Pack (1)
| Product ID | Reference Name | Price (USD) | Display Name | Description |
| :--- | :--- | :---: | :--- | :--- |
| `com.classspark.pack.seasonal.winter` | Winter & Holiday Fun | **\$0.99** | Winter & Holiday Fun | 10 joyful, inclusive December & winter sparks for all Elementary grades. |

---

## 3. App Review Screenshot & First Submission Notes
- **Review Screenshot:** Each IAP requires one Review Screenshot (just take a screenshot of the `SparkStoreSheet` showing that pack/bundle — you can reuse the same store screenshot across packs in the same band!).
- **Review Notes:** Mention clearly: *"ClassSpark is a teacher productivity tool designed for adult elementary educators. No login required. All Spark Packs are one-time non-consumable unlocks with free 3-spark previews and Restore Purchases."*
- **Attach to First Release:** On your first App Store submission, scroll to the **In-App Purchases and Subscriptions** section on the v1.1 version page and attach all 16 IAPs so Apple reviews them together with the binary.
- **Keep Your Wife Free:** TestFlight purchases are always free in Sandbox — and once live on the App Store, generate free **Promo Codes** (App Store Connect → Services → Promo Codes) for the bundles/packs to unlock them permanently on her App Store install.

---

## 4. Testing Tip: Local `.storekit` vs. TestFlight Sandbox
- **Xcode local runs (`⌘R`):** Automatically use `ClassSpark/Resources/ClassSpark.storekit` (zero App Store Connect setup needed; instant test purchases).
- **TestFlight / Release archives:** Automatically ignore `.storekit` and talk to Apple's real Sandbox / Production StoreKit servers — so create the 16 IAPs above before archiving a TestFlight build meant to test live StoreKit purchases.
