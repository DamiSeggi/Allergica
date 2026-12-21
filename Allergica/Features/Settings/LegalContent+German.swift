import Foundation

extension LegalContent {
    static let german = Texts(
        dataSources: germanDataSources,
        disclaimer: germanDisclaimer,
        privacy: germanPrivacy,
        imprint: germanImprint
    )

    static let germanDataSources = LegalContent.Document(
        title: "Datenquellen",
        systemImage: "externaldrive",
        sections: [
            LegalSection(
                heading: "Open Food Facts",
                body: "Produktnamen, Zutaten, Allergeninformationen und Produktbilder stammen von "
                    + "Open Food Facts (openfoodfacts.org), einer freien, gemeinschaftlich gepflegten "
                    + "Lebensmitteldatenbank, die von einer Community von Mitwirkenden betrieben "
                    + "wird."
            ),
            LegalSection(
                heading: "Lizenzen",
                body: "Die Open-Food-Facts-Datenbank steht unter der Open Database License (ODbL). "
                    + "Einzelne Inhalte stehen unter der Database Contents License, und Produktbilder "
                    + "stehen unter der Creative-Commons-Lizenz Namensnennung – Weitergabe unter "
                    + "gleichen Bedingungen."
            ),
            LegalSection(
                heading: "Genauigkeit",
                body: "Da jeder Daten beitragen kann, können sie unvollständig, veraltet oder "
                    + "fehlerhaft sein. Allergica steht in keiner Verbindung zu Open Food Facts. "
                    + "Prüfe vor dem Verzehr eines Produkts immer die Verpackung."
            )
        ]
    )

    static let germanDisclaimer = LegalContent.Document(
        title: "Medizinischer Haftungsausschluss",
        systemImage: "cross.case",
        sections: [
            LegalSection(
                heading: "Keine medizinische Beratung",
                body: "Allergica hilft dir, verpackte Lebensmittel mit deinen Allergien abzugleichen. "
                    + "Die App bietet keine medizinische Beratung, Diagnose oder Behandlung."
            ),
            LegalSection(
                heading: "Die Verpackung ist maßgeblich",
                body: "Lies vor dem Verzehr oder der Weitergabe eines Produkts immer die Zutaten und "
                    + "Allergenhinweise auf der Verpackung. Die Verpackung hat Vorrang vor allen "
                    + "Angaben in dieser App."
            ),
            LegalSection(
                heading: "Daten können falsch sein",
                body: "Die Produktdaten stammen von Open Food Facts, einer von der Community "
                    + "gepflegten Datenbank. Sie können unvollständig, veraltet oder fehlerhaft sein, "
                    + "und Hersteller können Rezepturen ändern."
            ),
            LegalSection(
                heading: "Was die Bewertungen bedeuten",
                body: "OK bedeutet, dass in den verfügbaren Daten keines deiner ausgewählten "
                    + "Allergene gefunden wurde. Das ist keine Garantie. Nicht OK bedeutet, dass ein "
                    + "Allergen gefunden wurde. Unsicher bedeutet, dass die Daten fehlen, "
                    + "unvollständig oder nicht eindeutig sind. Wenn du unsicher bist, iss das "
                    + "Produkt nicht."
            ),
            LegalSection(
                heading: "Im Notfall",
                body: "Wenn du eine allergische Reaktion hast, suche sofort ärztliche Hilfe."
            )
        ]
    )

    static let germanPrivacy = LegalContent.Document(
        title: "Datenschutzerklärung",
        systemImage: "hand.raised",
        sections: [
            LegalSection(
                heading: "Nutzung als Gast",
                body: "Allergica funktioniert ohne Konto. Beim Öffnen der App wird eine anonyme "
                    + "Gastsitzung erstellt. Es werden weder Name noch E-Mail-Adresse oder "
                    + "Telefonnummer erhoben."
            ),
            LegalSection(
                heading: "Gespeicherte Daten",
                body: "Deine ausgewählten Allergien, deine Favoriten und dein Scanverlauf (Barcode, "
                    + "Produktname, Marke, Link zum Produktbild, Bewertung und Zeitpunkt des Scans) "
                    + "werden bei unserem Backend-Anbieter Supabase gespeichert und sind mit deiner "
                    + "anonymen Gastsitzung verknüpft. Eine Kopie liegt zusätzlich auf deinem Gerät, "
                    + "damit die App deinen Verlauf auch ohne Internetverbindung anzeigen kann. Sie "
                    + "ist nicht in Geräte-Backups enthalten und wird mit deinem Konto gelöscht."
            ),
            LegalSection(
                heading: "Produktabfragen",
                body: "Wenn du einen Barcode scannst, wird er an Open Food Facts gesendet, um "
                    + "Produktdaten abzurufen. Open Food Facts erhält dabei deine IP-Adresse. Deine "
                    + "Allergien werden nicht an Open Food Facts übermittelt."
            ),
            LegalSection(
                heading: "Kamera",
                body: "Die Kamera wird nur zum Lesen von Barcodes und, wenn du es wählst, der Zutaten auf der "
                    + "Verpackung verwendet. Bilder und der daraus gelesene Text werden auf deinem "
                    + "Gerät verarbeitet und weder gespeichert noch übertragen."
            ),
            LegalSection(
                heading: "Löschung",
                body: "Du kannst dein Gastkonto und alle zugehörigen Daten jederzeit unter "
                    + "Einstellungen > Konto und Daten löschen entfernen. Das kann nicht rückgängig "
                    + "gemacht werden."
            ),
            LegalSection(
                heading: "Kontakt",
                body: "Damian Segginger\nIm Nebengraben 19\n4107 Ettingen BL\nSchweiz\n\n"
                    + "E-Mail: damiansegginger@gmail.com"
            )
        ]
    )

    static let germanImprint = LegalContent.Document(
        title: "Impressum",
        systemImage: "building.2",
        sections: [
            LegalSection(
                heading: nil,
                body: "Damian Segginger\nIm Nebengraben 19\n4107 Ettingen BL\nSchweiz\n\n"
                    + "E-Mail: damiansegginger@gmail.com"
            )
        ]
    )
}
