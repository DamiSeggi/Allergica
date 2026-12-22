import SwiftUI
import UIKit

/// List row that reveals a delete button when swiped to the left and deletes on a long swipe.
/// A custom take on `swipeActions`, which offers no way to shorten the distance of a long swipe.
struct SwipeToDeleteRow<ID: Hashable, Content: View>: View {
    let id: ID
    /// The row whose delete button is revealed; only one row is open at a time.
    @Binding var openRowID: ID?
    /// A disabled row can't be swiped and offers no delete action.
    var isEnabled = true
    /// Name of the delete action for VoiceOver.
    var actionName: LocalizedStringKey = "Delete"
    let onDelete: () -> Void
    @ViewBuilder let content: Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var offset: CGFloat = 0
    @State private var startOffset: CGFloat?
    @State private var width: CGFloat = 0
    @State private var isRemoving = false

    /// Share of the row width that has to be uncovered to delete on release.
    private let deleteThreshold: CGFloat = 0.35
    /// Seconds of finger movement added to the position when deciding whether the row stays open.
    private let flickProjectionTime: CGFloat = 0.15
    /// Upper limit for the start speed of the release spring, which keeps its overshoot small.
    private let maximumSpringVelocity: CGFloat = 10

    private var revealedWidth: CGFloat {
        max(-offset, 0)
    }

    private var isPastThreshold: Bool {
        width > 0 && revealedWidth > width * deleteThreshold
    }

    var body: some View {
        content
            .background(Theme.Palette.background)
            .offset(x: offset)
            .background(alignment: .trailing) { deleteButton }
            .opacity(isRemoving ? 0 : 1)
            .onGeometryChange(for: CGFloat.self, of: \.size.width) { width = $0 }
            .gesture(HorizontalPanGesture(isEnabled: isEnabled, onChange: drag, onEnd: release))
            .sensoryFeedback(.impact, trigger: isPastThreshold) { _, isPast in isPast }
            .accessibilityActions {
                if isEnabled {
                    Button(actionName, action: delete)
                }
            }
            .onChange(of: openRowID) {
                if openRowID != id {
                    withAnimation(resolved(Theme.Motion.swipe)) { offset = 0 }
                }
            }
    }

    private var deleteButton: some View {
        DeleteSwipeButton(
            revealedWidth: revealedWidth,
            isPastThreshold: isPastThreshold,
            animation: resolved(Theme.Motion.swipe),
            action: delete
        )
    }

    private func drag(translation: CGFloat) {
        let start = startOffset ?? offset
        startOffset = start
        // Following the finger is animated too. In a fast flick, movement and release can fall into the
        // same frame, where an unanimated movement would swallow the animation of the release.
        withAnimation(resolved(Theme.Motion.swipeDrag)) {
            if openRowID != id {
                openRowID = id
            }
            offset = min(start + translation, 0)
        }
    }

    /// Deleting depends on the distance alone; opening and closing also respect the speed of a flick.
    private func release(velocity: CGFloat, isCancelled: Bool) {
        // Reset after the animated change: a plain state change before it would drop the animation.
        defer { startOffset = nil }
        if !isCancelled, isPastThreshold {
            delete()
            return
        }
        let projectedOffset = offset + velocity * flickProjectionTime
        let opens = !isCancelled && -projectedOffset > Theme.Size.swipeButton / 2
        let target = opens ? -Theme.Size.swipeButton : 0
        let spring = Theme.Motion.swipeRelease(velocity: relativeVelocity(velocity, towards: target))
        withAnimation(resolved(spring)) {
            offset = target
        }
        if !opens {
            openRowID = nil
        }
    }

    /// The finger speed in the unit a spring expects: remaining distances per second.
    private func relativeVelocity(_ velocity: CGFloat, towards target: CGFloat) -> CGFloat {
        let distance = target - offset
        guard abs(distance) > 1 else { return 0 }
        return min(max(velocity / distance, -maximumSpringVelocity), maximumSpringVelocity)
    }

    /// Slides and fades the row out, then removes it, so the rows below close an empty gap.
    private func delete() {
        withAnimation(resolved(Theme.Motion.standard), completionCriteria: .logicallyComplete) {
            offset = -width
            isRemoving = true
        } completion: {
            onDelete()
        }
    }

