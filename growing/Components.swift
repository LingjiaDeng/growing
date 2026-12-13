import SwiftUI

let gold = Color(hue: 0.12, saturation: 0.70, brightness: 0.96)
let goldShade = Color(hue: 0.10, saturation: 0.80, brightness: 0.76)

#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

/// System colors that work on both iOS and macOS (UIKit-only names like
/// `.systemBackground` don't exist on Mac).
extension Color {
    #if canImport(UIKit)
    static let appBackground = Color(uiColor: .systemBackground)
    static let cardBackground = Color(uiColor: .secondarySystemBackground)
    static let edgeGray = Color(uiColor: .systemGray4)
    static let lockedGray = Color(uiColor: .systemGray3)
    #else
    static let appBackground = Color(nsColor: .windowBackgroundColor)
    static let cardBackground = Color(nsColor: .controlBackgroundColor)
    static let edgeGray = Color(nsColor: .systemGray).opacity(0.45)
    static let lockedGray = Color(nsColor: .systemGray).opacity(0.6)
    #endif
}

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
    private let depth: CGFloat = 5

    func makeBody(configuration: Configuration) -> some View {
        let sink = configuration.isPressed ? depth : 0
        configuration.label
            .font(.headline.weight(.heavy))
            .textCase(.uppercase)
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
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
            .font(.caption.weight(.heavy))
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
