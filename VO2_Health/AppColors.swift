import SwiftUI

// MARK: - App Color Scheme
struct AppColors {
    // Primary Color - Transformative Teal
    static let primary = Color(red: 0.2, green: 0.6, blue: 0.6) // Deep teal
    static let primaryLight = Color(red: 0.3, green: 0.7, blue: 0.7) // Lighter teal
    static let primaryDark = Color(red: 0.1, green: 0.5, blue: 0.5) // Darker teal
    
    // Complementary Color - Burnt Orange
    static let accent = Color(red: 0.8, green: 0.4, blue: 0.2) // Burnt orange
    static let accentLight = Color(red: 0.9, green: 0.5, blue: 0.3) // Lighter orange
    static let accentDark = Color(red: 0.7, green: 0.3, blue: 0.1) // Darker orange
    
    // Supporting Colors
    static let success = Color(red: 0.2, green: 0.7, blue: 0.4) // Teal-green
    static let warning = Color(red: 0.9, green: 0.6, blue: 0.2) // Orange-yellow
    static let error = Color(red: 0.8, green: 0.3, blue: 0.3) // Red-orange
    
    // Additional Colors
    static let blue = Color(red: 0.0, green: 0.5, blue: 1.0) // System blue
    static let green = Color(red: 0.2, green: 0.8, blue: 0.2) // System green
    static let red = Color(red: 1.0, green: 0.2, blue: 0.2) // System red
    static let orange = Color(red: 1.0, green: 0.6, blue: 0.0) // System orange
    static let purple = Color(red: 0.6, green: 0.2, blue: 1.0) // System purple
    static let teal = Color(red: 0.0, green: 0.5, blue: 0.5) // System teal
    
    // Ocean Wave Colors - Transformative Teal Base
    static let oceanTeal = Color(red: 0.2, green: 0.6, blue: 0.6) // Deep ocean teal
    static let aquaBlue = Color(red: 0.4, green: 0.8, blue: 0.9) // Bright aqua
    static let mintGreen = Color(red: 0.6, green: 0.9, blue: 0.8) // Soft mint
    static let seafoamGreen = Color(red: 0.5, green: 0.9, blue: 0.7) // Seafoam
    
    // Energy Colors - Fuchsia/Coral Accents
    static let fuchsiaPink = Color(red: 1.0, green: 0.2, blue: 0.6) // Vibrant fuchsia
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
    
    // Ocean Wave Colors
    static let oceanTeal = AppColors.oceanTeal
    static let aquaBlue = AppColors.aquaBlue
    static let mintGreen = AppColors.mintGreen
    static let seafoamGreen = AppColors.seafoamGreen
    
    // Energy Colors
    static let fuchsiaPink = AppColors.fuchsiaPink
    static let coralOrange = AppColors.coralOrange
    static let energyPink = AppColors.energyPink
    static let pulseRed = AppColors.pulseRed
}
