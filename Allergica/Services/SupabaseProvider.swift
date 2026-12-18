import Supabase

/// Single shared Supabase client for the whole app.
enum SupabaseProvider {
    static let client = SupabaseClient(
        supabaseURL: AppConfig.supabaseURL,
        supabaseKey: AppConfig.supabasePublishableKey
    )
}
