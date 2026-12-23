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
                body: "La base de données Open Food Facts est disponible sous la licence Open Database "
                    + "License (ODbL). Les contenus individuels sont disponibles sous la Database "
                    + "Contents License, et les images des produits sous la licence Creative Commons "
                    + "Attribution – Partage dans les mêmes conditions (CC BY-SA)."
            ),
            LegalSection(
                heading: "Exactitude",
                body: "Comme tout le monde peut contribuer, les données peuvent être incomplètes, "
                    + "obsolètes ou inexactes. Allergica n'est pas affiliée à Open Food Facts. Vérifiez "
                    + "toujours l'emballage avant de consommer un produit."
            ),
            LegalSection(
                heading: "Illustrations",
                body: "Les illustrations d’aliments proviennent de Fluent Emoji de Microsoft (style 3D) et sont "
                    + "utilisées sous licence MIT."
            ),
            LegalSection(heading: "Licence de Fluent Emoji (texte original)", body: fluentEmojiLicense)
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
                    + "maintenue par la communauté. Elles peuvent être incomplètes, obsolètes ou "
                    + "inexactes, et les fabricants peuvent modifier leurs recettes."
            ),
            LegalSection(
                heading: "Signification des évaluations",
                body: "OK signifie qu'aucun de vos allergènes sélectionnés n'a été trouvé dans les "
                    + "données disponibles. Ce n'est pas une garantie. Pas OK signifie qu'un de vos "
                    + "allergènes a été trouvé. Incertain signifie que les données sont manquantes, "
                    + "incomplètes ou ambiguës, ou que le produit peut contenir des traces de l'un de vos "
                    + "allergènes. Les produits sont vérifiés d'après les informations sur les allergènes "
                    + "et la liste des ingrédients. Pour les allergènes en dehors des 14 allergènes "
                    + "principaux de l'UE, seule la liste des ingrédients est disponible, qui peut passer "
                    + "à côté d'ingrédients cachés dans des arômes ou des ingrédients composés. En cas de "
                    + "doute, ne consommez pas le produit."
            ),
            LegalSection(
                heading: "Photos de l'emballage",
                body: "Si vous photographiez les ingrédients, le texte est lu automatiquement et peut "
                    + "être mal lu ou incomplet. Un tel résultat n'est jamais évalué comme OK. Vérifiez "
                    + "toujours vous-même l'emballage."
            ),
            LegalSection(
                heading: "En cas d'urgence",
                body: "Si vous présentez une réaction allergique, consultez rapidement un médecin. En cas "
                    + "de difficultés respiratoires ou de symptômes graves, appelez sans attendre les "
                    + "urgences (144 en Suisse, 112 dans l'UE)."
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
                    + "sont stockés chez notre prestataire backend, Supabase, sur des serveurs situés en "
                    + "Irlande (UE), et liés à votre session invité anonyme. Les allergies sont des "
                    + "données de santé. Pour chaque produit, cela comprend le code-barres, le nom, la "
                    + "marque, le lien vers l'image, la liste des ingrédients, les informations sur les "
                    + "allergènes et les traces, les allergènes ayant déclenché l'évaluation, "
                    + "l'évaluation et l'heure du scan. Supabase traite aussi des données techniques, "
                    + "comme votre adresse IP, lorsque l'application se connecte. Une copie de vos "
                    + "allergies, favoris et historique est conservée sur votre appareil afin que "
                    + "l'application puisse les afficher sans connexion Internet. Cette copie n'est pas "
                    + "incluse dans les sauvegardes de l'appareil et est supprimée avec votre compte."
            ),
            LegalSection(
                heading: "Recherche de produits",
                body: "Lorsque vous scannez un code-barres, celui-ci est envoyé à Open Food Facts pour "
                    + "récupérer les données du produit. Open Food Facts reçoit votre adresse IP lors de "
                    + "cette requête, ainsi que lors du chargement des images des produits depuis ses "
                    + "serveurs. Vos allergies ne sont pas transmises à Open Food Facts."
            ),
            LegalSection(
                heading: "Appareil photo",
                body: "L'appareil photo sert uniquement à lire les codes-barres et, si vous le choisissez, les "
                    + "ingrédients figurant sur l'emballage. Les images et le texte qui en est extrait sont "
                    + "traités sur votre appareil et ne sont ni enregistrés ni transmis."
            ),
            LegalSection(
                heading: "Suppression",
                body: "À tout moment, vous pouvez supprimer votre compte invité et toutes les données "
                    + "associées dans Réglages > Supprimer le compte et les données. Cette action est "
                    + "irréversible."
            ),
            LegalSection(
                heading: "Contact",
                body: "Damian Segginger\nIm Nebengraben 19\n4107 Ettingen BL\nSuisse\n\n"
                    + "E-mail\u{00A0}: damiansegginger@gmail.com"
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
                    + "E-mail\u{00A0}: damiansegginger@gmail.com"
            )
        ]
    )
}