    private func resolved(_ animation: Animation) -> Animation? {
        Theme.Motion.resolved(animation, reduceMotion: reduceMotion)
    }
}

/// A round button that stretches into a capsule when pulled further.
/// Past the threshold its symbol moves to the leading end.
private struct DeleteSwipeButton: View, Animatable {
    /// Width uncovered by the swipe. Animatable, so the shape is redrawn for every step of an animation.
    var revealedWidth: CGFloat
    let isPastThreshold: Bool
    let animation: Animation?
    let action: () -> Void

    var animatableData: CGFloat {
        get { revealedWidth }
        set { revealedWidth = newValue }
    }

    var body: some View {
        // A bouncing spring can overshoot below zero.
        let width = max(revealedWidth, 0)
        let diameter = Theme.Size.swipeCircle
        let capsuleWidth = max(width - (Theme.Size.swipeButton - diameter), diameter)
        let progress = min(width / Theme.Size.swipeButton, 1)

        Button(action: action) {
            Capsule()
                .fill(Theme.Palette.accent)
                .frame(width: capsuleWidth, height: diameter)
                .overlay(alignment: isPastThreshold ? .leading : .center) {
                    Image(systemName: "trash.fill")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.white)
                        .symbolEffect(.bounce, value: isPastThreshold)
                        .padding(.horizontal, isPastThreshold ? Theme.Spacing.md : 0)
                }
                .scaleEffect(progress)
                .opacity(progress)
                .animation(animation, value: isPastThreshold)
                .frame(maxHeight: .infinity)
        }
        .buttonStyle(NoHighlightButtonStyle())
        .frame(width: width)
        .clipped()
        .accessibilityHidden(true)
    }
}

/// Pan that only starts for mostly horizontal movements, so vertical scrolling stays untouched.
private struct HorizontalPanGesture: UIGestureRecognizerRepresentable {
    let isEnabled: Bool
    let onChange: (_ translation: CGFloat) -> Void
    let onEnd: (_ velocity: CGFloat, _ isCancelled: Bool) -> Void

    func makeCoordinator(converter _: CoordinateSpaceConverter) -> Coordinator {
        Coordinator()
    }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let recognizer = UIPanGestureRecognizer()
        recognizer.delegate = context.coordinator
        return recognizer
    }

    func updateUIGestureRecognizer(_ recognizer: UIPanGestureRecognizer, context _: Context) {
        recognizer.isEnabled = isEnabled
    }

    func handleUIGestureRecognizerAction(_ recognizer: UIPanGestureRecognizer, context: Context) {
        switch recognizer.state {
        case .began, .changed:
            context.coordinator.lastMovementTime = CACurrentMediaTime()
            onChange(recognizer.translation(in: nil).x)
        case .ended:
            // The recognizer keeps reporting the last speed even if the finger rested before lifting.
            let isResting = CACurrentMediaTime() - context.coordinator.lastMovementTime > Coordinator.restingDuration
            onEnd(isResting ? 0 : recognizer.velocity(in: nil).x, false)
        case .cancelled, .failed: onEnd(0, true)
        default: break
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        /// Time without movement after which the finger counts as resting.
        static let restingDuration: CFTimeInterval = 0.1

        var lastMovementTime: CFTimeInterval = 0

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            guard let pan = gestureRecognizer as? UIPanGestureRecognizer else { return false }
            let velocity = pan.velocity(in: nil)
            return abs(velocity.x) > abs(velocity.y)
        }
    }
}

#Preview {
    struct Demo: View {
        @State private var openRowID: UUID?
        @State private var rows = [UUID(), UUID(), UUID()]

        var body: some View {
            List {
                ForEach(rows, id: \.self) { row in
                    SwipeToDeleteRow(id: row, openRowID: $openRowID) {
                        withAnimation { rows.removeAll { $0 == row } }
                    } content: {
                        Text(verbatim: row.uuidString.prefix(8).description)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                    }
                    .listRowInsets(EdgeInsets())
                }
            }
            .listStyle(.plain)
        }
    }
    return Demo()
}
