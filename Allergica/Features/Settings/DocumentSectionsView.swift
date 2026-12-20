import SwiftUI

/// Scrollable page of headed text blocks, used for legal documents and the deletion notice.
struct DocumentSectionsView: View {
    let sections: [LegalSection]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                ForEach(sections) { section in
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        if let heading = section.heading {
                            Text(heading)
                                .font(.headline)
                                .foregroundStyle(Theme.Palette.navy)
                        }
                        Text(section.body)
                            .font(.body)
                            .foregroundStyle(Theme.Palette.secondaryText)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Theme.Spacing.lg)
        }
        .background(Theme.Palette.background)
    }
}

#Preview {
    DocumentSectionsView(sections: LegalContent.disclaimer.sections)
}
