import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            PerchHomeView()
                .tabItem {
                    Label("Home", systemImage: "bird.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(PCTheme.clay)
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(PCTheme.surface)
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

#Preview {
    RootTabView()
        .environmentObject(PerchStore())
        .environmentObject(PurchaseManager())
}
