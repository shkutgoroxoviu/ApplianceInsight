import SwiftUI

struct ApplianceDetailView: View {
    @EnvironmentObject var store: ApplianceStore
    @Environment(\.dismiss) var dismiss
    
    let appliance: Appliance
    @State private var showEditSheet = false
    @State private var showDeleteAlert = false
    @State private var showAddTaskSheet = false
    
    var applianceTasks: [MaintenanceTask] {
        store.maintenanceTasks.filter { $0.applianceId == appliance.id }
            .sorted { $0.dueDate < $1.dueDate }
    }
    
    var body: some View {
        ZStack {
            Color.backgroundDark
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    // Header Card
                    HeaderCard(appliance: appliance)
                    
                    // Info Cards
                    InfoCardsSection(appliance: appliance)
                    
                    // Maintenance Tasks
                    MaintenanceTasksSection(
                        tasks: applianceTasks,
                        onAddTask: { showAddTaskSheet = true }
                    )
                    
                    // Maintenance Tips
                    MaintenanceTipsSection(category: appliance.category)
                    
                    // Delete Button
                    Button(action: { showDeleteAlert = true }) {
                        HStack {
                            Image(systemName: "trash")
                            Text("Delete Appliance")
                        }
                        .font(.headline)
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.red.opacity(0.15))
                        .cornerRadius(16)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 30)
                }
                .padding(.top)
            }
        }
        .navigationTitle(appliance.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showEditSheet = true }) {
                    Text("Edit")
                        .foregroundColor(.accentYellow)
                }
            }
        }
        .toolbarBackground(Color.deepPurple, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .sheet(isPresented: $showEditSheet) {
            EditApplianceView(appliance: appliance)
        }
        .sheet(isPresented: $showAddTaskSheet) {
            AddMaintenanceTaskView(appliance: appliance)
        }
        .alert("Delete Appliance", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                store.deleteAppliance(appliance)
                dismiss()
            }
        } message: {
            Text("Are you sure you want to delete this appliance? This action cannot be undone.")
        }
    }
}

struct HeaderCard: View {
    let appliance: Appliance
    
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.primaryPurple.opacity(0.3))
                    .frame(width: 100, height: 100)
                
                Image(systemName: appliance.category.icon)
                    .font(.system(size: 40))
                    .foregroundColor(.accentYellow)
            }
            
            VStack(spacing: 4) {
                Text(appliance.category.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                
                if !appliance.brand.isEmpty || !appliance.model.isEmpty {
                    Text([appliance.brand, appliance.model].filter { !$0.isEmpty }.joined(separator: " "))
                        .font(.title3.bold())
                        .foregroundColor(.white)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(Color.cardBackground)
        .cornerRadius(20)
        .padding(.horizontal)
    }
}

struct InfoCardsSection: View {
    let appliance: Appliance
    
    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                InfoCard(
                    title: "Power",
                    value: "\(Int(appliance.wattage)) W",
                    icon: "bolt.fill",
                    color: .accentYellow
                )
                
                InfoCard(
                    title: "Purchased",
                    value: appliance.purchaseDate.formatted(date: .abbreviated, time: .omitted),
                    icon: "calendar",
                    color: .primaryPurple
                )
            }
            
            HStack(spacing: 12) {
                InfoCard(
                    title: "Maintenance",
                    value: "Every \(appliance.maintenanceIntervalDays) days",
                    icon: "wrench.fill",
                    color: .lightPurple
                )
                
                if let nextDate = appliance.nextMaintenanceDate {
                    let days = appliance.daysUntilMaintenance ?? 0
                    InfoCard(
                        title: "Next Service",
                        value: days > 0 ? "In \(days) days" : "Overdue",
                        icon: "clock.fill",
                        color: days > 0 ? .green : .orange
                    )
                } else {
                    InfoCard(
                        title: "Age",
                        value: calculateAge(from: appliance.purchaseDate),
                        icon: "hourglass",
                        color: .softPurple
                    )
                }
            }
        }
        .padding(.horizontal)
    }
    
    private func calculateAge(from date: Date) -> String {
        let components = Calendar.current.dateComponents([.year, .month], from: date, to: Date())
        if let years = components.year, years > 0 {
            return "\(years) year\(years > 1 ? "s" : "")"
        } else if let months = components.month, months > 0 {
            return "\(months) month\(months > 1 ? "s" : "")"
        }
        return "New"
    }
}

struct InfoCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Spacer()
            }
            
            Text(value)
                .font(.headline)
                .foregroundColor(.white)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cardBackground)
        .cornerRadius(16)
    }
}

struct MaintenanceTasksSection: View {
    @EnvironmentObject var store: ApplianceStore
    let tasks: [MaintenanceTask]
    let onAddTask: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                SectionHeader(title: "Maintenance Tasks", icon: "checklist")
                Spacer()
                Button(action: onAddTask) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.accentYellow)
                }
            }
            .padding(.horizontal)
            
            if tasks.isEmpty {
                Text("No maintenance tasks scheduled")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.5))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.cardBackground)
                    .cornerRadius(12)
                    .padding(.horizontal)
            } else {
                VStack(spacing: 8) {
                    ForEach(tasks.prefix(5)) { task in
                        TaskRowView(task: task)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

struct TaskRowView: View {
    @EnvironmentObject var store: ApplianceStore
    let task: MaintenanceTask
    
    var isOverdue: Bool {
        !task.isCompleted && task.dueDate < Date()
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Button(action: {
                if !task.isCompleted {
                    store.completeMaintenanceTask(task)
                }
            }) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(task.isCompleted ? .green : (isOverdue ? .orange : .white.opacity(0.5)))
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .strikethrough(task.isCompleted)
                
                Text(task.dueDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundColor(isOverdue ? .orange : .white.opacity(0.5))
            }
            
            Spacer()
        }
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(12)
    }
}

struct MaintenanceTipsSection: View {
    let category: ApplianceCategory
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Care Tips", icon: "lightbulb")
                .padding(.horizontal)
            
            VStack(spacing: 8) {
                ForEach(Array(category.maintenanceTips.enumerated()), id: \.offset) { index, tip in
                    HStack(alignment: .top, spacing: 12) {
                        Text("\(index + 1)")
                            .font(.caption.bold())
                            .foregroundColor(.deepPurple)
                            .frame(width: 24, height: 24)
                            .background(Color.accentYellow)
                            .clipShape(Circle())
                        
                        Text(tip)
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.9))
                        
                        Spacer()
                    }
                    .padding()
                    .background(Color.cardBackground)
                    .cornerRadius(12)
                }
            }
            .padding(.horizontal)
        }
    }
}

