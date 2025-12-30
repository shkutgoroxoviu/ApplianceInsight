import SwiftUI

struct WelcomeView: View {
    @EnvironmentObject var store: ApplianceStore
    @State private var currentPage = 0
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color.deepPurple, Color.backgroundDark],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Decorative circles
            GeometryReader { geo in
                Circle()
                    .fill(Color.primaryPurple.opacity(0.2))
                    .frame(width: geo.size.width * 0.8)
                    .offset(x: -geo.size.width * 0.3, y: -geo.size.height * 0.1)
                
                Circle()
                    .fill(Color.accentYellow.opacity(0.1))
                    .frame(width: geo.size.width * 0.6)
                    .offset(x: geo.size.width * 0.5, y: geo.size.height * 0.6)
            }
            
            VStack(spacing: 0) {
                // Page content
                TabView(selection: $currentPage) {
                    ForEach(Array(welcomePages.enumerated()), id: \.element.id) { index, page in
                        WelcomePageView(page: page)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Custom page indicator
                HStack(spacing: 10) {
                    ForEach(0..<welcomePages.count, id: \.self) { index in
                        Circle()
                            .fill(index == currentPage ? Color.accentYellow : Color.white.opacity(0.3))
                            .frame(width: index == currentPage ? 12 : 8, height: index == currentPage ? 12 : 8)
                            .animation(.easeInOut(duration: 0.2), value: currentPage)
                    }
                }
                .padding(.bottom, 30)
                
                // Navigation buttons
                HStack(spacing: 20) {
                    if currentPage > 0 {
                        Button(action: {
                            withAnimation {
                                currentPage -= 1
                            }
                        }) {
                            HStack {
                                Image(systemName: "chevron.left")
                                Text("Back")
                            }
                            .font(.system(size: 17, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                            .padding(.horizontal, 24)
                            .padding(.vertical, 14)
                            .background(Color.white.opacity(0.15))
                            .cornerRadius(25)
                        }
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        withAnimation {
                            if currentPage < welcomePages.count - 1 {
                                currentPage += 1
                            } else {
                                store.completeOnboarding()
                            }
                        }
                    }) {
                        HStack {
                            Text(currentPage == welcomePages.count - 1 ? "Get Started" : "Next")
                            Image(systemName: currentPage == welcomePages.count - 1 ? "arrow.right.circle.fill" : "chevron.right")
                        }
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(Color.deepPurple)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 14)
                        .background(Color.accentYellow)
                        .cornerRadius(25)
                        .shadow(color: Color.accentYellow.opacity(0.4), radius: 10, x: 0, y: 5)
                    }
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 50)
            }
        }
    }
}

struct WelcomePageView: View {
    let page: WelcomePage
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Emoji placeholder (will be replaced with image)
            ZStack {
                Circle()
                    .fill(Color.primaryPurple.opacity(0.3))
                    .frame(width: 180, height: 180)
                
                Circle()
                    .fill(Color.cardBackground)
                    .frame(width: 150, height: 150)
                
                Text(page.emoji)
                    .font(.system(size: 70))
            }
            .padding(.bottom, 20)
            
            // Title
            Text(page.title)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            // Description
            Text(page.description)
                .font(.system(size: 17))
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .padding(.horizontal, 40)
            
            Spacer()
            Spacer()
        }
    }
}

#Preview {
    WelcomeView()
        .environmentObject(ApplianceStore())
}

