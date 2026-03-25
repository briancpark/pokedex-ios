import SwiftUI
import AVFoundation

struct CameraContainerView: View {
    @ObservedObject var viewModel: PokedexViewModel
    @StateObject private var cameraManager = CameraManager()
    @State private var showResult = false
    @State private var flashOpacity: Double = 0

    var body: some View {
        ZStack {
            // Camera preview
            CameraPreview(session: cameraManager.session)
                .ignoresSafeArea()

            // Shutter flash
            Color.white
                .opacity(flashOpacity)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            // UI overlay
            VStack {
                Spacer()

                // Classification status
                if viewModel.isClassifying {
                    HStack(spacing: 8) {
                        ProgressView()
                            .tint(.white)
                        Text("Identifying Pokémon...")
                            .font(.subheadline)
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(.bottom, 12)
                }

                // Shutter button
                Button(action: capturePhoto) {
                    ZStack {
                        Circle()
                            .fill(.white)
                            .frame(width: 72, height: 72)
                        Circle()
                            .stroke(.white, lineWidth: 4)
                            .frame(width: 82, height: 82)
                    }
                }
                .disabled(viewModel.isClassifying)
                .opacity(viewModel.isClassifying ? 0.5 : 1.0)
                .padding(.bottom, 40)
            }

            // Swipe hints
            VStack {
                Spacer()
                HStack {
                    Image(systemName: "chevron.left")
                        .foregroundStyle(.white.opacity(0.4))
                        .padding(.leading, 8)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.white.opacity(0.4))
                        .padding(.trailing, 8)
                }
                .padding(.bottom, 130)
            }
        }
        .onAppear {
            cameraManager.start()
        }
        .onDisappear {
            cameraManager.stop()
        }
        .sheet(isPresented: $showResult) {
            if let result = viewModel.lastResult {
                ResultView(result: result, viewModel: viewModel)
            }
        }
    }

    private func capturePhoto() {
        // Flash effect
        withAnimation(.easeIn(duration: 0.05)) {
            flashOpacity = 0.6
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            withAnimation(.easeOut(duration: 0.2)) {
                flashOpacity = 0
            }
        }

        cameraManager.capturePhoto { image in
            guard let image else { return }
            Task {
                await viewModel.classify(image: image)
                await MainActor.run {
                    showResult = true
                }
            }
        }
    }
}
