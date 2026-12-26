# Allergica - Scope (MVP)

## In Scope
- **Platform & Stack:** iPhone-only iOS app (iOS 26+, portrait orientation) built with Swift/SwiftUI, backed by Supabase.
- **Connectivity:** Scanning needs a connection; show a clear message and retry option when offline. The saved history and favorites can still be viewed offline; nothing can be changed.
- **Access & Auth:** Direct guest start using Supabase Anonymous Auth (no mandatory login wall at launch); optional account linking later.
- **Onboarding:** Guided allergy input on first use (at least one allergy required) with a privacy notice, leading directly to the Scan tab.
- **Allergen Catalog:** Fixed list of the 14 EU main allergens with sub-types where useful, plus further common allergens in groups (fruit, vegetables and herbs, legumes, grains, seeds and nuts, meat, other). Searchable by name and synonyms, with icons.
- **Data Source:** Open Food Facts API as initial product data source (custom `User-Agent` and safe error/fallback handling).
- **Navigation (3 bottom tabs):**
  - Left: History (scanned products, re-rated live against the current allergies, searchable, sortable by date, status or name, swipe to delete) with a Favorites view for products marked with a heart.
  - Center: Barcode Scanner with a framing guide and manual barcode entry.
  - Right: Allergies management, with a gear icon in the top-right corner for Settings (guest session info, appearance and language preferences, Legal pages, data sources, version) and an Account section for full Account/Data Deletion.
- **Permissions:** Camera permission (`NSCameraUsageDescription`) for scanning, with an explanation and a Settings shortcut when access is denied.
- **Scan Result:** Product overview with a 3-stage traffic light status (OK, Not OK, Medium/Uncertain). The rating is conservative: OK only with complete product data and no match; traces and incomplete data are Uncertain. The result shows the reasons behind the rating, the product details, and the ingredients as a list, and can be shared as a branded image card.
- **Missing Product Fallback:** Clear message that the product was not found, advising the user to check the packaging, with the option to photograph the ingredient list on any uncertain result; the text is read on the device and never rated OK.
- **Languages:** English, German, French and Italian, following the system language by default, with a language choice in Settings (applied after restarting the app). Ingredient lists are shown as delivered by Open Food Facts and are not translated by the app. The allergen search reads English, German, French, Italian, Spanish, Dutch, Portuguese, Romanian, Polish, Danish, Norwegian, Swedish, Czech and Turkish; an ingredient text in any other language is rated at most Uncertain, unless Open Food Facts holds a plausible translation in one of these languages.
- **Appearance:** Light and dark mode, following the system by default, with a System / Light / Dark choice in Settings.
- **Branding & Accessibility:** App icon, launch screen and in-app logo; VoiceOver, Dynamic Type, contrast and Reduce Motion support; Apple privacy manifest.
- **Legal & Disclaimer:** Privacy, imprint, and disclaimer placed in the Legal section (via the gear icon), noting no medical advice and that packaging is binding. Attribution and licenses of Open Food Facts and of the allergen icons (Fluent Emoji, MIT) are listed under Data sources.

## Out of Scope (Later)
- Mandatory email/password login wall at launch (and Sign in with Apple).
- Additional languages beyond English, German, French and Italian.
- Translation of ingredient lists.
- Offline scanning, or a local database as the primary data store (only a saved copy of the history, favorites and allergies is kept).
- Android version.
- iPad, macOS, and visionOS support.
- Landscape orientation.
- Sign-out action for guest sessions (relevant once real accounts exist).
- Alternative/secondary product databases beyond Open Food Facts.
- Custom or free-text allergens.

---
_This document is a living draft and will be updated as the project evolves._
