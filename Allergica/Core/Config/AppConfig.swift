import Foundation

/// Central, validated access to app configuration.
enum AppConfig {
    static let supabaseURL: URL = {
        guard let url = URL(string: Secrets.supabaseURL), url.host != nil else {
            preconditionFailure("Invalid Supabase URL in Secrets.swift")
        }
        return url
    }()

    static let supabasePublishableKey = Secrets.supabasePublishableKey

    /// Custom User-Agent required by Open Food Facts.
    static let userAgent = "Allergica-iOS/1.0 (iOS app)"
}
