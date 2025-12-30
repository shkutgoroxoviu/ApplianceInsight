import SwiftUI

extension Color {
    // Primary Purple Colors
    static let primaryPurple = Color(red: 0.541, green: 0.298, blue: 0.867)
    static let deepPurple = Color(red: 0.239, green: 0.094, blue: 0.388)
    static let lightPurple = Color(red: 0.729, green: 0.565, blue: 0.949)
    static let softPurple = Color(red: 0.867, green: 0.792, blue: 0.976)
    
    // Yellow Accent Colors
    static let accentYellow = Color(red: 1.0, green: 0.843, blue: 0.0)
    static let brightYellow = Color(red: 1.0, green: 0.918, blue: 0.424)
    static let softYellow = Color(red: 1.0, green: 0.961, blue: 0.698)
    
    // Background Colors
    static let backgroundDark = Color(red: 0.122, green: 0.067, blue: 0.196)
    static let backgroundLight = Color(red: 0.949, green: 0.937, blue: 0.969)
    static let cardBackground = Color(red: 0.180, green: 0.110, blue: 0.290)
    
    // Gradient
    static var purpleGradient: LinearGradient {
        LinearGradient(
            colors: [deepPurple, primaryPurple],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static var cardGradient: LinearGradient {
        LinearGradient(
            colors: [cardBackground, deepPurple.opacity(0.8)],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

