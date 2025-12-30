import SwiftUI

struct EnergyCalculatorView: View {
    @EnvironmentObject var store: ApplianceStore
    @State private var selectedAppliance: Appliance?
    @State private var hoursPerDay: Double = 1
    @State private var daysPerMonth: Double = 30
    @State private var customWattage: Double = 100
    @State private var useCustomWattage = false
    @State private var showingHistory = false
    
    var wattage: Double {
        if useCustomWattage {
            return customWattage
        }
        return selectedAppliance?.wattage ?? customWattage
    }
    
    var dailyKWh: Double {
        (wattage * hoursPerDay) / 1000
    }
    
    var monthlyKWh: Double {
        dailyKWh * daysPerMonth
    }
    
    var yearlyKWh: Double {
        dailyKWh * 365
    }
    
    var monthlyCost: Double {
        monthlyKWh * store.electricityRate
    }
    
    var yearlyCost: Double {
        yearlyKWh * store.electricityRate
    }
    
    var currencySymbol: String {
        switch store.currency {
        case "USD": return "$"
        case "EUR": return "€"
        case "GBP": return "£"
        case "RUB": return "₽"
        default: return "$"
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundDark
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Results Card
                        ResultsCard(
                            dailyKWh: dailyKWh,
                            monthlyKWh: monthlyKWh,
                            monthlyCost: monthlyCost,
                            yearlyCost: yearlyCost,
                            currencySymbol: currencySymbol
                        )
                        
                        // Appliance Selection
                        ApplianceSelectionSection(
                            appliances: store.appliances,
                            selectedAppliance: $selectedAppliance,
                            useCustomWattage: $useCustomWattage,
                            customWattage: $customWattage
                        )
                        
                        // Usage Settings
                        UsageSettingsSection(
                            hoursPerDay: $hoursPerDay,
                            daysPerMonth: $daysPerMonth
                        )
                        
                        // Quick Presets
                        QuickPresetsSection(
                            hoursPerDay: $hoursPerDay,
                            daysPerMonth: $daysPerMonth
                        )
                        
                        // Save Usage Button
                        if let appliance = selectedAppliance {
                            Button(action: { saveUsage(for: appliance) }) {
                                HStack {
                                    Image(systemName: "square.and.arrow.down")
                                    Text("Log This Usage")
                                }
                                .font(.headline)
                                .foregroundColor(.deepPurple)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color.accentYellow)
                                .cornerRadius(16)
                            }
                            .padding(.horizontal)
                        }
                        
                        // Energy Saving Tips
                        EnergySavingTipsSection()
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Energy Calculator")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.deepPurple, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
    
    private func saveUsage(for appliance: Appliance) {
        let usage = EnergyUsage(
            applianceId: appliance.id,
            hoursUsed: hoursPerDay,
            wattage: wattage
        )
        store.addEnergyUsage(usage)
    }
}

struct ResultsCard: View {
    let dailyKWh: Double
    let monthlyKWh: Double
    let monthlyCost: Double
    let yearlyCost: Double
    let currencySymbol: String
    
    var body: some View {
        VStack(spacing: 20) {
            // Main result
            VStack(spacing: 8) {
                Text("Monthly Consumption")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                
                HStack(alignment: .lastTextBaseline, spacing: 4) {
                    Text(String(format: "%.1f", monthlyKWh))
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(.accentYellow)
                    
                    Text("kWh")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            
            // Cost breakdown
            HStack(spacing: 0) {
                VStack(spacing: 4) {
                    Text("Monthly Cost")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                    
                    Text("\(currencySymbol)\(String(format: "%.2f", monthlyCost))")
                        .font(.title3.bold())
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                
                Rectangle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 1, height: 40)
                
                VStack(spacing: 4) {
                    Text("Yearly Cost")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                    
                    Text("\(currencySymbol)\(String(format: "%.2f", yearlyCost))")
                        .font(.title3.bold())
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                
                Rectangle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 1, height: 40)
                
                VStack(spacing: 4) {
                    Text("Daily kWh")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                    
                    Text(String(format: "%.2f", dailyKWh))
                        .font(.title3.bold())
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(24)
        .background(
            LinearGradient(
                colors: [Color.primaryPurple.opacity(0.8), Color.deepPurple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(24)
        .padding(.horizontal)
    }
}

struct ApplianceSelectionSection: View {
    let appliances: [Appliance]
    @Binding var selectedAppliance: Appliance?
    @Binding var useCustomWattage: Bool
    @Binding var customWattage: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Power Source", icon: "bolt.fill")
            
            VStack(spacing: 12) {
                // Toggle for custom wattage
                Toggle(isOn: $useCustomWattage) {
                    Text("Use Custom Wattage")
                        .font(.subheadline)
                        .foregroundColor(.white)
                }
                .tint(Color.accentYellow)
                
                if useCustomWattage {
                    // Custom wattage slider
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Wattage")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.7))
                            Spacer()
                            Text("\(Int(customWattage)) W")
                                .font(.subheadline.bold())
                                .foregroundColor(.accentYellow)
                        }
                        
                        Slider(value: $customWattage, in: 10...5000, step: 10)
                            .tint(Color.accentYellow)
                    }
                } else {
                    // Appliance picker
                    if appliances.isEmpty {
                        Text("Add appliances to select from your devices")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.5))
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(appliances) { appliance in
                                    ApplianceChip(
                                        appliance: appliance,
                                        isSelected: selectedAppliance?.id == appliance.id,
                                        action: { selectedAppliance = appliance }
                                    )
                                }
                            }
                        }
                        
                        if let appliance = selectedAppliance {
                            HStack {
                                Text("Power rating:")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.6))
                                Text("\(Int(appliance.wattage)) W")
                                    .font(.caption.bold())
                                    .foregroundColor(.accentYellow)
                            }
                        }
                    }
                }
            }
            .padding()
            .background(Color.cardBackground)
            .cornerRadius(16)
        }
        .padding(.horizontal)
    }
}

