import SwiftUI

struct SplashView: View {
    let onFinished: () -> Void

    @State private var dotScale: CGFloat = 1.0
    @State private var opacity: Double = 1.0
    @State private var appeared = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Red top half
                VStack(spacing: 0) {
                    Color.red
                    Color.white
                }
                .ignoresSafeArea()

                // Center dot
                Circle()
                    .fill(Color(.systemGray2))
                    .frame(width: 28, height: 28)
                    .scaleEffect(dotScale)
            }
        }
        .opacity(opacity)
        .onAppear {
            guard !appeared else { return }
            appeared = true

            // Pulse the dot
            withAnimation(.easeInOut(duration: 0.8).repeatCount(2, autoreverses: true)) {
                dotScale = 1.3
            }

            // Dismiss after 2 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(.easeOut(duration: 0.4)) {
                    opacity = 0
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    onFinished()
                }
            }
        }
    }
}
