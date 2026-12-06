import SwiftUI

struct KeycapView: View {
    enum Style {
        case hero
        case pill
        case board
    }

    let text: String
    var subtext: String? = nil
    var isPressed: Bool = false
    var isModifier: Bool = false
    var hasBind: Bool = false
    var style: Style = .hero

    var body: some View {
        VStack(spacing: 1) {
            Text(text)
                .font(primaryFont)
                .fontWeight(isPressed ? .bold : .semibold)
                .foregroundStyle(foregroundColor)
                .lineLimit(1)
                .minimumScaleFactor(0.65)

            if let subtext, !subtext.isEmpty, style == .board {
                Text(subtext)
                    .font(.system(size: 8, weight: .medium, design: .rounded))
                    .foregroundStyle(isPressed ? Color.white.opacity(0.9) : Color.secondary)
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, verticalPadding)
        .frame(minWidth: minWidth, minHeight: minHeight)
        .background(backgroundShape)
        .overlay(borderShape)
        .overlay(alignment: .topTrailing) {
            if hasBind && style == .board {
                Circle()
                    .fill(Color.orange)
                    .frame(width: 5, height: 5)
                    .padding(4)
            }
        }
        .scaleEffect(isPressed ? 0.96 : 1.0)
        .shadow(
            color: isPressed ? Color.accentColor.opacity(0.45) : Color.black.opacity(0.22),
            radius: isPressed ? 8 : 2,
            y: isPressed ? 0 : 2
        )
        .animation(.spring(response: 0.16, dampingFraction: 0.78), value: isPressed)
    }

    private var primaryFont: Font {
        switch style {
        case .hero:
            return .system(size: 26, weight: .semibold, design: .rounded)
        case .pill:
            return .system(size: 13, weight: .semibold, design: .rounded)
        case .board:
            return .system(size: 11, weight: .medium, design: .rounded)
        }
    }

    private var horizontalPadding: CGFloat {
        switch style {
        case .hero: return 14
        case .pill: return 8
        case .board: return 4
        }
    }

    private var verticalPadding: CGFloat {
        switch style {
        case .hero: return 10
        case .pill: return 4
        case .board: return 4
        }
    }

    private var minWidth: CGFloat? {
        switch style {
        case .hero: return 52
        case .pill: return 26
        case .board: return nil
        }
    }

    private var minHeight: CGFloat? {
        switch style {
        case .hero: return 52
        case .pill: return 26
        case .board: return 36
        }
    }

    private var cornerRadius: CGFloat {
        switch style {
        case .hero: return 12
        case .pill: return 6
        case .board: return 6
        }
    }

    private var foregroundColor: Color {
        if isPressed { return .white }
        return .primary
    }

    @ViewBuilder
    private var backgroundShape: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        if isPressed {
            shape.fill(
                LinearGradient(
                    colors: [Color.accentColor, Color.accentColor.opacity(0.82)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        } else if isModifier {
            shape.fill(Color(nsColor: .controlBackgroundColor).opacity(0.9))
        } else {
            shape.fill(Color(nsColor: .controlBackgroundColor))
        }
    }

    private var borderShape: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .strokeBorder(
                isPressed ? Color.white.opacity(0.45) : Color.primary.opacity(0.16),
                lineWidth: isPressed ? 1.5 : 1
            )
    }
}
