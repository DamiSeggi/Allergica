import SwiftUI

/// First-use flow: pick allergies, then continue to the Scan tab.
struct OnboardingView: View {
    let onFinish: () -> Void

    @Environment(AllergyStore.self) private var store

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                AllergenSelectionList {
                    introduction
                    privacyNotice
                }
                footer
            }
            .background(Theme.Palette.background)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    /// Logo, title and a short explanation, centered. The title sits in the scrolling content, where it can wrap,
    /// instead of in a navigation bar title.
    private var introduction: some View {
        VStack(spacing: Theme.Spacing.md) {
            BrandMark(size: Theme.Size.onboardingLogo)
            VStack(spacing: Theme.Spacing.sm) {
                Text("Welcome to Allergica")
                    .font(.title.bold())
                    .foregroundStyle(Theme.Palette.navy)
                    .accessibilityAddTraits(.isHeader)
                Text("Select your allergies so we can check products for you. You can change this anytime.")
                    .font(.body)
                    .foregroundStyle(Theme.Palette.secondaryText)
            }
            .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Theme.Spacing.lg)
        .padding(.bottom, Theme.Spacing.sm)
    }

    /// Selected allergies are saved right away, so the notice is part of the list they are chosen from.
    private var privacyNotice: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.comfortable) {
            Image(systemName: "lock.shield")
                .font(.title3)
                .foregroundStyle(Theme.Palette.accent)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Your allergies are health data, stored in the EU (Ireland).")
                    .foregroundStyle(Theme.Palette.secondaryText)
                NavigationLink {
                    LegalDocumentView(document: LegalContent.privacy)
                } label: {
                    Text("Privacy policy")
                        .fontWeight(.semibold)
                        .foregroundStyle(Theme.Palette.accent)
                }
            }
            .font(.footnote)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var footer: some View {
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
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity)
        .background(Theme.Palette.background)
        .overlay(alignment: .top) {
            Theme.Palette.separator.frame(height: Theme.Size.hairline)
        }
    }
}

#Preview {
    OnboardingView {}
        .environment(AllergyStore())
        .environment(NetworkMonitor())
}
