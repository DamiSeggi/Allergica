# Allergica - Requirements

## Functional Requirements
- **Guest Start (Anonymous Auth):** Users can start immediately without a login screen via an automatic anonymous Supabase session; optional email/password sign-in or account upgrade can be added later. If the stored session's user no longer exists on the server, a new guest session is started.
- **Allergy Profile:** Users select their allergies from a fixed list of the 14 EU main allergens, with sub-types where useful (e.g. almonds under tree nuts), during onboarding and in the Allergies tab. Selecting a main allergen covers all its sub-types. At least one allergy is required to finish onboarding; users who already have saved allergies skip it.
- **Allergy Search & Icons:** The allergen list is searchable by name and common synonyms (e.g. "dairy" finds Milk), and every allergen has a small icon for quick recognition.
- **Barcode Scanning:** Users can scan product barcodes from the center tab and view a compatibility summary. A frame in the camera view marks where to hold the barcode. The result shows the traffic light, product details, the reasons behind the rating, the ingredients as a list, and a packaging reminder. If camera access is denied or scanning is unsupported, the tab explains this and links to the system Settings.
- **Compatibility Rating:** Classify products as OK, Not OK, or Medium/Uncertain based on stored allergies and available data. A selected allergen listed in the product data is Not OK. "May contain" traces, an allergen group whose specific type is unknown (e.g. nuts present, type not stated), unmappable allergen tags, and missing or incomplete ingredient or allergen data are Uncertain. OK requires complete data without any match. Sub-types are matched against the ingredient text (English, German, French, Spanish, Italian) at word starts.
- **Fallback Handling:** Display a clear "not found" state with instructions to verify ingredients on the physical packaging. Lookup failures show an uncertain result with a "Try again" action.
- **Scan History:** Store and display previously scanned products in the History tab, including products that were not found (failed lookups are not stored). Each entry stores a snapshot of the product data, so its rating is always calculated against the current allergy selection; entries without a snapshot never show OK. Tapping an entry re-checks the product, and entries can be deleted by swiping. The list can be sorted by date (newest or oldest first), status (Not OK first) or product name; the choice is remembered.
- **Settings & Legal:** Via the gear icon in the Allergies tab: guest session information, privacy policy, imprint, medical/packaging disclaimer, data sources (Open Food Facts attribution and licenses), app version, and a Critical section for full in-app account and data deletion with confirmation. Guest sessions have no sign-out action, because it would leave the stored data orphaned.
- **Account Deletion Data Behavior:** Deleting an account permanently removes all user data, including `allergies`, `scan_history`, and the anonymous Supabase auth user (where supported). Deletion runs through a database function that removes the auth user; related data is removed by cascade, and the app then starts a new guest session and onboarding.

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
