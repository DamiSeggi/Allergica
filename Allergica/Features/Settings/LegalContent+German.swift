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
                body: "Produktnamen, Zutaten, Allergeninformationen und Produktbilder stammen von Open "
                    + "Food Facts (openfoodfacts.org), einer freien Lebensmitteldatenbank, die von einer "
                    + "Community gepflegt wird."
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
                body: "Da jeder Daten beitragen kann, können die Angaben unvollständig, veraltet oder "
                    + "fehlerhaft sein. Allergica steht in keiner Verbindung zu Open Food Facts. Prüfe "
                    + "vor dem Verzehr eines Produkts immer die Verpackung."
            ),
            LegalSection(
                heading: "Illustrationen",
                body: "Die Lebensmittel-Illustrationen stammen aus Fluent Emoji von Microsoft (3D-Stil) und werden "
                    + "unter der MIT-Lizenz verwendet."
            ),
            LegalSection(heading: "Lizenz von Fluent Emoji (Originaltext)", body: fluentEmojiLicense)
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
                body: "OK bedeutet, dass in den verfügbaren Daten keines deiner ausgewählten Allergene "
                    + "gefunden wurde. Das ist keine Garantie. Nicht OK bedeutet, dass ein Allergen "
                    + "gefunden wurde. Unsicher bedeutet, dass die Daten lückenhaft oder nicht eindeutig "
                    + "sind oder das Produkt Spuren eines deiner Allergene enthalten kann. Produkte "
                    + "werden anhand der Allergenangaben und der Zutatenliste geprüft. Bei Allergenen "
                    + "ausserhalb der 14 EU-Hauptallergene steht nur die Zutatenliste zur Verfügung, die "
                    + "Zutaten in Aromen oder zusammengesetzten Zutaten übersehen kann. Wenn du unsicher "
                    + "bist, iss das Produkt nicht."
            ),
            LegalSection(
                heading: "Fotos der Verpackung",
                body: "Wenn du die Zutaten fotografierst, wird der Text automatisch gelesen und kann "
                    + "falsch oder unvollständig erkannt werden. Ein solches Ergebnis wird nie mit OK "
                    + "bewertet. Prüfe die Verpackung immer selbst."
            ),
            LegalSection(
                heading: "Im Notfall",
                body: "Wenn du eine allergische Reaktion hast, suche umgehend ärztliche Hilfe. Bei "
                    + "Atemnot oder schweren Symptomen ruf sofort den Notruf an (144 in der Schweiz, 112 "
                    + "in der EU)."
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
                    + "Gastsitzung erstellt. Es werden weder dein Name noch deine E-Mail-Adresse noch "
                    + "deine Telefonnummer erhoben."
            ),
            LegalSection(
                heading: "Gespeicherte Daten",
                body: "Deine ausgewählten Allergien, deine Favoriten und dein Scanverlauf werden bei "
                    + "unserem Backend-Anbieter Supabase auf Servern in Irland (EU) gespeichert und sind "
                    + "mit deiner anonymen Gastsitzung verknüpft. Allergien gelten als Gesundheitsdaten. "
                    + "Zu jedem Produkt gehören der Barcode, der Name, die Marke, der Link zum "
                    + "Produktbild, die Zutatenliste, Angaben zu Allergenen und Spuren, die ausgelösten "
                    + "Allergene, die Bewertung und der Zeitpunkt des Scans. Supabase verarbeitet "
                    + "außerdem technische Daten wie deine IP-Adresse, wenn sich die App verbindet. Eine "
                    + "Kopie deiner Allergien, Favoriten und deines Verlaufs liegt zusätzlich auf deinem "
                    + "Gerät, damit die App sie auch ohne Internetverbindung anzeigen kann. Diese Kopie "
                    + "ist nicht in Geräte-Backups enthalten und wird mit deinem Konto gelöscht."
            ),
            LegalSection(
                heading: "Produktabfragen",
                body: "Wenn du einen Barcode scannst, wird er an Open Food Facts gesendet, um "
                    + "Produktdaten abzurufen. Dabei erhält Open Food Facts deine IP-Adresse. Das gilt "
                    + "auch, wenn Produktbilder von den Servern von Open Food Facts geladen werden. Deine "
                    + "Allergien werden nicht an Open Food Facts übermittelt."
            ),
            LegalSection(
                heading: "Kamera",
                body: "Die Kamera wird nur verwendet, um Barcodes zu lesen und – wenn du es auswählst – "
                    + "die Zutaten auf der Verpackung. Bilder und der daraus gelesene Text werden auf "
                    + "deinem Gerät verarbeitet und weder gespeichert noch übertragen."
            ),
            LegalSection(
                heading: "Löschung",
                body: "Du kannst dein Gastkonto und alle zugehörigen Daten jederzeit löschen, und zwar "
                    + "unter Einstellungen > Konto und Daten löschen. Das kann nicht rückgängig gemacht "
                    + "werden."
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