struct ApplianceChip: View {
    let appliance: Appliance
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: appliance.category.icon)
                    .font(.caption)
                Text(appliance.name)
                    .font(.caption.weight(.medium))
                    .lineLimit(1)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.accentYellow : Color.deepPurple)
            .foregroundColor(isSelected ? .deepPurple : .white)
            .cornerRadius(20)
        }
    }
}

struct UsageSettingsSection: View {
    @Binding var hoursPerDay: Double
    @Binding var daysPerMonth: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Usage Settings", icon: "clock")
            
            VStack(spacing: 20) {
                // Hours per day
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Hours per day")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                        Spacer()
                        Text(String(format: "%.1f h", hoursPerDay))
                            .font(.subheadline.bold())
                            .foregroundColor(.accentYellow)
                    }
                    
                    Slider(value: $hoursPerDay, in: 0.5...24, step: 0.5)
                        .tint(Color.accentYellow)
                }
                
                Divider()
                    .background(Color.white.opacity(0.2))
                
                // Days per month
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Days per month")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                        Spacer()
                        Text("\(Int(daysPerMonth)) days")
                            .font(.subheadline.bold())
                            .foregroundColor(.accentYellow)
                    }
                    
                    Slider(value: $daysPerMonth, in: 1...31, step: 1)
                        .tint(Color.accentYellow)
                }
            }
            .padding()
            .background(Color.cardBackground)
            .cornerRadius(16)
        }
        .padding(.horizontal)
    }
}

struct QuickPresetsSection: View {
    @Binding var hoursPerDay: Double
    @Binding var daysPerMonth: Double
    
    let presets: [(name: String, hours: Double, days: Double)] = [
        ("Always On", 24, 30),
        ("Daily Use", 2, 30),
        ("Weekly Use", 1, 4),
        ("Occasional", 0.5, 8)
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Quick Presets", icon: "speedometer")
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(presets, id: \.name) { preset in
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            hoursPerDay = preset.hours
                            daysPerMonth = preset.days
                        }
                    }) {
                        VStack(spacing: 4) {
                            Text(preset.name)
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.white)
                            
                            Text("\(String(format: "%.1f", preset.hours))h × \(Int(preset.days))d")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.cardBackground)
                        .cornerRadius(12)
                    }
                }
            }
        }
        .padding(.horizontal)
    }
}

struct EnergySavingTipsSection: View {
    let tips = [
        (icon: "lightbulb", tip: "Switch to LED bulbs to save up to 75% on lighting costs"),
        (icon: "thermometer.snowflake", tip: "Each degree lower on AC saves about 3% on cooling costs"),
        (icon: "power", tip: "Unplug devices when not in use to avoid standby power drain"),
        (icon: "washer", tip: "Wash clothes in cold water to save up to 90% of washing energy")
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Energy Saving Tips", icon: "leaf")
            
            VStack(spacing: 8) {
                ForEach(tips, id: \.tip) { item in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: item.icon)
                            .font(.body)
                            .foregroundColor(.accentYellow)
                            .frame(width: 24)
                        
                        Text(item.tip)
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                        
                        Spacer()
                    }
                    .padding()
                    .background(Color.cardBackground)
                    .cornerRadius(12)
                }
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 30)
    }
}

#Preview {
    EnergyCalculatorView()
        .environmentObject(ApplianceStore())
}

