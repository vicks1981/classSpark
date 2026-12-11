# Future Idea: Importing New Spark Packs

> Saved: 2026-12-09  
> Goal: Make it effortless to add themed 1st-grade activity bundles (e.g., *Indoor Recess*, *Sight Words*, *Math Warm-Ups*, *Seasonal / Holiday*, *Calm-Down & Mindfulness*) to ClassSpark without needing an Xcode rebuild.

---

## 1. Proposed Pack File Format (`.classspark` / `.json`)

Keep it human-readable and directly aligned with `ClassroomActivity`:

```json
{
  "packId": "indoor-recess-v1",
  "name": "Rainy Day Indoor Recess",
  "description": "10 energetic, classroom-safe activities for indoor recess.",
  "version": 1,
  "activities": [
    {
      "title": "Silent Ball",
      "category": "teamwork",
      "durationMinutes": 5,
      "instructions": "Toss a soft ball around the circle without making a sound—if everyone catches 10 in a row, the whole class wins!"
    }
  ]
}
```

---

## 2. Phased Roadmap

### Phase 1 — Wife's Classroom & Teacher Friends (Simple & Offline)
1. **AirDrop / iMessage / Files App (Primary Choice)**
   - Register a custom UTType (`.classspark`) or support `.json` via SwiftUI `.fileImporter` and `.onOpenURL`.
   - AirDrop or text a pack file → tapping it opens ClassSpark with a **Pack Preview Sheet** (*"Import 10 sparks from Rainy Day Indoor Recess?"*).
2. **Export & Share Custom Packs**
   - Let her export her own custom sparks as a `.classspark` file to AirDrop or text to fellow teachers.
3. **Optional Clipboard Paste**
   - Quick **"Import from Clipboard"** fallback inside `ActivityLibrarySheet` for pasting a pack from Notes or email.

### Phase 2 — Go-to-Market Stream (If Wife & Teacher Friends Love It)
4. **Hosted Pack Catalog (App Store / Commercial Direction)**
   - Spin up as a separate workstream if teachers adopt ClassSpark and want ongoing seasonal/subject packs.
   - Host a static `packs-index.json` (or CDN/App Store pack store) so teachers can browse and install themed packs in one tap without app rebuilds—still zero accounts and zero tracking.

---

## 3. Small Model & UI Enhancements Needed

- Add `packId: String?` and `packName: String?` to `ClassroomActivity` (backward-compatible optional fields in `Codable`).
- Allow toggling an entire pack **on/off** (great for seasonal packs like *Fall / Halloween*, *Winter*, or *End-of-Year Countdown*).
- Deduplicate on import (case-insensitive match on `title`), showing a quick summary like *"Imported 8 new sparks (2 already in your library)."*
