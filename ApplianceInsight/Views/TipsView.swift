import SwiftUI

struct TipsView: View {
    @State private var selectedCategory: ApplianceCategory?
    @State private var searchText = ""
    
    var filteredTips: [Tip] {
        var result = Tip.allTips
        
        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }
        
        if !searchText.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return result
    }
    
    var categoriesWithTips: [ApplianceCategory] {
        Array(Set(Tip.allTips.map { $0.category })).sorted { $0.rawValue < $1.rawValue }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundDark
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Featured Tip
                        FeaturedTipCard(tip: Tip.allTips.randomElement() ?? Tip.allTips[0])
                        
                        // Category Filter
                        TipsCategoryFilter(
                            categories: categoriesWithTips,
                            selectedCategory: $selectedCategory
                        )
                        
                        // Tips Grid
                        LazyVStack(spacing: 12) {
                            ForEach(filteredTips) { tip in
                                NavigationLink(destination: TipDetailView(tip: tip)) {
                                    TipCardView(tip: tip)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal)
                        
                        if filteredTips.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 40))
                                    .foregroundColor(.white.opacity(0.3))
                                
                                Text("No tips found")
                                    .font(.headline)
                                    .foregroundColor(.white.opacity(0.5))
                            }
                            .padding(.top, 40)
                        }
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Tips & Guides")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "Search tips")
            .toolbarBackground(Color.deepPurple, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

struct FeaturedTipCard: View {
    let tip: Tip
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "star.fill")
                    .foregroundColor(.accentYellow)
                Text("Tip of the Day")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.accentYellow)
            }
            
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.accentYellow.opacity(0.2))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: tip.icon)
                        .font(.title2)
                        .foregroundColor(.accentYellow)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(tip.title)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text(tip.category.rawValue)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
            }
            
            Text(tip.description)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.8))
                .lineSpacing(4)
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color.primaryPurple.opacity(0.6), Color.deepPurple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
        .padding(.horizontal)
    }
}

struct TipsCategoryFilter: View {
    let categories: [ApplianceCategory]
    @Binding var selectedCategory: ApplianceCategory?
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                Button(action: { selectedCategory = nil }) {
                    HStack(spacing: 6) {
                        Image(systemName: "square.grid.2x2")
                            .font(.caption)
                        Text("All Tips")
                            .font(.subheadline.weight(.medium))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(selectedCategory == nil ? Color.accentYellow : Color.cardBackground)
                    .foregroundColor(selectedCategory == nil ? .deepPurple : .white.opacity(0.8))
                    .cornerRadius(20)
                }
                
                ForEach(categories) { category in
                    Button(action: { selectedCategory = category }) {
                        HStack(spacing: 6) {
                            Image(systemName: category.icon)
                                .font(.caption)
                            Text(category.rawValue)
                                .font(.subheadline.weight(.medium))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(selectedCategory == category ? Color.accentYellow : Color.cardBackground)
                        .foregroundColor(selectedCategory == category ? .deepPurple : .white.opacity(0.8))
                        .cornerRadius(20)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

struct TipCardView: View {
    let tip: Tip
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.primaryPurple.opacity(0.3))
                    .frame(width: 50, height: 50)
                
                Image(systemName: tip.icon)
                    .font(.title3)
                    .foregroundColor(.accentYellow)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(tip.title)
                    .font(.headline)
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text(tip.category.rawValue)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.5))
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.white.opacity(0.3))
        }
        .padding(16)
        .background(Color.cardBackground)
        .cornerRadius(16)
    }
}

#Preview {
    TipsView()
}

