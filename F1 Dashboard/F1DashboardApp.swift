import SwiftUI

@main
struct F1DashboardApp: App {
    @StateObject private var apiService = F1APIService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(apiService)
                .preferredColorScheme(.dark)
        }
    }
}
