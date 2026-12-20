# Allergica - Scope (MVP)

## In Scope
- **Platform & Stack:** iPhone-only iOS app (iOS 26+, portrait orientation) built with Swift/SwiftUI, backed by Supabase.
- **Connectivity:** Online-only operation; show a clear message and retry option when offline.
- **Access & Auth:** Direct guest start using Supabase Anonymous Auth (no mandatory login wall at launch); optional account linking later.
- **Onboarding:** Guided allergy input on first use (at least one allergy required), leading directly to the Scan tab.
- **Allergen Catalog:** Fixed list of the 14 EU main allergens with sub-types where useful, searchable by name and synonyms, with icons.
- **Data Source:** Open Food Facts API as initial product data source (custom `User-Agent` and safe error/fallback handling).
- **Navigation (3 bottom tabs):**
  - Left: History (scanned products, re-rated live against the current allergies, sortable by date, status or name, swipe to delete).
  - Center: Barcode Scanner with a framing guide.
  - Right: Allergies management, with a gear icon in the top-right corner for Settings (guest session info, Legal pages, data sources, version) and a Critical section for full Account/Data Deletion.
- **Permissions:** Camera permission (`NSCameraUsageDescription`) for scanning, with an explanation and a Settings shortcut when access is denied.
- **Scan Result:** Product overview with a 3-stage traffic light status (OK, Not OK, Medium/Uncertain). The rating is conservative: OK only with complete product data and no match; traces and incomplete data are Uncertain. The result shows the reasons behind the rating, the product details, and the ingredients as a list.
- **Missing Product Fallback:** Clear message that the product was not found, advising the user to check the packaging.
- **Language:** English only for the MVP.
- **Legal & Disclaimer:** Privacy, imprint, and disclaimer placed in the Legal section (via the gear icon), noting no medical advice and that packaging is binding. Open Food Facts attribution and licenses are listed under Data sources.

## Out of Scope (Later)
- Mandatory email/password login wall at launch (and Sign in with Apple).
- Multi-language support / language switcher.
- Dark Mode (light mode only for MVP).
- Offline mode / local cache as primary data store.
- Android version.
- iPad, macOS, and visionOS support.
- Landscape orientation.
- Sign-out action for guest sessions (relevant once real accounts exist).
- Alternative/secondary product databases beyond Open Food Facts.
- Custom or free-text allergens.

---
_This document is a living draft and will be updated as the project evolves._
