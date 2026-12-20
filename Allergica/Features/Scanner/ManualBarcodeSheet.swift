import SwiftUI

/// Sheet for typing in the digits of a barcode instead of scanning it.
struct ManualBarcodeSheet: View {
    let onSubmit: (String) -> Void

    @State private var barcode = ""
    @FocusState private var isFieldFocused: Bool

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Text("Enter barcode")
                .font(.headline)
                .foregroundStyle(Theme.Palette.navy)
                .accessibilityAddTraits(.isHeader)

            TextField("Barcode", text: $barcode)
                .keyboardType(.numberPad)
                .font(.title2.monospacedDigit())
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.Palette.navy)
                .focused($isFieldFocused)
                .cardStyle()
                .onChange(of: barcode) { barcode = Barcode.digits(in: barcode) }

            Text("8 to 14 digits, printed below the bars.")
                .font(.subheadline)
                .foregroundStyle(Theme.Palette.secondaryText)

            Button("Check product") { onSubmit(barcode) }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(!Barcode.isValid(barcode))
        }
        .padding(Theme.Spacing.lg)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Theme.Palette.background)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .onAppear { isFieldFocused = true }
    }
}

#Preview {
    ManualBarcodeSheet { _ in }
}
