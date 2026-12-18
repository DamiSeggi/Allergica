import SwiftUI

/// Content that is revealed from the top and hidden again from the bottom by animating its height.
struct ExpandableContent<Content: View>: View {
    let isExpanded: Bool
    @ViewBuilder let content: Content

    var body: some View {
        RevealLayout(progress: isExpanded ? 1 : 0) {
            content
        }
        .clipped()
        .allowsHitTesting(isExpanded)
        .accessibilityHidden(!isExpanded)
    }
}

/// Lays out its single child at its natural height scaled by `progress`, anchored at the top.
private struct RevealLayout: Layout {
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache _: inout ()) -> CGSize {
        guard let child = subviews.first else { return .zero }
        let size = child.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
        return CGSize(width: size.width, height: size.height * progress)
    }

    func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
        subviews.first?.place(
            at: bounds.origin,
            anchor: .topLeading,
            proposal: ProposedViewSize(width: bounds.width, height: nil)
        )
    }
}

#Preview {
    struct Demo: View {
        @State private var isExpanded = false

        var body: some View {
            VStack(alignment: .leading) {
                Button("Toggle") { withAnimation(Theme.Motion.disclosure) { isExpanded.toggle() } }
                ExpandableContent(isExpanded: isExpanded) {
                    Text("Line one\nLine two\nLine three")
                }
                Text("Below")
            }
            .padding()
        }
    }
    return Demo()
}
