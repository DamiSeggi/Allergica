import Foundation

extension LegalContent {
    static let italian = Texts(
        dataSources: italianDataSources,
        disclaimer: italianDisclaimer,
        privacy: italianPrivacy,
        imprint: italianImprint
    )

    static let italianDataSources = LegalContent.Document(
        title: "Fonti dei dati",
        systemImage: "externaldrive",
        sections: [
            LegalSection(
                heading: "Open Food Facts",
                body: "I nomi dei prodotti, gli ingredienti, le informazioni sugli allergeni e le "
                    + "immagini dei prodotti provengono da Open Food Facts (openfoodfacts.org), un "
                    + "database alimentare libero e collaborativo gestito da una comunità di "
                    + "collaboratori."
            ),
            LegalSection(
                heading: "Licenze",
                body: "Il database di Open Food Facts è disponibile con la licenza Open Database "
                    + "License (ODbL). I singoli contenuti sono disponibili con la Database Contents "
                    + "License e le immagini dei prodotti con la licenza Creative Commons "
                    + "Attribuzione - Condividi allo stesso modo."
            ),
            LegalSection(
                heading: "Accuratezza",
                body: "Poiché chiunque può contribuire, i dati possono essere incompleti, non "
                    + "aggiornati o errati. Allergica non è affiliata a Open Food Facts. Controlla "
                    + "sempre la confezione prima di consumare un prodotto."
            ),
            LegalSection(
                heading: "Illustrazioni",
                body: "Le illustrazioni degli alimenti provengono da Fluent Emoji di Microsoft (stile 3D) e sono usate "
                    + "con licenza MIT."
            ),
            LegalSection(heading: "Licenza di Fluent Emoji (testo originale)", body: fluentEmojiLicense)
        ]
    )

    static let italianDisclaimer = LegalContent.Document(
        title: "Avvertenza medica",
        systemImage: "cross.case",
        sections: [
            LegalSection(
                heading: "Nessuna consulenza medica",
                body: "Allergica ti aiuta a confrontare gli alimenti confezionati con le tue "
                    + "allergie. Non fornisce consulenza medica, diagnosi o trattamenti."
            ),
            LegalSection(
                heading: "Fa fede la confezione",
                body: "Leggi sempre gli ingredienti e le informazioni sugli allergeni riportati sulla "
                    + "confezione prima di consumare un prodotto o darlo a un'altra persona. La "
                    + "confezione ha la precedenza su qualsiasi informazione mostrata in questa app."
            ),
            LegalSection(
                heading: "I dati possono essere errati",
                body: "I dati dei prodotti provengono da Open Food Facts, un database gestito dalla "
                    + "comunità. Possono essere incompleti, non aggiornati o errati, e i produttori "
                    + "possono modificare le ricette."
            ),
            LegalSection(
                heading: "Cosa significano le valutazioni",
                body: "OK significa che nei dati disponibili non è stato trovato nessuno degli allergeni "
                    + "selezionati. Non è una garanzia. Non OK significa che è stato trovato uno dei tuoi "
                    + "allergeni. Incerto significa che i dati sono mancanti, incompleti o ambigui, "
                    + "oppure che il prodotto può contenere tracce di uno dei tuoi allergeni. I prodotti "
                    + "vengono controllati in base alle informazioni sugli allergeni e all'elenco degli "
                    + "ingredienti. Per gli allergeni al di fuori dei 14 allergeni principali dell'UE è "
                    + "disponibile solo l'elenco degli ingredienti, che può non rivelare ingredienti "
                    + "nascosti in aromi o ingredienti composti. Se hai dubbi, non consumare il prodotto."
            ),
            LegalSection(
                heading: "Foto della confezione",
                body: "Se fotografi gli ingredienti, il testo viene letto automaticamente e può essere "
                    + "letto male o in modo incompleto. Un risultato di questo tipo non è mai valutato "
                    + "come OK. Controlla sempre la confezione di persona."
            ),
            LegalSection(
                heading: "In caso di emergenza",
                body: "Se hai una reazione allergica, rivolgiti immediatamente a un medico. In caso di "
                    + "difficoltà respiratorie o sintomi gravi, chiama subito il numero di emergenza (144 "
                    + "in Svizzera, 112 nell'UE)."
            )
        ]
    )

    static let italianPrivacy = LegalContent.Document(
        title: "Informativa sulla privacy",
        systemImage: "hand.raised",
        sections: [
            LegalSection(
                heading: "Utilizzo come ospite",
                body: "Allergica funziona senza account. All'apertura dell'app viene creata una "
                    + "sessione ospite anonima. Non vengono raccolti nome, indirizzo e-mail o numero "
                    + "di telefono."
            ),
            LegalSection(
                heading: "Dati memorizzati",
                body: "Le allergie selezionate, i prodotti preferiti e la cronologia delle scansioni sono "
                    + "memorizzati presso il nostro fornitore di backend, Supabase, su server in Irlanda "
                    + "(UE), e collegati alla tua sessione ospite anonima. Le allergie sono dati "
                    + "sanitari. Per ogni prodotto sono inclusi il codice a barre, il nome, la marca, il "
                    + "link all'immagine, l'elenco degli ingredienti, le informazioni su allergeni e "
                    + "tracce, gli allergeni che hanno determinato la valutazione, la valutazione e l'ora "
                    + "della scansione. Supabase tratta inoltre dati tecnici, come il tuo indirizzo IP, "
                    + "quando l'app si connette. Una copia di allergie, preferiti e cronologia è "
                    + "conservata sul tuo dispositivo, così l'app può mostrarli senza connessione a "
                    + "Internet. Questa copia non è inclusa nei backup del dispositivo e viene eliminata "
                    + "insieme al tuo account."
            ),
            LegalSection(
                heading: "Ricerca dei prodotti",
                body: "Quando scansioni un codice a barre, questo viene inviato a Open Food Facts per "
                    + "recuperare i dati del prodotto. Open Food Facts riceve il tuo indirizzo IP con la "
                    + "richiesta, così come quando le immagini dei prodotti vengono caricate dai suoi "
                    + "server. Le tue allergie non vengono inviate a Open Food Facts."
            ),
            LegalSection(
                heading: "Fotocamera",
                body: "La fotocamera viene utilizzata solo per leggere i codici a barre e, se lo scegli, gli "
                    + "ingredienti sulla confezione. Le immagini e il testo che ne viene letto "
                    + "vengono elaborati sul tuo dispositivo e non vengono né salvati né trasmessi."
            ),
            LegalSection(
                heading: "Eliminazione",
                body: "Puoi eliminare in qualsiasi momento il tuo account ospite e tutti i dati "
                    + "associati da Impostazioni > Elimina account e dati. L'operazione non può "
                    + "essere annullata."
            ),
            LegalSection(
                heading: "Contatto",
                body: "Damian Segginger\nIm Nebengraben 19\n4107 Ettingen BL\nSvizzera\n\n"
                    + "E-mail: damiansegginger@gmail.com"
            )
        ]
    )

    static let italianImprint = LegalContent.Document(
        title: "Note legali",
        systemImage: "building.2",
        sections: [
            LegalSection(
                heading: nil,
                body: "Damian Segginger\nIm Nebengraben 19\n4107 Ettingen BL\nSvizzera\n\n"
                    + "E-mail: damiansegginger@gmail.com"
            )
        ]
    )
}
