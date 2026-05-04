# Syllabus Survivor

**IMSA.ai Hackathon — Painkiller for executive dysfunction**

Built with SwiftUI + Liquid Glass, native Canvas LMS integration, and a local Gemma 4 model via Ollama for the "Panic Mode" survival plan generator.

---

## 📁 Project Structure

```
SyllabusSurvivor/
├── App/
│   ├── HackathonApp.swift          # @main entry point
│   └── ContentView.swift           # Auth-state router
│
├── Models/
│   └── Models.swift                # Course, Assignment, UrgencyLevel, OllamaRequest, PlanStep
│
├── ViewModels/
│   └── SyllabusViewModel.swift     # Auth + Canvas + Ollama orchestration
│
├── Theme/
│   └── DesignSystem.swift          # Colors, typography, spacing, view modifiers
│
├── Utilities/
│   ├── Services.swift              # CanvasService + OllamaService (actors)
│   └── DateHelpers.swift           # Date formatting helpers
│
├── Views/
│   ├── Components/
│   │   ├── SectionLabel.swift      # Uppercase label-caps component
│   │   ├── StatsBanner.swift       # Total/Urgent/Overdue counts
│   │   ├── CoursePicker.swift      # Horizontal class chip row
│   │   ├── AssignmentRow.swift     # Card with vertical priority bar
│   │   ├── PanicButton.swift       # FAB with pulsing red glow
│   │   └── AIPlanPreview.swift     # Inline plan preview card
│   │
│   └── Screens/
│       ├── LoginView.swift              # Liquid Glass login
│       ├── AuthenticatingView.swift     # Spinner with secure-connection icon
│       ├── DashboardView.swift          # Main authenticated screen
│       ├── EmptyStateView.swift         # No-assignments state
│       ├── PanicGeneratingView.swift    # Full-screen generating overlay
│       └── SurvivalPlanSheet.swift      # 3-day timeline plan sheet
│
└── Info.plist.additions.xml        # ATS settings to add to your Info.plist
```

---

## 🛠 Setup

### 1. Xcode

Open your existing Hackathon project in Xcode 26 (or Xcode 16 with iOS 26 SDK).

**Drag the entire `SyllabusSurvivor` folder into your project navigator.** When prompted:
- ✅ Copy items if needed
- ✅ Create groups
- ✅ Add to target: Hackathon

Delete the old `ContentView.swift` (the new one is in `App/ContentView.swift`).

### 2. Info.plist

Add the keys from `Info.plist.additions.xml` to your project's Info.plist.
The critical one is `NSAppTransportSecurity → NSAllowsArbitraryLoads = YES` so the app can talk to `http://localhost:11434` (Ollama).

### 3. Ollama

In Terminal:

```bash
# Install if needed
brew install ollama

# Pull the model
ollama pull gemma4:26b

# Start the server (leave this running during your demo)
ollama serve
```

Verify it works:
```bash
curl http://localhost:11434/api/tags
```

### 4. Run

`Cmd + R` in Xcode. The app should launch on the iOS Simulator with the login screen.

---

## 🎬 Demo Flow

1. **Login screen** appears with a `student@imsa.edu` / password form.
   - Type *anything* — the demo accepts any non-empty email + password.
   - Tap **Log In** → 1.5s authenticating animation → dashboard loads.

2. **Dashboard** auto-fetches your real Canvas courses + assignments using the hardcoded API token.
   - Stats banner: Total / Urgent / Overdue counts at a glance.
   - Course chips: scroll horizontally, tap to switch classes.
   - Assignment rows: vertical priority bar (red/amber/green), tap to expand.
   - Pull to refresh.

3. **Panic Mode**: tap the floating red button.
   - Full-screen "generating..." overlay with animated step list.
   - Ollama call runs in the background (typically 15–60s on first run).
   - Button turns green ("View AI Survival Plan").
   - Sheet auto-presents with the 3-day timeline.

4. **Survival Plan Sheet**:
   - Hero section with course name + headline.
   - Day 1 / Day 2 / Day 3 timeline with AM/PM/Eve task chunks.
   - Closing motivational quote.
   - "Regenerate" toolbar button to redo the prompt.

5. **Logout**: top-left toolbar icon.

---

## 🎨 Design System

Implements the **Academic High-Tech** spec from `DESIGN.md`:

| Token         | Value                                    |
|---------------|------------------------------------------|
| Focus Blue    | `#131B2E` (primary)                      |
| Growth Green  | `#006E2D` (success)                      |
| Caution Amber | `#B87500` (warnings)                     |
| Panic Red     | `#BA1A1A` (urgent / panic button)        |
| Surface Base  | `#FCF8FA` (background)                   |
| Card radius   | `16px` (Radius.lg)                       |
| Sheet radius  | `24px` (Radius.xl)                       |
| Button radius | `12px` (Radius.md)                       |

**Liquid Glass** via `.regularMaterial` + `.ultraThinMaterial` on:
- Login card
- Survival plan hero section
- Panic generating overlay

---

## 🔧 Architecture Notes

- **MVVM** with `@MainActor` ViewModel.
- **Actors** (`CanvasService`, `OllamaService`) isolate networking off the main thread.
- **Auth** is a fake demo flow persisted via `UserDefaults` (`is_demo_logged_in` key) — kill the app and relaunch and you stay logged in. Logout clears it.
- **Canvas API** uses Bearer token auth with the hardcoded IMSA token. Filters out resource-hub courses by name keyword.
- **Ollama** call has a 180s timeout (gemma4:26b is slow on first run while the model loads into VRAM).
- **Plan parsing** uses `PlanParser.parse()` to turn Ollama's free-form bullets into structured `Day → Task` objects for the timeline UI. Handles edge cases (missing day markers, missing time slots) gracefully.

---

## 🐛 Troubleshooting

**"Ollama isn't reachable"** — make sure `ollama serve` is running in a separate terminal window. Check `curl http://localhost:11434/api/tags` works.

**"Canvas auth failed"** — the demo token in `Services.swift` may have expired. Generate a new one at `https://imsa.instructure.com/profile/settings` → "New Access Token".

**Build errors about `URLSession.shared.data`** — make sure your deployment target is iOS 15+ for the async/await `URLSession` API. iOS 26 is the safest target for Liquid Glass.

**Model loads forever** — `gemma4:26b` is large (~16GB VRAM). On first run, the model has to load into memory; subsequent runs are 5–10x faster. For demos, run a panic-mode test once before the judges arrive so the model is warm.

---

## 🚀 Future (post-hackathon)

- [ ] Replace demo login with real Canvas OAuth
- [ ] Store API token in Keychain (not source code)
- [ ] Stream Ollama response token-by-token (`stream: true`)
- [ ] Export plan to Apple Calendar / Google Calendar
- [ ] Workload visualization with SwiftUI Charts
- [ ] Push notifications for upcoming deadlines
