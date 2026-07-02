import SwiftUI

struct AppBackgroundView: View {
    var body: some View {
        ZStack {
            DepthStyle.screenGradient()

            // Static ambient blobs — no blur, no animation
            AmbientGlow(color: Color("AppPrimary"), size: 280, opacity: 0.14, alignment: .topTrailing)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .offset(x: 60, y: -40)

            AmbientGlow(color: Color("AppAccent"), size: 240, opacity: 0.10, alignment: .bottomLeading)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                .offset(x: -50, y: 120)

            // Sparse dot grid — wider spacing for GPU savings
            Canvas { context, size in
                let spacing: CGFloat = 40
                var x: CGFloat = 0
                while x < size.width + spacing {
                    var y: CGFloat = 0
                    while y < size.height + spacing {
                        let rect = CGRect(x: x, y: y, width: 1.5, height: 1.5)
                        context.fill(
                            Path(ellipseIn: rect),
                            with: .color(Color("AppTextSecondary").opacity(0.10))
                        )
                        y += spacing
                    }
                    x += spacing
                }
            }
            .allowsHitTesting(false)
            .drawingGroup(opaque: false)
        }
        .ignoresSafeArea()
    }
}
