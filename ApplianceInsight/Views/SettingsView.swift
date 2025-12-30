import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: ApplianceStore
    @State private var electricityRate: Double = 0.12
    @State private var selectedCurrency = "USD"
    @State private var showResetAlert = false
    @State private var showAbout = false
    
    let currencies = ["USD", "EUR", "GBP", "RUB", "CAD", "AUD"]
    
    var currencySymbols: [String: String] = [
        "USD": "$",
        "EUR": "€",
        "GBP": "£",
        "RUB": "₽",
        "CAD": "C$",
        "AUD": "A$"
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundDark
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Statistics Card
                        StatisticsCard()
                        
                        // Energy Settings
                        EnergySettingsSection(
                            electricityRate: $electricityRate,
                            selectedCurrency: $selectedCurrency,
                            currencies: currencies,
                            currencySymbols: currencySymbols
                        )
                        
                        // App Info
                        AppInfoSection(showAbout: $showAbout)
                        
                        // Data Management
                        DataManagementSection(showResetAlert: $showResetAlert)
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.deepPurple, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .onAppear {
                electricityRate = store.electricityRate
                selectedCurrency = store.currency
            }
            .onChange(of: electricityRate) { _, newValue in
                store.electricityRate = newValue
                store.saveSettings()
            }
            .onChange(of: selectedCurrency) { _, newValue in
                store.currency = newValue
                store.saveSettings()
            }
            .alert("Reset All Data", isPresented: $showResetAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Reset", role: .destructive) {
                    resetAllData()
                }
            } message: {
                Text("This will delete all your appliances, maintenance tasks, and usage history. This action cannot be undone.")
            }
            .sheet(isPresented: $showAbout) {
                AboutView()
            }
        }
    }
    
    private func resetAllData() {
        store.appliances.removeAll()
        store.maintenanceTasks.removeAll()
        store.energyUsages.removeAll()
        store.saveData()
    }
}

struct StatisticsCard: View {
    @EnvironmentObject var store: ApplianceStore
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(.accentYellow)
                Text("Your Statistics")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
            }
            
            HStack(spacing: 0) {
                StatItem(value: "\(store.appliances.count)", label: "Appliances")
                
                Rectangle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 1, height: 40)
                
                StatItem(value: "\(store.maintenanceTasks.filter { $0.isCompleted }.count)", label: "Tasks Done")
                
                Rectangle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 1, height: 40)
                
                StatItem(value: "\(store.energyUsages.count)", label: "Usage Logs")
            }
        }
        .padding(20)
        .background(Color.cardBackground)
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

struct StatItem: View {
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2.bold())
                .foregroundColor(.accentYellow)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
    }
}

struct EnergySettingsSection: View {
    @Binding var electricityRate: Double
    @Binding var selectedCurrency: String
    let currencies: [String]
    let currencySymbols: [String: String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Energy Settings", icon: "bolt.fill")
            
            VStack(spacing: 16) {
                // Currency
                HStack {
                    Text("Currency")
                        .font(.subheadline)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Picker("Currency", selection: $selectedCurrency) {
                        ForEach(currencies, id: \.self) { currency in
                            Text("\(currencySymbols[currency] ?? "") \(currency)")
                                .tag(currency)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(Color.accentYellow)
                }
                
                Divider()
                    .background(Color.white.opacity(0.2))
                
                // Electricity Rate
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Electricity Rate")
                            .font(.subheadline)
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Text("\(currencySymbols[selectedCurrency] ?? "$")\(String(format: "%.3f", electricityRate))/kWh")
                            .font(.subheadline.bold())
                            .foregroundColor(.accentYellow)
                    }
                    
                    Slider(value: $electricityRate, in: 0.01...1.0, step: 0.005)
                        .tint(Color.accentYellow)
                    
                    Text("Set your local electricity rate for accurate cost calculations")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                }
            }
            .padding()
            .background(Color.cardBackground)
            .cornerRadius(16)
        }
        .padding(.horizontal)
    }
}

struct AppInfoSection: View {
    @Binding var showAbout: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Information", icon: "info.circle")
            
            VStack(spacing: 0) {
                Button(action: { showAbout = true }) {
                    SettingsRow(
                        icon: "questionmark.circle",
                        title: "About",
                        showChevron: true
                    )
                }
                
                Divider()
                    .background(Color.white.opacity(0.2))
                    .padding(.leading, 52)
                
                SettingsRow(
                    icon: "star.fill",
                    title: "Version",
                    value: "1.0.0"
                )
            }
            .background(Color.cardBackground)
            .cornerRadius(16)
        }
        .padding(.horizontal)
    }
}

struct DataManagementSection: View {
    @Binding var showResetAlert: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Data Management", icon: "externaldrive")
            
            Button(action: { showResetAlert = true }) {
                HStack {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                        .frame(width: 24)
                    
                    Text("Reset All Data")
                        .font(.subheadline)
                        .foregroundColor(.red)
                    
                    Spacer()
                }
                .padding()
                .background(Color.red.opacity(0.1))
                .cornerRadius(16)
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 30)
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    var value: String? = nil
    var showChevron: Bool = false
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .foregroundColor(.accentYellow)
                .frame(width: 24)
            
            Text(title)
                .font(.subheadline)
                .foregroundColor(.white)
            
            Spacer()
            
            if let value = value {
                Text(value)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.5))
            }
            
            if showChevron {
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.3))
            }
        }
        .padding()
    }
}

struct AboutView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundDark
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 30) {
                        // Logo
                        ZStack {
                            Circle()
                                .fill(Color.primaryPurple.opacity(0.3))
                                .frame(width: 120, height: 120)
                            
                            Circle()
                                .fill(Color.cardBackground)
                                .frame(width: 100, height: 100)
                            
                            Image(systemName: "house.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.accentYellow)
                        }
                        .padding(.top, 40)
                        
                        // Description
                        VStack(spacing: 16) {
                            Text("Your Home Appliance Assistant")
                                .font(.title3.bold())
                                .foregroundColor(.white)
                            
                            Text("Keep track of all your household appliances, schedule maintenance, calculate energy consumption, and get expert tips to keep your devices running efficiently.")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.7))
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)
                        }
                        .padding(.horizontal, 30)
                        
                        // Features
                        VStack(alignment: .leading, spacing: 16) {
                            FeatureRow(icon: "house.fill", title: "Appliance Tracking", description: "Organize and manage all your devices")
                            FeatureRow(icon: "wrench.fill", title: "Maintenance Scheduler", description: "Never miss a maintenance date")
                            FeatureRow(icon: "bolt.fill", title: "Energy Calculator", description: "Monitor power consumption and costs")
                            FeatureRow(icon: "lightbulb.fill", title: "Expert Tips", description: "Professional care guides for every appliance")
                        }
                        .padding(20)
                        .background(Color.cardBackground)
                        .cornerRadius(16)
                        .padding(.horizontal)
                    }
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.accentYellow)
                }
            }
            .toolbarBackground(Color.deepPurple, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.primaryPurple.opacity(0.3))
                    .frame(width: 44, height: 44)
                
                Image(systemName: icon)
                    .font(.body)
                    .foregroundColor(.accentYellow)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(ApplianceStore())
}

