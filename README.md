<p align="center">
  <img src="docs/images/icon.png" width="110" alt="Allergica app icon"/>
</p>

<h1 align="center">Allergica</h1>

<p align="center">
  An iPhone app for people with food allergies, built with SwiftUI and Supabase.<br/>
  Pick your allergies, scan a product barcode and see within seconds whether the product is OK, Not OK or uncertain.
</p>

<br/>


## What does the project do?

Allergica checks packaged food against your personal allergy list. Product data comes from the open Open Food Facts database, and the rating is deliberately conservative: when the data is incomplete, the app never says OK.

**The Flow:**

1. On first start, the user picks their allergies (at least one) from a catalog of 68 allergens
2. The user scans a barcode with the camera or types it in
3. The app looks up the product at Open Food Facts and compares allergens, traces and the ingredient text with the allergy list
4. The result is a traffic light (OK / Not OK / Uncertain) with the reasons behind it
5. The product lands in the history, can be marked as favorite and can be shared as an image card

> Allergica does not give medical advice. The rating relies on third-party data that can be wrong or incomplete, so the product packaging is always binding.

**Why many scans end as Uncertain or "Product not found":** Open Food Facts is a community database. Many products are missing, and many entries have no ingredient list, no allergen fields or outdated information. In those cases the app does not guess. It shows Uncertain or "Product not found" (with a link to add the product), because a missing answer is safer than a wrong OK.


## Features

- **Allergen catalog:** the 14 EU main allergens with sub-types, plus fruit, vegetables, legumes, grains, meat and more. Searchable by name, synonym and group, with icons
- **Conservative rating:** traces, missing data and lookup errors never result in OK. A product that was not found is shown separately in neutral gray
- **Reasons:** every result explains why it got its status, for example contains, may contain traces or incomplete data
- **Ingredient photo:** if the data is uncertain, the user can photograph the ingredient list. The text is read on the device and never rated OK
- **14 search languages:** ingredient texts are checked in English, German, French, Italian, Spanish, Dutch, Portuguese, Romanian, Polish, Danish, Norwegian, Swedish, Czech and Turkish. Texts in other languages are rated at most Uncertain, unless Open Food Facts offers a translation in one of these languages
- **History and favorites:** live re-rating when the allergies change, search, sorting, swipe to delete, and offline viewing
- **Sharing:** the result as a branded image card or as text
- **Report data errors:** a link opens the product at Open Food Facts to fix it or add it
- **Guest start:** no login wall, with account and data deletion in the app
- **App in English, German, French and Italian**, light and dark mode, VoiceOver and Dynamic Type


## Technology

**App:**
- Swift 6 & SwiftUI (iOS 26+, iPhone only)
- `@Observable` state, VisionKit for barcode scanning and ingredient text recognition, NaturalLanguage for language detection
- String Catalogs for localization

**Backend:**
- Supabase (anonymous auth, Postgres, Row Level Security)
- SQL migrations in `supabase/migrations/`
- Open Food Facts API as product source

**Code Quality & CI:**
- Swift Testing (180+ unit tests)
- SwiftLint & SwiftFormat
- CI Pipeline with GitHub Actions


## Architecture

```
Allergica/
├── App/            Entry point, tab navigation, root gate (offline, session, onboarding)
├── Core/           Configuration and design system (theme, shared components)
├── Features/       Allergies, Onboarding, Scanner, History, Favorites, Sharing, Settings, Common
├── Models/
│   ├── Allergens/      Allergen catalog and word lists
│   └── Ingredients/    Ingredient terms, language detection, text matching
└── Services/       Auth, allergy / history / favorites stores, Open Food Facts, rating logic

AllergicaTests/     Unit tests (Swift Testing)
supabase/           SQL migrations
docs/               Scope, requirements and screenshots
Config/             Template for the local secrets file
Branding/           Logo master files
.github/workflows/  CI pipeline
```

The rating logic (`Services/CompatibilityChecker.swift`) has no UI dependencies and is covered by unit tests. The product lookup sits behind a protocol, so tests run without network access.


## Installation

### 1. Clone Repository

```bash
git clone https://github.com/DamiSeggi/Allergica.git
cd Allergica
```

### 2. Set Up Supabase

- Create a Supabase project and enable *Authentication → Sign In / Providers → Allow anonymous sign-ins*
- Run the files in `supabase/migrations/` in order in the SQL editor

### 3. Add Your Keys

Copy `Config/Secrets.swift.example` to `Allergica/Core/Config/Secrets.swift` and enter the project URL and the publishable key. The file is git-ignored.


### 4. Run

Open `Allergica.xcodeproj` in Xcode 27, select the `Allergica` scheme and run it on an iPhone with iOS 26 or newer. Barcode scanning needs a real device, the simulator has no camera (manual entry works there).

To run on a real iPhone, select your own team under *Signing & Capabilities* and change the bundle identifier. The simulator works without changes.

Optional checks (install the tools with `brew install swiftlint swiftformat`):

```bash
swiftformat Allergica AllergicaTests
swiftlint lint --strict
```


## Data Sources

- Product data from [Open Food Facts](https://world.openfoodfacts.org), available under the Open Database License
- Allergen icons from [Fluent Emoji](https://github.com/microsoft/fluentui-emoji) (MIT)


## What I got better at / What I learned

I built Allergica with Claude Code. iOS isn't my home turf, so I used it as a sparring partner: I decided what the app should do, checked and tested every change, and asked why things work the way they do. That is where most of my learning came from. What I picked up along the way:

- Understanding how a SwiftUI app is put together: `@Observable`, Swift 6 concurrency and a Features / Models / Services structure
- How to connect an external REST API (Open Food Facts) safely: timeouts, error states and fallbacks
- Designing the rating rules so that missing data can never lead to a wrong "OK"
- Getting to know Supabase: anonymous auth, Postgres, Row Level Security and versioned SQL migrations
- How localization with String Catalogs works in four languages, and how ingredient texts are matched in 14 languages
- How barcode scanning and on-device text recognition work on iOS
- Offline behavior with a local copy of history, favorites and allergies
- Accessibility: VoiceOver, Dynamic Type, contrast and Reduce Motion
- Finding the slow part of an app by measuring first, then fixing it (normalizing text once, caching ratings)
- Reading and reviewing unit tests (Swift Testing), and how CI/CD with GitHub Actions fits together
- Keeping scope and requirements documents up to date with every change, and working in small, clearly named commits and versioned SQL migrations
- Working with an AI coding assistant (Claude Code) as a development partner: setting the goal and the rules, splitting the work into small milestones, reviewing and testing every change, checking results against real products instead of trusting the output, and keeping the final say on every commit


## Preview

<table width="100%">
  <tr>
    <td width="25%" align="center" valign="top"><img src="docs/images/allergies.jpg" width="100%" alt="Allergies tab with the searchable allergen list"/><br/><sub><b>1. Pick your allergies</b></sub></td>
    <td width="25%" align="center" valign="top"><img src="docs/images/scan.jpg" width="100%" alt="Scan tab with the camera and the barcode frame"/><br/><sub><b>2. Scan a barcode</b></sub></td>
    <td width="25%" align="center" valign="top"><img src="docs/images/result.jpg" width="100%" alt="Scan result with the Not OK traffic light and the reason"/><br/><sub><b>3. Get a clear result</b></sub></td>
    <td width="25%" align="center" valign="top"><img src="docs/images/history.jpg" width="100%" alt="History tab with a rated product"/><br/><sub><b>4. Review your history</b></sub></td>
  </tr>
</table>
