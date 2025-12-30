import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: ApplianceStore
    @State private var selectedTab = 0
    
    var body: some View {
        Group {
            if !store.hasCompletedOnboarding {
                WelcomeView()
            } else {
                MainTabView(selectedTab: $selectedTab)
            }
        }
    }
}

struct MainTabView: View {
    @Binding var selectedTab: Int
    
    var body: some View {
        TabView(selection: $selectedTab) {
            MyAppliancesView()
                .tabItem {
                    Label("Appliances", systemImage: "house.fill")
                }
                .tag(0)
            
            MaintenanceView()
                .tabItem {
                    Label("Maintenance", systemImage: "wrench.and.screwdriver.fill")
                }
                .tag(1)
            
            EnergyCalculatorView()
                .tabItem {
                    Label("Energy", systemImage: "bolt.fill")
                }
                .tag(2)
            
            TipsView()
                .tabItem {
                    Label("Tips", systemImage: "lightbulb.fill")
                }
                .tag(3)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(4)
        }
        .tint(Color.accentYellow)
    }
}

#Preview {
    ContentView()
        .environmentObject(ApplianceStore())
}

