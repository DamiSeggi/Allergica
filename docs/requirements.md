# Allergica - Requirements

## Functional Requirements
- **Guest Start (Anonymous Auth):** Users can start immediately without a login screen via an automatic anonymous Supabase session; optional email/password sign-in or account upgrade can be added later.
- **Allergy Profile:** Users select their allergies from a fixed list of the 14 EU main allergens, with sub-types where useful (e.g. almonds under tree nuts), during onboarding and in the Allergies tab. Selecting a main allergen covers all its sub-types. At least one allergy is required to finish onboarding; users who already have saved allergies skip it.
- **Allergy Search & Icons:** The allergen list is searchable by name and common synonyms (e.g. "dairy" finds Milk), and every allergen has a small icon for quick recognition.
- **Barcode Scanning:** Users can scan product barcodes from the center tab and view a compatibility summary.
- **Compatibility Rating:** Classify products as OK, Not OK, or Medium/Uncertain based on stored allergies and available data. A selected allergen listed in the product data is Not OK. "May contain" traces, an allergen group whose specific type is unknown (e.g. nuts present, type not stated), unmappable allergen tags, and missing or incomplete ingredient or allergen data are Uncertain. OK requires complete data without any match. Sub-types are matched against the ingredient text (English, German, French, Spanish, Italian) at word starts.
- **Fallback Handling:** Display a clear "not found" state with instructions to verify ingredients on the physical packaging.
- **Scan History:** Store and display previously scanned products in the History tab.
- **Settings & Legal:** Access session actions, full in-app account and data deletion, privacy policy, imprint, and medical/packaging disclaimer via the gear icon in the Allergies tab.
- **Account Deletion Data Behavior:** Deleting an account permanently removes all user data, including `allergies`, `scan_history`, and the anonymous Supabase auth user (where supported).

## Technical & Non-Functional Requirements
- **Online Check:** Block app usage with a clear notice and retry option when no internet connection is available.
- **Data Source (MVP):** Open Food Facts API for barcode product lookups using a custom `User-Agent` header; timeouts, rate limits (429), server errors, or incomplete ingredient/allergen data must never map to `OK` and should fall back to `Medium/Uncertain` or the packaging-check notice. Barcodes are validated (8-14 digits) before the request, requests time out after 10 seconds, and failures are classified (offline, timeout, rate limit, server error, invalid response).
- **Permissions:** Configure `NSCameraUsageDescription` explaining why camera access is required for barcode scanning.
- **Backend & Security:** Use Supabase with Row Level Security (RLS) scoped to `auth.uid()` so users only access their own data. Schema, policies and functions are versioned as SQL migrations in `supabase/migrations/`.
- **Localization:** All UI copy in English for the MVP.
- **Platform:** iPhone only, minimum iOS 26.0, portrait orientation. No iPad, macOS, or visionOS targets.
- **Appearance:** Light mode only for initial release.
- **Safety Notice:** Emphasize that the app does not provide medical advice and product packaging remains binding.

---
_This document is a living draft and will be updated as the project evolves._
