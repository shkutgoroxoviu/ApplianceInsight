import SwiftUI

struct MyAppliancesView: View {
    @EnvironmentObject var store: ApplianceStore
    @State private var showAddAppliance = false
    @State private var searchText = ""
    @State private var selectedCategory: ApplianceCategory?
    
    var filteredAppliances: [Appliance] {
        var result = store.appliances
        
        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }
        
        if !searchText.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.brand.localizedCaseInsensitiveContains(searchText) ||
                $0.model.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return result.sorted { $0.name < $1.name }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundDark
                    .ignoresSafeArea()
                
                if store.appliances.isEmpty {
                    EmptyAppliancesView(showAddAppliance: $showAddAppliance)
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            // Stats cards
                            StatsCardsView()
                                .padding(.horizontal)
                            
                            // Category filter
                            CategoryFilterView(selectedCategory: $selectedCategory)
                            
                            // Appliances list
                            LazyVStack(spacing: 12) {
                                ForEach(filteredAppliances) { appliance in
                                    NavigationLink(destination: ApplianceDetailView(appliance: appliance)) {
                                        ApplianceCardView(appliance: appliance)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding(.horizontal)
                        }
                        .padding(.vertical)
                    }
                }
            }
            .navigationTitle("My Appliances")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "Search appliances")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showAddAppliance = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.accentYellow)
                    }
                }
            }
            .sheet(isPresented: $showAddAppliance) {
                AddApplianceView()
            }
            .toolbarBackground(Color.deepPurple, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

struct EmptyAppliancesView: View {
    @Binding var showAddAppliance: Bool
    
    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(Color.primaryPurple.opacity(0.2))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "house")
                    .font(.system(size: 50))
                    .foregroundColor(.primaryPurple)
            }
            
            Text("No Appliances Yet")
                .font(.title2.bold())
                .foregroundColor(.white)
            
            Text("Start by adding your first\nhousehold appliance")
                .font(.body)
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
            
            Button(action: { showAddAppliance = true }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Add Appliance")
                }
                .font(.headline)
                .foregroundColor(.deepPurple)
                .padding(.horizontal, 32)
                .padding(.vertical, 16)
                .background(Color.accentYellow)
                .cornerRadius(25)
            }
            .padding(.top, 8)
        }
    }
}

struct StatsCardsView: View {
    @EnvironmentObject var store: ApplianceStore
    
    var body: some View {
        HStack(spacing: 12) {
            StatCardView(
                title: "Total",
                value: "\(store.appliances.count)",
                icon: "house.fill",
                color: .primaryPurple
            )
            
            StatCardView(
                title: "Need Care",
                value: "\(store.overdueTasks().count)",
                icon: "exclamationmark.triangle.fill",
                color: store.overdueTasks().isEmpty ? .green : .orange
            )
            
            StatCardView(
                title: "Categories",
                value: "\(store.appliancesByCategory().count)",
                icon: "square.grid.2x2.fill",
                color: .accentYellow
            )
        }
    }
}

struct StatCardView: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title.bold())
                .foregroundColor(.white)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.cardBackground)
        .cornerRadius(16)
    }
}

struct CategoryFilterView: View {
    @Binding var selectedCategory: ApplianceCategory?
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                FilterChip(
                    title: "All",
                    isSelected: selectedCategory == nil,
                    action: { selectedCategory = nil }
                )
                
                ForEach(ApplianceCategory.allCases) { category in
                    FilterChip(
                        title: category.rawValue,
                        icon: category.icon,
                        isSelected: selectedCategory == category,
                        action: { selectedCategory = category }
                    )
                }
            }
            .padding(.horizontal)
        }
    }
}

struct FilterChip: View {
    let title: String
    var icon: String? = nil
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.caption)
                }
                Text(title)
                    .font(.subheadline.weight(.medium))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isSelected ? Color.accentYellow : Color.cardBackground)
            .foregroundColor(isSelected ? Color.deepPurple : .white.opacity(0.8))
            .cornerRadius(20)
        }
    }
}

struct ApplianceCardView: View {
    let appliance: Appliance
    @EnvironmentObject var store: ApplianceStore
    
    var hasPendingTasks: Bool {
        store.maintenanceTasks.contains { $0.applianceId == appliance.id && !$0.isCompleted }
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color.primaryPurple.opacity(0.3))
                    .frame(width: 56, height: 56)
                
                Image(systemName: appliance.category.icon)
                    .font(.title2)
                    .foregroundColor(.accentYellow)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(appliance.name)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    if hasPendingTasks {
                        Circle()
                            .fill(Color.orange)
                            .frame(width: 8, height: 8)
                    }
                }
                
                Text(appliance.category.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.6))
                
                if !appliance.brand.isEmpty {
                    Text(appliance.brand + (appliance.model.isEmpty ? "" : " • \(appliance.model)"))
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                }
            }
            
            Spacer()
            
            // Arrow
            Image(systemName: "chevron.right")
                .font(.body)
                .foregroundColor(.white.opacity(0.4))
        }
        .padding(16)
        .background(Color.cardBackground)
        .cornerRadius(16)
    }
}

#Preview {
    MyAppliancesView()
        .environmentObject(ApplianceStore())
}

