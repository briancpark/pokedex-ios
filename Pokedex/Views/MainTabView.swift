import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 1 // Start on camera (center)
    @StateObject private var viewModel = PokedexViewModel()

    var body: some View {
        TabView(selection: $selectedTab) {
            PokedexListView(viewModel: viewModel)
                .tag(0)

            CameraContainerView(viewModel: viewModel)
                .tag(1)

            SettingsView(viewModel: viewModel)
                .tag(2)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .ignoresSafeArea()
    }
}
