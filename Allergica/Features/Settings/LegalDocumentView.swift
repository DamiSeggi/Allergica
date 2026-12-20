import SwiftUI

/// Scrollable text page for a legal document.
struct LegalDocumentView: View {
    let document: LegalContent.Document

    var body: some View {
        DocumentSectionsView(sections: document.sections)
            .navigationTitle(document.title)
            .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        LegalDocumentView(document: LegalContent.disclaimer)
    }
}
