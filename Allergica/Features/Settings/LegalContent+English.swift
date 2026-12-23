import Foundation

extension LegalContent {
    static let english = Texts(
        dataSources: englishDataSources,
        disclaimer: englishDisclaimer,
        privacy: englishPrivacy,
        imprint: englishImprint
    )

    static let englishDataSources = LegalContent.Document(
        title: "Data sources",
        systemImage: "externaldrive",
        sections: [
            LegalSection(
                heading: "Open Food Facts",
                body: "Product names, ingredients, allergen information and product images are "
                    + "provided by Open Food Facts (openfoodfacts.org), a free and collaborative food "
                    + "database maintained by a community of contributors."
            ),
            LegalSection(
                heading: "Licenses",
                body: "The Open Food Facts database is available under the Open Database License "
                    + "(ODbL). Individual contents are available under the Database Contents License, "
                    + "and product images are available under the Creative Commons "
                    + "Attribution-ShareAlike license."
            ),
            LegalSection(
                heading: "Accuracy",
                body: "Because anyone can contribute, the data can be incomplete, outdated or "
                    + "incorrect. Allergica is not affiliated with Open Food Facts. Always check the "
                    + "packaging before you eat a product."
            ),
            LegalSection(
                heading: "Illustrations",
                body: "The food illustrations are from Fluent Emoji by Microsoft (3D style) and are used under the MIT "
                    + "License."
            ),
            LegalSection(heading: "Fluent Emoji license (original text)", body: fluentEmojiLicense)
        ]
    )

    static let englishDisclaimer = LegalContent.Document(
        title: "Medical disclaimer",
        systemImage: "cross.case",
        sections: [
            LegalSection(
                heading: "No medical advice",
                body: "Allergica helps you check packaged food against your allergies. It does not "
                    + "provide medical advice, diagnosis or treatment."
            ),
            LegalSection(
                heading: "The packaging is binding",
                body: "Always read the ingredients and allergen information on the product packaging "
                    + "before you eat or give a product to someone else. The packaging takes "
                    + "precedence over anything shown in this app."
            ),
            LegalSection(
                heading: "Data can be wrong",
                body: "Product data comes from Open Food Facts, a community-maintained database. It "
                    + "can be incomplete, outdated or incorrect, and manufacturers may change "
                    + "recipes."
            ),
            LegalSection(
                heading: "What the ratings mean",
                body: "OK means that none of your selected allergens was found in the available data. It "
                    + "is not a guarantee. Not OK means an allergen was found. Uncertain means the data "
                    + "is missing, incomplete or ambiguous, or the product may contain traces of one of "
                    + "your allergens. Products are checked against the allergen information and the "
                    + "ingredient list. For allergens beyond the 14 EU main allergens, only the "
                    + "ingredient list is available, which can miss ingredients hidden in flavorings or "
                    + "compound ingredients. If you are unsure, do not eat the product."
            ),
            LegalSection(
                heading: "Photos of the packaging",
                body: "If you photograph the ingredients, the text is read automatically and may be "
                    + "misread or incomplete. Such a result is never rated OK. Always check the packaging "
                    + "yourself."
            ),
            LegalSection(
                heading: "In an emergency",
                body: "If you experience an allergic reaction, seek medical help immediately. In case of "
                    + "difficulty breathing or severe symptoms, call the emergency number right away (144 "
                    + "in Switzerland, 112 in the EU)."
            )
        ]
    )

    static let englishPrivacy = LegalContent.Document(
        title: "Privacy policy",
        systemImage: "hand.raised",
        sections: [
            LegalSection(
                heading: "Guest use",
                body: "Allergica works without an account. When you open the app, an anonymous guest "
                    + "session is created. No name, email address or phone number is collected."
            ),
            LegalSection(
                heading: "Data we store",
                body: "Your selected allergies, your favorite products and your scan history are stored "
                    + "with our backend provider, Supabase, on servers in Ireland (EU), and are linked to "
                    + "your anonymous guest session. Allergies count as health data. For each product "
                    + "this includes the barcode, name, brand, image link, ingredient list, allergen and "
                    + "trace information, the allergens that triggered the rating, the rating and the "
                    + "time of the scan. Supabase also processes technical data such as your IP address "
                    + "when the app connects. A copy of your allergies, favorites and history is kept on "
                    + "your device so the app can show them without an internet connection. This copy is "
                    + "not included in device backups and is deleted with your account."
            ),
            LegalSection(
                heading: "Product lookups",
                body: "When you scan a barcode, the barcode is sent to Open Food Facts to retrieve "
                    + "product data. Open Food Facts receives your IP address as part of the request, and "
                    + "again when product images are loaded from its servers. Your allergies are not sent "
                    + "to Open Food Facts."
            ),
            LegalSection(
                heading: "Camera",
                body: "The camera is only used to read barcodes and, if you choose to, the ingredients on the "
                    + "packaging. Images and the text read from them are processed on your device "
                    + "and are neither stored nor transmitted."
            ),
            LegalSection(
                heading: "Deletion",
                body: "You can delete your guest account and all associated data at any time under "
                    + "Settings > Delete account and data. This cannot be undone."
            ),
            LegalSection(
                heading: "Contact",
                body: "Damian Segginger\nIm Nebengraben 19\n4107 Ettingen BL\nSwitzerland\n\n"
                    + "Email: damiansegginger@gmail.com"
            )
        ]
    )

    static let englishImprint = LegalContent.Document(
        title: "Legal notice",
        systemImage: "building.2",
        sections: [
            LegalSection(
                heading: nil,
                body: "Damian Segginger\nIm Nebengraben 19\n4107 Ettingen BL\nSwitzerland\n\n"
                    + "Email: damiansegginger@gmail.com"
            )
        ]
    )
}
