# Allergica - Scope (MVP)

## In Scope
- **Platform & Stack:** iPhone-only iOS app (iOS 26+, portrait orientation) built with Swift/SwiftUI, backed by Supabase.
- **Connectivity:** Online-only operation; show a clear message and retry option when offline.
- **Access & Auth:** Direct guest start using Supabase Anonymous Auth (no mandatory login wall at launch); optional account linking later.
- **Onboarding:** Guided allergy input on first use, leading directly to the Scan tab.
- **Data Source:** Open Food Facts API as initial product data source (custom `User-Agent` and safe error/fallback handling).
- **Navigation (3 bottom tabs):**
  - Left: History (scanned products).
  - Center: Barcode Scanner.
  - Right: Allergies management, with a gear icon in the top-right corner for Settings, Session actions, full Account/Data Deletion, and Legal.
- **Permissions:** Camera permission (`NSCameraUsageDescription`) for scanning.
- **Scan Result:** Product overview with a 3-stage traffic light status (OK, Not OK, Medium/Uncertain).
- **Missing Product Fallback:** Clear message that the product was not found, advising the user to check the packaging.
- **Language:** English only for the MVP.
- **Legal & Disclaimer:** Privacy, imprint, and disclaimer placed in the Legal section (via the gear icon), noting no medical advice and that packaging is binding.

## Out of Scope (Later)
- Mandatory email/password login wall at launch (and Sign in with Apple).
- Multi-language support / language switcher.
- Dark Mode (light mode only for MVP).
- Offline mode / local cache as primary data store.
- Android version.
- iPad, macOS, and visionOS support.
- Landscape orientation.
- Alternative/secondary product databases beyond Open Food Facts.

---
_This document is a living draft and will be updated as the project evolves._
