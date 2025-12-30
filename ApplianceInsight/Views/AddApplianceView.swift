import SwiftUI

struct AddApplianceView: View {
    @EnvironmentObject var store: ApplianceStore
    @Environment(\.dismiss) var dismiss
    
    @State private var name = ""
    @State private var selectedCategory: ApplianceCategory = .washingMachine
    @State private var brand = ""
    @State private var model = ""
    @State private var purchaseDate = Date()
    @State private var wattage: Double = 0
    @State private var notes = ""
    @State private var maintenanceInterval = 90
    
    let maintenanceIntervals = [30, 60, 90, 180, 365]
    
    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundDark
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Category Selection
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Category", icon: "square.grid.2x2")
                            
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 12) {
                                ForEach(ApplianceCategory.allCases) { category in
                                    CategorySelectionItem(
                                        category: category,
                                        isSelected: selectedCategory == category,
                                        action: {
                                            selectedCategory = category
                                            if wattage == 0 {
                                                wattage = category.defaultWattage
                                            }
                                        }
                                    )
                                }
                            }
                        }
                        .padding(.horizontal)
                        
                        // Basic Info
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Basic Information", icon: "info.circle")
                            
                            CustomTextField(
                                placeholder: "Appliance Name *",
                                text: $name,
                                icon: "tag"
                            )
                            
                            CustomTextField(
                                placeholder: "Brand",
                                text: $brand,
                                icon: "building.2"
                            )
                            
                            CustomTextField(
                                placeholder: "Model",
                                text: $model,
                                icon: "number"
                            )
                        }
                        .padding(.horizontal)
                        
                        // Purchase Date
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Purchase Date", icon: "calendar")
                            
                            DatePicker(
                                "Purchase Date",
                                selection: $purchaseDate,
                                displayedComponents: .date
                            )
                            .datePickerStyle(.graphical)
                            .tint(Color.accentYellow)
                            .padding()
                            .background(Color.cardBackground)
                            .cornerRadius(16)
                            .colorScheme(.dark)
                        }
                        .padding(.horizontal)
                        
                        // Power & Maintenance
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Power & Maintenance", icon: "bolt")
                            
                            VStack(spacing: 16) {
                                // Wattage
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text("Power Consumption")
                                            .font(.subheadline)
                                            .foregroundColor(.white.opacity(0.7))
                                        Spacer()
                                        Text("\(Int(wattage)) W")
                                            .font(.subheadline.bold())
                                            .foregroundColor(.accentYellow)
                                    }
                                    
                                    Slider(value: $wattage, in: 0...5000, step: 50)
                                        .tint(Color.accentYellow)
                                }
                                
                                Divider()
                                    .background(Color.white.opacity(0.2))
                                
                                // Maintenance Interval
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Maintenance Reminder")
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.7))
                                    
                                    Picker("Interval", selection: $maintenanceInterval) {
                                        Text("Monthly").tag(30)
                                        Text("Bi-Monthly").tag(60)
                                        Text("Quarterly").tag(90)
                                        Text("Semi-Annual").tag(180)
                                        Text("Annual").tag(365)
                                    }
                                    .pickerStyle(.segmented)
                                    .colorMultiply(Color.accentYellow)
                                }
                            }
                            .padding()
                            .background(Color.cardBackground)
                            .cornerRadius(16)
                        }
                        .padding(.horizontal)
                        
                        // Notes
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Notes", icon: "note.text")
                            
                            TextEditor(text: $notes)
                                .frame(minHeight: 100)
                                .padding()
                                .background(Color.cardBackground)
                                .cornerRadius(16)
                                .foregroundColor(.white)
                                .scrollContentBackground(.hidden)
                        }
                        .padding(.horizontal)
                        
                        // Save Button
                        Button(action: saveAppliance) {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Save Appliance")
                            }
                            .font(.headline)
                            .foregroundColor(.deepPurple)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(isValid ? Color.accentYellow : Color.gray.opacity(0.5))
                            .cornerRadius(16)
                        }
                        .disabled(!isValid)
                        .padding(.horizontal)
                        .padding(.bottom, 30)
                    }
                    .padding(.top)
                }
            }
            .navigationTitle("Add Appliance")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
            .toolbarBackground(Color.deepPurple, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
    
    private func saveAppliance() {
        let appliance = Appliance(
            name: name.trimmingCharacters(in: .whitespaces),
            category: selectedCategory,
            brand: brand.trimmingCharacters(in: .whitespaces),
            model: model.trimmingCharacters(in: .whitespaces),
            purchaseDate: purchaseDate,
            wattage: wattage,
            notes: notes.trimmingCharacters(in: .whitespaces),
            lastMaintenanceDate: Date(),
            maintenanceIntervalDays: maintenanceInterval
        )
        
        store.addAppliance(appliance)
        
        // Create initial maintenance task
        let task = MaintenanceTask(
            applianceId: appliance.id,
            title: "Regular maintenance for \(appliance.name)",
            dueDate: Calendar.current.date(byAdding: .day, value: maintenanceInterval, to: Date()) ?? Date()
        )
        store.addMaintenanceTask(task)
        
        dismiss()
    }
}

struct SectionHeader: View {
    let title: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.accentYellow)
            Text(title)
                .font(.headline)
                .foregroundColor(.white)
        }
    }
}

struct CustomTextField: View {
    let placeholder: String
    @Binding var text: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.accentYellow)
                .frame(width: 24)
            
            TextField(placeholder, text: $text)
                .foregroundColor(.white)
        }
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(12)
    }
}

struct CategorySelectionItem: View {
    let category: ApplianceCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: category.icon)
                    .font(.title2)
                    .foregroundColor(isSelected ? .deepPurple : .white.opacity(0.7))
                
                Text(category.rawValue)
                    .font(.caption)
                    .foregroundColor(isSelected ? .deepPurple : .white.opacity(0.7))
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(isSelected ? Color.accentYellow : Color.cardBackground)
            .cornerRadius(12)
        }
    }
}

#Preview {
    AddApplianceView()
        .environmentObject(ApplianceStore())
}

