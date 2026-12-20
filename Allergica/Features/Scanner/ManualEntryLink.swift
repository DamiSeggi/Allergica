import SwiftUI

/// Low-key text link to manual barcode entry, the fallback to scanning.
struct ManualEntryLink: View {
    /// Without a camera there is no failed scan to ask about, so only the alternative is offered.
    let isCameraAvailable: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            label
                .font(.subheadline)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.minimumTapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder private var label: some View {
        if isCameraAvailable {
            // Stacks the two parts if they are too long for one line.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.xs) { questionAndAction }
                VStack(spacing: Theme.Spacing.xxs) { questionAndAction }
            }
        } else {
            actionText("Or type the number")
        }
    }

    @ViewBuilder private var questionAndAction: some View {
        Text("Won't scan?")
            .foregroundStyle(Theme.Palette.secondaryText)
        actionText("Type the number")
    }

    private func actionText(_ title: LocalizedStringResource) -> some View {
        Text(title)
            .fontWeight(.semibold)
            .foregroundStyle(Theme.Palette.accent)
    }
}

#Preview {
    VStack {
        ManualEntryLink(isCameraAvailable: true) {}
        ManualEntryLink(isCameraAvailable: false) {}
    }
}
