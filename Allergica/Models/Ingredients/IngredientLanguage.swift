import Foundation
import NaturalLanguage

/// Decides whether the allergen word lists can read an ingredient text. The word lists cover English, German,
/// French, Italian, Spanish, Dutch, Portuguese, Romanian, Polish, Danish, Norwegian, Swedish, Czech and Turkish; in any
/// other language an allergen can be named without the text search noticing, so such a text can not confirm that an
/// allergen is absent.
nonisolated enum IngredientLanguage {
    /// Languages with word lists.
    private static let supported: Set<NLLanguage> = [
        .english,
        .german,
        .french,
        .italian,
        .spanish,
        .dutch,
        .portuguese,
        .romanian,
        .polish,
        .danish,
        .norwegian,
        // The recognizer reports Norwegian as Bokmål ("nb") or Nynorsk ("nn").
        NLLanguage(rawValue: "nb"),
        NLLanguage(rawValue: "nn"),
        .swedish,
        .czech,
        .turkish
    ]

    /// A text with fewer letters is too short to tell its language.
    private static let minimumLetters = 25

    /// The share of the language probability that must lie on supported languages for a text whose main language
    /// is not supported to count as readable. A label in several languages is readable when its supported part
    /// is large enough.
    private static let minimumSupportedShare = 0.5

    /// How many of the most probable languages are weighed when no single language dominates.
    private static let consideredLanguages = 10

    /// True when the word lists can read the text: its main language is supported, or supported languages make up
    /// a large part of it. A text that is too short to tell counts as readable, because then the word lists decide
    /// as they did before.
    static func isReadable(_ text: String) -> Bool {
        guard text.filter(\.isLetter).count >= minimumLetters else { return true }
        let recognizer = NLLanguageRecognizer()
        recognizer.processString(text)
        if let dominant = recognizer.dominantLanguage, supported.contains(dominant) {
            return true
        }
        let hypotheses = recognizer.languageHypotheses(withMaximum: consideredLanguages)
        let supportedShare = hypotheses.filter { supported.contains($0.key) }.values.reduce(0, +)
        return supportedShare >= minimumSupportedShare
    }
}
