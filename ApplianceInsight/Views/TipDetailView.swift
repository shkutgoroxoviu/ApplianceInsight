import SwiftUI

struct TipDetailView: View {
    let tip: Tip
    
    var relatedTips: [Tip] {
        Tip.allTips.filter { $0.category == tip.category && $0.id != tip.id }
            .prefix(3)
            .map { $0 }
    }
    
    var body: some View {
        ZStack {
            Color.backgroundDark
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 20) {
                        ZStack {
                            Circle()
                                .fill(Color.primaryPurple.opacity(0.3))
                                .frame(width: 100, height: 100)
                            
                            Circle()
                                .fill(Color.cardBackground)
                                .frame(width: 80, height: 80)
                            
                            Image(systemName: tip.icon)
                                .font(.system(size: 36))
                                .foregroundColor(.accentYellow)
                        }
                        
                        VStack(spacing: 8) {
                            Text(tip.title)
                                .font(.title2.bold())
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                            
                            HStack(spacing: 6) {
                                Image(systemName: tip.category.icon)
                                    .font(.caption)
                                Text(tip.category.rawValue)
                                    .font(.subheadline)
                            }
                            .foregroundColor(.accentYellow)
                        }
                    }
                    .padding(.top, 20)
                    
                    // Main content
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Overview")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Text(tip.description)
                            .font(.body)
                            .foregroundColor(.white.opacity(0.85))
                            .lineSpacing(6)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                    .background(Color.cardBackground)
                    .cornerRadius(16)
                    .padding(.horizontal)
                    
                    // Additional tips for category
                    AdditionalTipsSection(category: tip.category)
                    
                    // Related tips
                    if !relatedTips.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Related Tips")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.horizontal)
                            
                            ForEach(relatedTips) { relatedTip in
                                NavigationLink(destination: TipDetailView(tip: relatedTip)) {
                                    RelatedTipCard(tip: relatedTip)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                }
                .padding(.bottom, 30)
            }
        }
        .navigationTitle("Tip Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.deepPurple, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

struct AdditionalTipsSection: View {
    let category: ApplianceCategory
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Best Practices for \(category.rawValue)")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal)
            
            VStack(spacing: 8) {
                ForEach(Array(category.maintenanceTips.enumerated()), id: \.offset) { index, tipText in
                    HStack(alignment: .top, spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color.accentYellow)
                                .frame(width: 24, height: 24)
                            
                            Text("\(index + 1)")
                                .font(.caption.bold())
                                .foregroundColor(.deepPurple)
                        }
                        
                        Text(tipText)
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.85))
                        
                        Spacer()
                    }
                    .padding(12)
                    .background(Color.cardBackground)
                    .cornerRadius(12)
                }
            }
            .padding(.horizontal)
        }
    }
}

struct RelatedTipCard: View {
    let tip: Tip
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: tip.icon)
                .font(.title3)
                .foregroundColor(.accentYellow)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(tip.title)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text(tip.description)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.5))
                    .lineLimit(2)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.white.opacity(0.3))
        }
        .padding(14)
        .background(Color.cardBackground)
        .cornerRadius(12)
        .padding(.horizontal)
    }
}

#Preview {
    NavigationStack {
        TipDetailView(tip: Tip.allTips[0])
    }
}

