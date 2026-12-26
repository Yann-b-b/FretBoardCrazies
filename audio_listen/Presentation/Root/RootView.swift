import SwiftUI

struct RootView: View {
    @StateObject private var viewModel = AppDependencyContainer.shared.makeRootViewModel()

    var body: some View {
        switch viewModel.route {
        case .welcome:
            WelcomeView(onStart: { mode in
                withAnimation(Motion.settle) { viewModel.enterApp(using: mode) }
            })
            .environment(\.activeStyle, AppDependencyContainer.shared.activeStyle)
            .transition(.opacity)
        case .main:
            ContentView()
                .transition(.opacity)
        }
    }
}

#Preview {
    RootView()
}
