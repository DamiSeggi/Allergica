import SwiftUI

/// First-use flow: pick allergies, then continue to the Scan tab.
struct OnboardingView: View {
    @Environment(AllergyStore.self) private var store
    let onFinish: () -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: Theme.Spacing.md) {
                    BrandMark()
                    Text("Select your allergies so we can check products for you. You can change this anytime.")
                        .font(.body)
                        .foregroundStyle(Theme.Palette.secondaryText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, Theme.Spacing.lg)
                .padding(.top, Theme.Spacing.sm)

                AllergenSelectionList()

                VStack(spacing: Theme.Spacing.sm) {
                    Button("Continue", action: onFinish)
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(store.selectedKeys.isEmpty)
                    if store.selectedKeys.isEmpty {
                        Text("Select at least one allergy to continue.")
                            .font(.footnote)
                            .foregroundStyle(Theme.Palette.secondaryText)
                    }
                }
                .padding(Theme.Spacing.lg)
                .background(Theme.Palette.background)
            }
            .background(Theme.Palette.background)
            .navigationTitle("Welcome to Allergica")
        }
    }
}

#Preview {
    OnboardingView {}
        .environment(AllergyStore())
}
