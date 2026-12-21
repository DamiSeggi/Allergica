import Foundation

extension LegalContent {
    static let french = Texts(
        dataSources: frenchDataSources,
        disclaimer: frenchDisclaimer,
        privacy: frenchPrivacy,
        imprint: frenchImprint
    )

    static let frenchDataSources = LegalContent.Document(
        title: "Sources de données",
        systemImage: "externaldrive",
        sections: [
            LegalSection(
                heading: "Open Food Facts",
                body: "Les noms de produits, les ingrédients, les informations sur les allergènes et "
                    + "les images des produits proviennent d'Open Food Facts (openfoodfacts.org), une "
                    + "base de données alimentaire libre et collaborative, maintenue par une "
                    + "communauté de contributeurs."
            ),
            LegalSection(
                heading: "Licences",
                body: "La base de données Open Food Facts est disponible sous la licence Open "
                    + "Database License (ODbL). Les contenus individuels sont disponibles sous la "
                    + "Database Contents License, et les images des produits sous la licence Creative "
                    + "Commons Attribution - Partage dans les mêmes conditions."
            ),
            LegalSection(
                heading: "Exactitude",
                body: "Comme tout le monde peut contribuer, les données peuvent être incomplètes, "
                    + "périmées ou inexactes. Allergica n'est pas affiliée à Open Food Facts. "
                    + "Vérifiez toujours l'emballage avant de consommer un produit."
            )
        ]
    )

    static let frenchDisclaimer = LegalContent.Document(
        title: "Avertissement médical",
        systemImage: "cross.case",
        sections: [
            LegalSection(
                heading: "Pas de conseil médical",
                body: "Allergica vous aide à comparer les aliments emballés avec vos allergies. "
                    + "L'application ne fournit ni conseil médical, ni diagnostic, ni traitement."
            ),
            LegalSection(
                heading: "L'emballage fait foi",
                body: "Lisez toujours la liste des ingrédients et les informations sur les allergènes "
                    + "figurant sur l'emballage avant de consommer un produit ou de le donner à "
                    + "quelqu'un d'autre. L'emballage prévaut sur toute information affichée dans "
                    + "cette application."
            ),
            LegalSection(
                heading: "Les données peuvent être erronées",
                body: "Les données des produits proviennent d'Open Food Facts, une base de données "
                    + "maintenue par la communauté. Elles peuvent être incomplètes, périmées ou "
                    + "inexactes, et les fabricants peuvent modifier leurs recettes."
            ),
            LegalSection(
                heading: "Signification des évaluations",
                body: "OK signifie qu'aucun de vos allergènes sélectionnés n'a été trouvé dans les "
                    + "données disponibles. Ce n'est pas une garantie. Pas OK signifie qu'un "
                    + "allergène a été trouvé. Incertain signifie que les données sont manquantes, "
                    + "incomplètes ou ambiguës. En cas de doute, ne consommez pas le produit."
            ),
            LegalSection(
                heading: "En cas d'urgence",
                body: "Si vous présentez une réaction allergique, consultez immédiatement un médecin."
            )
        ]
    )

    static let frenchPrivacy = LegalContent.Document(
        title: "Politique de confidentialité",
        systemImage: "hand.raised",
        sections: [
            LegalSection(
                heading: "Utilisation en tant qu'invité",
                body: "Allergica fonctionne sans compte. À l'ouverture de l'application, une session "
                    + "invité anonyme est créée. Aucun nom, adresse e-mail ni numéro de téléphone "
                    + "n'est collecté."
            ),
            LegalSection(
                heading: "Données enregistrées",
                body: "Vos allergies sélectionnées, vos produits favoris et votre historique de scans "
                    + "(code-barres, nom du produit, marque, lien vers l'image du produit, évaluation "
                    + "et heure du scan) sont stockés chez notre prestataire backend, Supabase, et liés "
                    + "à votre session invité anonyme. Une copie est aussi conservée sur votre appareil "
                    + "afin que l'application puisse afficher votre historique sans connexion internet. "
                    + "Elle n'est pas incluse dans les sauvegardes de l'appareil et est supprimée avec "
                    + "votre compte."
            ),
            LegalSection(
                heading: "Recherche de produits",
                body: "Lorsque vous scannez un code-barres, celui-ci est envoyé à Open Food Facts "
                    + "pour récupérer les données du produit. Open Food Facts reçoit votre adresse IP "
                    + "dans le cadre de la requête. Vos allergies ne sont pas transmises à Open Food "
                    + "Facts."
            ),
            LegalSection(
                heading: "Appareil photo",
                body: "L'appareil photo sert uniquement à lire les codes-barres et, si vous le choisissez, les "
                    + "ingrédients figurant sur l'emballage. Les images et le texte qui en est extrait sont "
                    + "traités sur votre appareil et ne sont ni enregistrés ni transmis."
            ),
            LegalSection(
                heading: "Suppression",
                body: "Vous pouvez supprimer votre compte invité et toutes les données associées à "
                    + "tout moment dans Réglages > Supprimer le compte et les données. Cette action "
                    + "est irréversible."
            ),
            LegalSection(
                heading: "Contact",
                body: "Damian Segginger\nIm Nebengraben 19\n4107 Ettingen BL\nSuisse\n\n"
                    + "E-mail : damiansegginger@gmail.com"
            )
        ]
    )

    static let frenchImprint = LegalContent.Document(
        title: "Mentions légales",
        systemImage: "building.2",
        sections: [
            LegalSection(
                heading: nil,
                body: "Damian Segginger\nIm Nebengraben 19\n4107 Ettingen BL\nSuisse\n\n"
                    + "E-mail : damiansegginger@gmail.com"
            )
        ]
    )
}
