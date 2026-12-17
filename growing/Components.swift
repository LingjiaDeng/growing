import SwiftUI
import UIKit

/// A round, raised button that sinks down when pressed (the "coin" path node).
struct CoinButtonStyle: ButtonStyle {
    var face: Color
    var edge: Color
    var size: CGFloat = 74
    private let depth: CGFloat = 8

    func makeBody(configuration: Configuration) -> some View {
        let sink = configuration.isPressed ? depth : 0
        let height = size * 0.9
        ZStack(alignment: .top) {
            Ellipse()
                .fill(edge)
                .frame(width: size, height: height)
                .offset(y: depth)
            Ellipse()
                .fill(face)
                .frame(width: size, height: height)
                .overlay(alignment: .topLeading) {
                    // soft shine
                    Capsule()
                        .fill(.white.opacity(0.28))
                        .frame(width: size * 0.22, height: size * 0.10)
                        .rotationEffect(.degrees(-35))
                        .offset(x: size * 0.18, y: size * 0.16)
                }
                .overlay { configuration.label }
                .offset(y: sink)
        }
        .frame(width: size, height: height + depth, alignment: .top)
        .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }
}

/// A wide, raised rounded-rectangle button (used for the main action in sheets).
struct ChunkyButtonStyle: ButtonStyle {
    var face: Color
    var edge: Color
    var foreground: Color = .white
    /// Smaller text and padding, for buttons inside cards.
    var compact = false
    private let depth: CGFloat = 5

    func makeBody(configuration: Configuration) -> some View {
        let sink = configuration.isPressed ? depth : 0
        configuration.label
            .font(.brand(compact ? .subheadline : .headline, .heavy))
            .textCase(.uppercase)
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, compact ? 10 : 15)
            .background(RoundedRectangle(cornerRadius: 16).fill(face))
            .offset(y: sink)
            .background(
                RoundedRectangle(cornerRadius: 16).fill(edge).offset(y: depth)
            )
            .padding(.bottom, depth)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }
}

/// Small speech-bubble label that bobs up and down above the next node.
struct NextBubble: View {
    var color: Color
    @State private var up = false

    var body: some View {
        Text("NEXT")
            .font(.brand(.caption, .heavy))
            .foregroundStyle(color)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.appBackground)
                    .stroke(Color.edgeGray, lineWidth: 2)
            )
            .overlay(alignment: .bottom) {
                Image(systemName: "arrowtriangle.down.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(Color.edgeGray)
                    .offset(y: 8)
            }
            .offset(y: up ? -4 : 2)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                    up = true
                }
            }
    }
}

/// Wraps text so its lines come out roughly equal in length (like CSS
/// `text-wrap: balance`): keeps the same number of lines as a normal wrap,
/// but uses the narrowest width that still fits, then centers it.
struct BalancedLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let text = subviews.first else { return .zero }
        let (width, height) = balanced(text, maxWidth: proposal.width)
        return CGSize(width: proposal.width ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let text = subviews.first else { return }
        let (width, _) = balanced(text, maxWidth: bounds.width)
        text.place(at: CGPoint(x: bounds.midX, y: bounds.minY), anchor: .top,
                   proposal: ProposedViewSize(width: width, height: nil))
    }

    private func balanced(_ text: LayoutSubview, maxWidth: CGFloat?) -> (CGFloat, CGFloat) {
        let full = text.sizeThatFits(ProposedViewSize(width: maxWidth, height: nil))
        var low: CGFloat = 0
        var high = full.width
        // Binary-search the narrowest width that doesn't add an extra line.
        for _ in 0..<14 {
            let mid = (low + high) / 2
            let height = text.sizeThatFits(ProposedViewSize(width: mid, height: nil)).height
            if height <= full.height + 0.5 { high = mid } else { low = mid }
        }
        return (ceil(high), full.height)
    }
}

/// A raised, full-width card that sinks when pressed (used for tappable rows).
struct RaisedCardButtonStyle: ButtonStyle {
    private let depth: CGFloat = 5

    func makeBody(configuration: Configuration) -> some View {
        let sink = configuration.isPressed ? depth : 0
        configuration.label
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 18).fill(Color.cardBackground))
            .offset(y: sink)
            .background(RoundedRectangle(cornerRadius: 18).fill(Color.edgeGray).offset(y: depth))
            .padding(.bottom, depth)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }
}
