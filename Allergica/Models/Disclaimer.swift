import Foundation

/// The reminders shown with a rating: the packaging is binding and the app gives no medical advice.
enum Disclaimer {
    static let packagingNotice: LocalizedStringResource =
        "Always check the product packaging. Allergica does not provide medical advice."

    /// Added to shared ratings, which only reflect the allergies of the person who shares them.
    static let senderOnlyNotice: LocalizedStringResource = "Rated for the sender's allergies only"
}
