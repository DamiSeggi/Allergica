import SwiftUI

/// Search field that scrolls with its content, for screens where a header has to sit above it.
struct AllergenSearchField: View {
    @Binding var text: String

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Theme.Palette.secondaryText)
                .accessibilityHidden(true)
            TextField("Search allergens", text: $text)
                .submitLabel(.search)
            if !text.isEmpty {
                Button("Clear", systemImage: "xmark.circle.fill") {
                    text = ""
                }
                .labelStyle(.iconOnly)
                .foregroundStyle(Theme.Palette.secondaryText)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: Theme.Size.minimumTapTarget)
        .background(Theme.Palette.surface, in: RoundedRectangle(cornerRadius: Theme.Radius.button))
    }
}

#Preview {
    AllergenSearchField(text: .constant("milk"))
        .padding()
}
