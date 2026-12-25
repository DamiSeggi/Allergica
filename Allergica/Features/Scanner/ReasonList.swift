import SwiftUI

/// The reasons behind the rating, one tinted row per reason. Each row is as wide as its text.
struct ReasonList: View {
    let reasons: [CompatibilityResult.Reason]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Details")
                .font(.headline)
                .foregroundStyle(Theme.Palette.navy)
            ForEach(Array(reasons.enumerated()), id: \.offset) { _, reason in
                HStack(spacing: Theme.Spacing.comfortable) {
                    Image(systemName: symbol(for: reason))
                        .foregroundStyle(color(for: reason))
                        .accessibilityHidden(true)
                    Text(reason.text)
                        .font(.subheadline)
                        .foregroundStyle(Theme.Palette.navy)
                }
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm)
                .tinted(color(for: reason), cornerRadius: Theme.Radius.small)
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func color(for reason: CompatibilityResult.Reason) -> Color {
        if case .contains = reason { Theme.Palette.statusNotOK } else { Theme.Palette.statusUncertain }
    }

    private func symbol(for reason: CompatibilityResult.Reason) -> String {
        switch reason {
        case .contains: "xmark.circle.fill"
        case .mayContain, .unspecifiedType, .incompleteProductData, .unrecognizedAllergenInfo,
             .unsupportedIngredientLanguage, .readFromPhoto:
            "exclamationmark.circle.fill"
        }
    }
}
