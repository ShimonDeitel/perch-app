import SwiftUI

@main
struct PerchApp: App {
    @StateObject private var store = PerchStore()
    @StateObject private var purchases = PurchaseManager()
    @AppStorage("perch_haptics_enabled") private var hapticsEnabled: Bool = true

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(store)
                .environmentObject(purchases)
                .preferredColorScheme(.light)
                .onAppear {
                    Haptics.enabled = hapticsEnabled
                }
        }
    }
}
