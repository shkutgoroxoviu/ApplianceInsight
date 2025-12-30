import SwiftUI

struct MaintenanceDetailView: View {
    @EnvironmentObject var store: ApplianceStore
    @Environment(\.dismiss) var dismiss
    
    let task: MaintenanceTask
    @State private var showDeleteAlert = false
    
    var appliance: Appliance? {
        store.getAppliance(by: task.applianceId)
    }
    
    var isOverdue: Bool {
        !task.isCompleted && task.dueDate < Date()
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundDark
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Status Badge
                        StatusBadge(isCompleted: task.isCompleted, isOverdue: isOverdue)
                        
                        // Task Title
                        Text(task.title)
                            .font(.title2.bold())
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        // Appliance Info
                        if let appliance = appliance {
                            ApplianceInfoCard(appliance: appliance)
                        }
                        
                        // Date Info
                        DateInfoSection(task: task, isOverdue: isOverdue)
                        
                        // Notes
                        if !task.notes.isEmpty {
                            NotesSection(notes: task.notes)
                        }
                        
                        // Action Buttons
                        ActionButtonsSection(
                            task: task,
                            onComplete: {
                                store.completeMaintenanceTask(task)
                                dismiss()
                            },
                            onDelete: { showDeleteAlert = true }
                        )
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Task Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
            }
            .toolbarBackground(Color.deepPurple, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .alert("Delete Task", isPresented: $showDeleteAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    store.deleteMaintenanceTask(task)
                    dismiss()
                }
            } message: {
                Text("Are you sure you want to delete this maintenance task?")
            }
        }
    }
}

struct StatusBadge: View {
    let isCompleted: Bool
    let isOverdue: Bool
    
    var statusText: String {
        if isCompleted { return "Completed" }
        if isOverdue { return "Overdue" }
        return "Pending"
    }
    
    var statusColor: Color {
        if isCompleted { return .green }
        if isOverdue { return .orange }
        return .accentYellow
    }
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: isCompleted ? "checkmark.circle.fill" : (isOverdue ? "exclamationmark.triangle.fill" : "clock.fill"))
            Text(statusText)
                .font(.subheadline.weight(.semibold))
        }
        .foregroundColor(statusColor)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(statusColor.opacity(0.15))
        .cornerRadius(20)
    }
}

struct ApplianceInfoCard: View {
    let appliance: Appliance
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.primaryPurple.opacity(0.3))
                    .frame(width: 56, height: 56)
                
                Image(systemName: appliance.category.icon)
                    .font(.title2)
                    .foregroundColor(.accentYellow)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(appliance.name)
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text(appliance.category.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
        }
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

struct DateInfoSection: View {
    let task: MaintenanceTask
    let isOverdue: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.accentYellow)
                Text("Due Date")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                Spacer()
                Text(task.dueDate.formatted(date: .long, time: .omitted))
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(isOverdue && !task.isCompleted ? .orange : .white)
            }
            
            if let completedDate = task.completedDate {
                Divider()
                    .background(Color.white.opacity(0.2))
                
                HStack {
                    Image(systemName: "checkmark.circle")
                        .foregroundColor(.green)
                    Text("Completed")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                    Spacer()
                    Text(completedDate.formatted(date: .long, time: .omitted))
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.green)
                }
            }
        }
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

struct NotesSection: View {
    let notes: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "note.text")
                    .foregroundColor(.accentYellow)
                Text("Notes")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Text(notes)
                .font(.body)
                .foregroundColor(.white.opacity(0.9))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

struct ActionButtonsSection: View {
    let task: MaintenanceTask
    let onComplete: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            if !task.isCompleted {
                Button(action: onComplete) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Mark as Completed")
                    }
                    .font(.headline)
                    .foregroundColor(.deepPurple)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.accentYellow)
                    .cornerRadius(16)
                }
            }
            
            Button(action: onDelete) {
                HStack {
                    Image(systemName: "trash")
                    Text("Delete Task")
                }
                .font(.headline)
                .foregroundColor(.red)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.red.opacity(0.15))
                .cornerRadius(16)
            }
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }
}

#Preview {
    MaintenanceDetailView(task: MaintenanceTask(
        applianceId: UUID(),
        title: "Clean washing machine filter",
        dueDate: Date(),
        notes: "Remember to check the rubber seal as well"
    ))
    .environmentObject(ApplianceStore())
}

