import SwiftUI

struct MaintenanceView: View {
    @EnvironmentObject var store: ApplianceStore
    @State private var selectedFilter: MaintenanceFilter = .all
    
    enum MaintenanceFilter: String, CaseIterable {
        case all = "All"
        case pending = "Pending"
        case overdue = "Overdue"
        case completed = "Completed"
    }
    
    var filteredTasks: [MaintenanceTask] {
        switch selectedFilter {
        case .all:
            return store.maintenanceTasks.sorted { $0.dueDate < $1.dueDate }
        case .pending:
            return store.maintenanceTasks.filter { !$0.isCompleted && $0.dueDate >= Date() }
                .sorted { $0.dueDate < $1.dueDate }
        case .overdue:
            return store.maintenanceTasks.filter { !$0.isCompleted && $0.dueDate < Date() }
                .sorted { $0.dueDate < $1.dueDate }
        case .completed:
            return store.maintenanceTasks.filter { $0.isCompleted }
                .sorted { ($0.completedDate ?? Date()) > ($1.completedDate ?? Date()) }
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundDark
                    .ignoresSafeArea()
                
                if store.maintenanceTasks.isEmpty {
                    EmptyMaintenanceView()
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            // Summary Cards
                            MaintenanceSummaryCards()
                            
                            // Filter
                            MaintenanceFilterView(selectedFilter: $selectedFilter)
                            
                            // Tasks List
                            LazyVStack(spacing: 12) {
                                ForEach(filteredTasks) { task in
                                    MaintenanceTaskCard(task: task)
                                }
                            }
                            .padding(.horizontal)
                            
                            if filteredTasks.isEmpty {
                                Text("No tasks in this category")
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.5))
                                    .padding(.top, 40)
                            }
                        }
                        .padding(.vertical)
                    }
                }
            }
            .navigationTitle("Maintenance")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.deepPurple, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

struct EmptyMaintenanceView: View {
    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(Color.primaryPurple.opacity(0.2))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "wrench.and.screwdriver")
                    .font(.system(size: 50))
                    .foregroundColor(.primaryPurple)
            }
            
            Text("No Maintenance Tasks")
                .font(.title2.bold())
                .foregroundColor(.white)
            
            Text("Add appliances to start tracking\nmaintenance schedules")
                .font(.body)
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
        }
    }
}

struct MaintenanceSummaryCards: View {
    @EnvironmentObject var store: ApplianceStore
    
    var overdueCount: Int {
        store.maintenanceTasks.filter { !$0.isCompleted && $0.dueDate < Date() }.count
    }
    
    var upcomingCount: Int {
        let weekFromNow = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
        return store.maintenanceTasks.filter { !$0.isCompleted && $0.dueDate >= Date() && $0.dueDate <= weekFromNow }.count
    }
    
    var completedCount: Int {
        store.maintenanceTasks.filter { $0.isCompleted }.count
    }
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                SummaryCard(
                    title: "Overdue",
                    count: overdueCount,
                    icon: "exclamationmark.triangle.fill",
                    color: overdueCount > 0 ? .orange : .green,
                    bgColor: overdueCount > 0 ? .orange.opacity(0.15) : .green.opacity(0.15)
                )
                
                SummaryCard(
                    title: "This Week",
                    count: upcomingCount,
                    icon: "calendar.badge.clock",
                    color: .accentYellow,
                    bgColor: .accentYellow.opacity(0.15)
                )
                
                SummaryCard(
                    title: "Completed",
                    count: completedCount,
                    icon: "checkmark.circle.fill",
                    color: .green,
                    bgColor: .green.opacity(0.15)
                )
            }
            .padding(.horizontal)
        }
    }
}

struct SummaryCard: View {
    let title: String
    let count: Int
    let icon: String
    let color: Color
    let bgColor: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                Spacer()
                
                Text("\(count)")
                    .font(.title.bold())
                    .foregroundColor(.white)
            }
            
            Text(title)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.7))
        }
        .padding()
        .frame(width: 140)
        .background(bgColor)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
        .cornerRadius(16)
    }
}

struct MaintenanceFilterView: View {
    @Binding var selectedFilter: MaintenanceView.MaintenanceFilter
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(MaintenanceView.MaintenanceFilter.allCases, id: \.self) { filter in
                    Button(action: { selectedFilter = filter }) {
                        Text(filter.rawValue)
                            .font(.subheadline.weight(.medium))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(selectedFilter == filter ? Color.accentYellow : Color.cardBackground)
                            .foregroundColor(selectedFilter == filter ? .deepPurple : .white.opacity(0.8))
                            .cornerRadius(20)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

struct MaintenanceTaskCard: View {
    @EnvironmentObject var store: ApplianceStore
    let task: MaintenanceTask
    @State private var showDetail = false
    
    var appliance: Appliance? {
        store.getAppliance(by: task.applianceId)
    }
    
    var isOverdue: Bool {
        !task.isCompleted && task.dueDate < Date()
    }
    
    var daysText: String {
        if task.isCompleted {
            if let completedDate = task.completedDate {
                return "Completed \(completedDate.formatted(date: .abbreviated, time: .omitted))"
            }
            return "Completed"
        }
        
        let days = Calendar.current.dateComponents([.day], from: Date(), to: task.dueDate).day ?? 0
        
        if days < 0 {
            return "\(abs(days)) day\(abs(days) == 1 ? "" : "s") overdue"
        } else if days == 0 {
            return "Due today"
        } else if days == 1 {
            return "Due tomorrow"
        } else {
            return "Due in \(days) days"
        }
    }
    
    var body: some View {
        Button(action: { showDetail = true }) {
            HStack(spacing: 16) {
                // Checkbox
                Button(action: {
                    if !task.isCompleted {
                        withAnimation(.spring(response: 0.3)) {
                            store.completeMaintenanceTask(task)
                        }
                    }
                }) {
                    ZStack {
                        Circle()
                            .stroke(task.isCompleted ? Color.green : (isOverdue ? Color.orange : Color.white.opacity(0.3)), lineWidth: 2)
                            .frame(width: 28, height: 28)
                        
                        if task.isCompleted {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 28, height: 28)
                            
                            Image(systemName: "checkmark")
                                .font(.caption.bold())
                                .foregroundColor(.white)
                        }
                    }
                }
                
                // Task info
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.headline)
                        .foregroundColor(.white)
                        .strikethrough(task.isCompleted, color: .white.opacity(0.5))
                        .lineLimit(2)
                    
                    if let appliance = appliance {
                        HStack(spacing: 6) {
                            Image(systemName: appliance.category.icon)
                                .font(.caption)
                            Text(appliance.name)
                                .font(.caption)
                        }
                        .foregroundColor(.white.opacity(0.5))
                    }
                    
                    Text(daysText)
                        .font(.caption)
                        .foregroundColor(task.isCompleted ? .green : (isOverdue ? .orange : .accentYellow))
                }
                
                Spacer()
                
                // Priority indicator
                if !task.isCompleted {
                    Circle()
                        .fill(isOverdue ? Color.orange : Color.accentYellow)
                        .frame(width: 10, height: 10)
                }
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.3))
            }
            .padding(16)
            .background(Color.cardBackground)
            .cornerRadius(16)
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showDetail) {
            MaintenanceDetailView(task: task)
        }
    }
}

#Preview {
    MaintenanceView()
        .environmentObject(ApplianceStore())
}

