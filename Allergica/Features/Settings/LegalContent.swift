import Foundation

/// A titled block of legal text.
struct LegalSection: Identifiable {
    let heading: String?
    let body: String

    var id: String { (heading ?? "") + body }
}

/// Texts shown in the Legal section of the settings, in the app's current language.
enum LegalContent {
    struct Document: Identifiable {
        let title: String
        let systemImage: String
        let sections: [LegalSection]

        var id: String { title }
    }

    /// The four documents of one language.
    struct Texts {
        let dataSources: Document
        let disclaimer: Document
        let privacy: Document
        let imprint: Document
    }

    static var documents: [Document] { [privacy, imprint, disclaimer] }
    static var dataSources: Document { texts.dataSources }
    static var disclaimer: Document { texts.disclaimer }
    static var privacy: Document { texts.privacy }
    static var imprint: Document { texts.imprint }

    private static var texts: Texts {
        switch Bundle.main.preferredLocalizations.first {
        case "de": german
        case "fr": french
        case "it": italian
        default: english
        }
    }
}
