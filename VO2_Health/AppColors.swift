import SwiftUI

// MARK: - App Color Scheme - Sunset Coral Theme
struct AppColors {
    // Primary Color - Sunset Coral (#FF6F61)
    static let primary = Color(red: 1.0, green: 0.435, blue: 0.38) // #FF6F61 - Sunset Coral
    static let primaryLight = Color(red: 1.0, green: 0.55, blue: 0.5) // Lighter coral
    static let primaryDark = Color(red: 0.9, green: 0.35, blue: 0.3) // Darker coral
    
    // Complementary Color - Warm Peach
    static let accent = Color(red: 1.0, green: 0.7, blue: 0.5) // Warm peach
    static let accentLight = Color(red: 1.0, green: 0.8, blue: 0.65) // Lighter peach
    static let accentDark = Color(red: 0.9, green: 0.6, blue: 0.4) // Darker peach
    
    // Supporting Colors - Sunset Theme
    static let success = Color(red: 0.2, green: 0.8, blue: 0.4) // Fresh green
    static let warning = Color(red: 1.0, green: 0.7, blue: 0.2) // Golden yellow
    static let error = Color(red: 0.9, green: 0.3, blue: 0.3) // Coral red
    
    // Additional Colors - Sunset Palette
    static let blue = Color(red: 0.2, green: 0.6, blue: 0.9) // Sky blue
    static let green = Color(red: 0.3, green: 0.8, blue: 0.4) // Fresh green
    static let red = Color(red: 0.9, green: 0.3, blue: 0.3) // Coral red
    static let orange = Color(red: 1.0, green: 0.6, blue: 0.2) // Sunset orange
    static let purple = Color(red: 0.7, green: 0.4, blue: 0.9) // Lavender
    static let teal = Color(red: 0.2, green: 0.7, blue: 0.7) // Aqua teal
    
    // Sunset Gradient Colors
    static let sunsetOrange = Color(red: 1.0, green: 0.6, blue: 0.2) // Deep sunset orange
    static let sunsetPink = Color(red: 1.0, green: 0.5, blue: 0.6) // Soft sunset pink
    static let sunsetYellow = Color(red: 1.0, green: 0.8, blue: 0.3) // Golden yellow
    static let sunsetPurple = Color(red: 0.8, green: 0.4, blue: 0.8) // Sunset purple
    
    // Energy Colors - Coral Accents
    static let coralPink = Color(red: 1.0, green: 0.4, blue: 0.5) // Coral pink
    static let coralOrange = Color(red: 1.0, green: 0.5, blue: 0.3) // Warm coral
    static let energyPink = Color(red: 0.9, green: 0.3, blue: 0.5) // Energy pink
    static let pulseRed = Color(red: 0.9, green: 0.2, blue: 0.4) // Pulse red
    
    // Neutral Colors
    static let background = Color(.systemBackground)
    static let secondaryBackground = Color(.secondarySystemBackground)
    static let tertiaryBackground = Color(.tertiarySystemBackground)
    static let quaternaryBackground = Color(.quaternarySystemFill)
    
    // Text Colors
    static let primaryText = Color(.label)
    static let secondaryText = Color(.secondaryLabel)
    static let tertiaryText = Color(.tertiaryLabel)
}

// MARK: - Color Extensions for SwiftUI
extension Color {
    static let appPrimary = AppColors.primary
    static let appPrimaryLight = AppColors.primaryLight
    static let appPrimaryDark = AppColors.primaryDark
    static let appAccent = AppColors.accent
    static let appAccentLight = AppColors.accentLight
    static let appAccentDark = AppColors.accentDark
    static let appSuccess = AppColors.success
    static let appWarning = AppColors.warning
    static let appError = AppColors.error
    
    // Additional Colors
    static let blue = AppColors.blue
    static let green = AppColors.green
    static let red = AppColors.red
    static let orange = AppColors.orange
    static let purple = AppColors.purple
    static let teal = AppColors.teal
    
    // Sunset Gradient Colors
    static let sunsetOrange = AppColors.sunsetOrange
    static let sunsetPink = AppColors.sunsetPink
    static let sunsetYellow = AppColors.sunsetYellow
    static let sunsetPurple = AppColors.sunsetPurple
    
    // Energy Colors
    static let coralPink = AppColors.coralPink
    static let coralOrange = AppColors.coralOrange
    static let energyPink = AppColors.energyPink
    static let pulseRed = AppColors.pulseRed
}