struct EditApplianceView: View {
    @EnvironmentObject var store: ApplianceStore
    @Environment(\.dismiss) var dismiss
    
    let appliance: Appliance
    
    @State private var name: String
    @State private var selectedCategory: ApplianceCategory
    @State private var brand: String
    @State private var model: String
    @State private var purchaseDate: Date
    @State private var wattage: Double
    @State private var notes: String
    @State private var maintenanceInterval: Int
    
    init(appliance: Appliance) {
        self.appliance = appliance
        _name = State(initialValue: appliance.name)
        _selectedCategory = State(initialValue: appliance.category)
        _brand = State(initialValue: appliance.brand)
        _model = State(initialValue: appliance.model)
        _purchaseDate = State(initialValue: appliance.purchaseDate)
        _wattage = State(initialValue: appliance.wattage)
        _notes = State(initialValue: appliance.notes)
        _maintenanceInterval = State(initialValue: appliance.maintenanceIntervalDays)
    }
    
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
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Basic Information", icon: "info.circle")
                            
                            CustomTextField(placeholder: "Name *", text: $name, icon: "tag")
                            CustomTextField(placeholder: "Brand", text: $brand, icon: "building.2")
                            CustomTextField(placeholder: "Model", text: $model, icon: "number")
                        }
                        .padding(.horizontal)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Power", icon: "bolt")
                            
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
                            .padding()
                            .background(Color.cardBackground)
                            .cornerRadius(16)
                        }
                        .padding(.horizontal)
                        
                        Button(action: saveChanges) {
                            Text("Save Changes")
                                .font(.headline)
                                .foregroundColor(.deepPurple)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(isValid ? Color.accentYellow : Color.gray.opacity(0.5))
                                .cornerRadius(16)
                        }
                        .disabled(!isValid)
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Edit Appliance")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.white)
                }
            }
            .toolbarBackground(Color.deepPurple, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
    
    private func saveChanges() {
        var updated = appliance
        updated.name = name.trimmingCharacters(in: .whitespaces)
        updated.category = selectedCategory
        updated.brand = brand.trimmingCharacters(in: .whitespaces)
        updated.model = model.trimmingCharacters(in: .whitespaces)
        updated.purchaseDate = purchaseDate
        updated.wattage = wattage
        updated.notes = notes.trimmingCharacters(in: .whitespaces)
        updated.maintenanceIntervalDays = maintenanceInterval
        
        store.updateAppliance(updated)
        dismiss()
    }
}

struct AddMaintenanceTaskView: View {
    @EnvironmentObject var store: ApplianceStore
    @Environment(\.dismiss) var dismiss
    
    let appliance: Appliance
    
    @State private var title = ""
    @State private var dueDate = Date()
    @State private var notes = ""
    
    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundDark
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Task Details", icon: "checklist")
                            
                            CustomTextField(placeholder: "Task Title *", text: $title, icon: "checkmark.circle")
                        }
                        .padding(.horizontal)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Due Date", icon: "calendar")
                            
                            DatePicker("Due Date", selection: $dueDate, displayedComponents: .date)
                                .datePickerStyle(.graphical)
                                .tint(Color.accentYellow)
                                .padding()
                                .background(Color.cardBackground)
                                .cornerRadius(16)
                                .colorScheme(.dark)
                        }
                        .padding(.horizontal)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Notes", icon: "note.text")
                            
                            TextEditor(text: $notes)
                                .frame(minHeight: 80)
                                .padding()
                                .background(Color.cardBackground)
                                .cornerRadius(16)
                                .foregroundColor(.white)
                                .scrollContentBackground(.hidden)
                        }
                        .padding(.horizontal)
                        
                        Button(action: saveTask) {
                            Text("Add Task")
                                .font(.headline)
                                .foregroundColor(.deepPurple)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(isValid ? Color.accentYellow : Color.gray.opacity(0.5))
                                .cornerRadius(16)
                        }
                        .disabled(!isValid)
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Add Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.white)
                }
            }
            .toolbarBackground(Color.deepPurple, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
    
    private func saveTask() {
        let task = MaintenanceTask(
            applianceId: appliance.id,
            title: title.trimmingCharacters(in: .whitespaces),
            dueDate: dueDate,
            notes: notes.trimmingCharacters(in: .whitespaces)
        )
        store.addMaintenanceTask(task)
        dismiss()
    }
}

#Preview {
    NavigationStack {
        ApplianceDetailView(appliance: Appliance(
            name: "Samsung Washer",
            category: .washingMachine,
            brand: "Samsung",
            model: "WF45R6100AW",
            wattage: 500,
            lastMaintenanceDate: Date()
        ))
    }
    .environmentObject(ApplianceStore())
}

