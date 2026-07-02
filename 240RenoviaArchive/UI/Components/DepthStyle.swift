import SwiftUI

/// Static depth tokens — no animations, no blur, single shadow per surface via `compositingGroup`.
enum DepthStyle {
    enum Radius {
        static let card: CGFloat = 18
        static let button: CGFloat = 14
        static let chip: CGFloat = 12
        static let pill: CGFloat = 24
    }

    static func surfaceGradient() -> LinearGradient {
        LinearGradient(
            colors: [Color("AppSurface"), Color("AppBackground").opacity(0.55)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static func primaryGradient() -> LinearGradient {
        LinearGradient(
            colors: [Color("AppPrimary"), Color("AppAccent")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static func accentSoftGradient() -> LinearGradient {
        LinearGradient(
            colors: [Color("AppAccent").opacity(0.28), Color("AppPrimary").opacity(0.12)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static func insetGradient() -> LinearGradient {
        LinearGradient(
            colors: [Color("AppBackground").opacity(0.75), Color("AppBackground").opacity(0.35)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static func screenGradient() -> LinearGradient {
        LinearGradient(
            colors: [Color("AppBackground"), Color("AppSurface"), Color("AppBackground")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

enum DepthElevation {
    case low
    case card
    case raised
    case floating

    var opacity: Double {
        switch self {
        case .low: return 0.10
        case .card: return 0.16
        case .raised: return 0.22
        case .floating: return 0.30
        }
    }

    var radius: CGFloat {
        switch self {
        case .low: return 4
        case .card: return 8
        case .raised: return 12
        case .floating: return 16
        }
    }

    var y: CGFloat {
        switch self {
        case .low: return 2
        case .card: return 4
        case .raised: return 6
        case .floating: return 10
        }
    }
}

extension View {
    /// Rasterize once, then apply a single shadow — cheaper in scroll views.
    func depthShadow(_ elevation: DepthElevation = .card, enabled: Bool = true) -> some View {
        compositingGroup()
            .shadow(
                color: enabled ? Color.black.opacity(elevation.opacity) : .clear,
                radius: enabled ? elevation.radius : 0,
                y: enabled ? elevation.y : 0
            )
    }

    func depthBorder(cornerRadius: CGFloat, highlight: Double = 0.14) -> some View {
        overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color("AppTextPrimary").opacity(highlight),
                            Color("AppTextSecondary").opacity(highlight * 0.35)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
    }

    func depthSurface(cornerRadius: CGFloat = DepthStyle.Radius.card, elevation: DepthElevation = .card) -> some View {
        background(DepthStyle.surfaceGradient())
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .depthBorder(cornerRadius: cornerRadius)
            .depthShadow(elevation)
    }

    func depthInset(cornerRadius: CGFloat = DepthStyle.Radius.chip) -> some View {
        background(DepthStyle.insetGradient())
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color("AppTextSecondary").opacity(0.08), lineWidth: 1)
            )
    }

    func depthPrimaryFill(cornerRadius: CGFloat = DepthStyle.Radius.button) -> some View {
        background(DepthStyle.primaryGradient())
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color("AppTextPrimary").opacity(0.18), lineWidth: 1)
            )
            .depthShadow(.raised)
    }
}

/// Lightweight ambient glow — static, drawn once, no blur modifier.
struct AmbientGlow: View {
    var color: Color = Color("AppPrimary")
    var size: CGFloat = 220
    var opacity: Double = 0.18
    var alignment: Alignment = .topTrailing

    var body: some View {
        RadialGradient(
            colors: [color.opacity(opacity), color.opacity(0)],
            center: .center,
            startRadius: 0,
            endRadius: size * 0.5
        )
        .frame(width: size, height: size)
        .allowsHitTesting(false)
    }
}
