import SwiftUI

@main
struct ApplianceInsightApp: App {
    @StateObject private var store = ApplianceStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}

