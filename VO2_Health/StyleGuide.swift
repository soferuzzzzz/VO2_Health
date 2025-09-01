import SwiftUI

// MARK: - VO2 Health Style Guide - Sunset Coral Theme
struct StyleGuide {
    
    // MARK: - Typography
    struct Typography {
        // Headers
        static let largeTitle = Font.system(size: 34, weight: .bold, design: .rounded)
        static let title = Font.system(size: 28, weight: .bold, design: .rounded)
        static let title2 = Font.system(size: 22, weight: .semibold, design: .rounded)
        static let title3 = Font.system(size: 20, weight: .semibold, design: .rounded)
        
        // Body Text
        static let body = Font.system(size: 17, weight: .regular, design: .default)
        static let bodyBold = Font.system(size: 17, weight: .semibold, design: .default)
        static let callout = Font.system(size: 16, weight: .regular, design: .default)
        static let subheadline = Font.system(size: 15, weight: .regular, design: .default)
        static let footnote = Font.system(size: 13, weight: .regular, design: .default)
        static let caption = Font.system(size: 12, weight: .regular, design: .default)
        
        // Special
        static let vo2Display = Font.system(size: 48, weight: .bold, design: .rounded)
        static let metricValue = Font.system(size: 24, weight: .semibold, design: .rounded)
        static let metricLabel = Font.system(size: 14, weight: .medium, design: .default)
    }
    
    // MARK: - Spacing
    struct Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
        static let xxxl: CGFloat = 64
    }
    
    // MARK: - Corner Radius
    struct CornerRadius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let xlarge: CGFloat = 24
        static let round: CGFloat = 50
    }
    
    // MARK: - Shadow Styles
    struct ShadowStyle {
        let color: Color
        let radius: CGFloat
        let x: CGFloat
        let y: CGFloat
        
        static let light = ShadowStyle(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        static let medium = ShadowStyle(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
        static let heavy = ShadowStyle(color: Color.black.opacity(0.2), radius: 12, x: 0, y: 6)
    }
}

// MARK: - Reusable UI Components
extension StyleGuide {
    
    // MARK: - Primary Button
    struct PrimaryButton: View {
        let title: String
        let action: () -> Void
        var isEnabled: Bool = true
        var isLoading: Bool = false
        
        var body: some View {
            Button(action: {
                StyleGuide.Haptics.medium()
                action()
            }) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    }
                    Text(title)
                        .font(StyleGuide.Typography.bodyBold)
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    RoundedRectangle(cornerRadius: StyleGuide.CornerRadius.medium)
                        .fill(isEnabled ? AppColors.primary : AppColors.primary.opacity(0.5))
                )
                .shadow(color: AppColors.primary.opacity(0.3), radius: 8, x: 0, y: 4)
            }
            .disabled(!isEnabled || isLoading)
            .animation(.easeInOut(duration: 0.2), value: isEnabled)
        }
    }
    
    // MARK: - Secondary Button
    struct SecondaryButton: View {
        let title: String
        let action: () -> Void
        var isEnabled: Bool = true
        
        var body: some View {
            Button(action: {
                StyleGuide.Haptics.light()
                action()
            }) {
                Text(title)
                    .font(StyleGuide.Typography.bodyBold)
                    .foregroundColor(AppColors.primary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        RoundedRectangle(cornerRadius: StyleGuide.CornerRadius.medium)
                            .stroke(AppColors.primary, lineWidth: 2)
                            .background(
                                RoundedRectangle(cornerRadius: StyleGuide.CornerRadius.medium)
                                    .fill(Color.clear)
                            )
                    )
            }
            .disabled(!isEnabled)
            .opacity(isEnabled ? 1.0 : 0.5)
        }
    }
    
    // MARK: - Card Container
    struct Card: View {
        let content: AnyView
        var padding: CGFloat = StyleGuide.Spacing.md
        
        init<Content: View>(padding: CGFloat = StyleGuide.Spacing.md, @ViewBuilder content: () -> Content) {
            self.padding = padding
            self.content = AnyView(content())
        }
        
        var body: some View {
            content
                .padding(padding)
                .background(
                    RoundedRectangle(cornerRadius: StyleGuide.CornerRadius.large)
                        .fill(AppColors.secondaryBackground)
                        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                )
        }
    }
    
    // MARK: - Metric Display
    struct MetricDisplay: View {
        let value: String
        let label: String
        let color: Color = AppColors.primary
        
        var body: some View {
            VStack(spacing: StyleGuide.Spacing.xs) {
                Text(value)
                    .font(StyleGuide.Typography.metricValue)
                    .foregroundColor(color)
                    .fontWeight(.bold)
                
                Text(label)
                    .font(StyleGuide.Typography.metricLabel)
                    .foregroundColor(AppColors.secondaryText)
                    .multilineTextAlignment(.center)
            }
        }
    }
    
    // MARK: - VO2 Max Display
    struct VO2MaxDisplay: View {
        let value: Int
        let isHighlighted: Bool = false
        
        var body: some View {
            VStack(spacing: StyleGuide.Spacing.sm) {
                Text("\(value)")
                    .font(StyleGuide.Typography.vo2Display)
                    .foregroundColor(isHighlighted ? AppColors.primary : AppColors.primaryText)
                    .fontWeight(.bold)
                
                Text("VO₂ Max")
                    .font(StyleGuide.Typography.metricLabel)
                    .foregroundColor(AppColors.secondaryText)
                    .textCase(.uppercase)
                    .tracking(1.2)
            }
        }
    }
    
    // MARK: - Section Header
    struct SectionHeader: View {
        let title: String
        let subtitle: String? = nil
        
        var body: some View {
            VStack(alignment: .leading, spacing: StyleGuide.Spacing.xs) {
                Text(title)
                    .font(StyleGuide.Typography.title2)
                    .foregroundColor(AppColors.primaryText)
                    .fontWeight(.bold)
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(StyleGuide.Typography.subheadline)
                        .foregroundColor(AppColors.secondaryText)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    
    // MARK: - Loading State
    struct LoadingView: View {
        let message: String = "Laster..."
        
        var body: some View {
            VStack(spacing: StyleGuide.Spacing.md) {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: AppColors.primary))
                    .scaleEffect(1.2)
                
                Text(message)
                    .font(StyleGuide.Typography.body)
                    .foregroundColor(AppColors.secondaryText)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppColors.background)
        }
    }
    
    // MARK: - Error State
    struct ErrorView: View {
        let message: String
        let retryAction: (() -> Void)? = nil
        
        var body: some View {
            VStack(spacing: StyleGuide.Spacing.md) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 48))
                    .foregroundColor(AppColors.error)
                
                Text("Noe gikk galt")
                    .font(StyleGuide.Typography.title3)
                    .foregroundColor(AppColors.primaryText)
                    .fontWeight(.semibold)
                
                Text(message)
                    .font(StyleGuide.Typography.body)
                    .foregroundColor(AppColors.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, StyleGuide.Spacing.lg)
                
                if let retryAction = retryAction {
                    PrimaryButton(title: "Prøv igjen", action: retryAction)
                        .padding(.horizontal, StyleGuide.Spacing.lg)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppColors.background)
        }
    }
    
    // MARK: - Empty State
    struct EmptyStateView: View {
        let icon: String
        let title: String
        let message: String
        let actionTitle: String? = nil
        let action: (() -> Void)? = nil
        
        var body: some View {
            VStack(spacing: StyleGuide.Spacing.lg) {
                Image(systemName: icon)
                    .font(.system(size: 64))
                    .foregroundColor(AppColors.primary.opacity(0.6))
                
                VStack(spacing: StyleGuide.Spacing.sm) {
                    Text(title)
                        .font(StyleGuide.Typography.title3)
                        .foregroundColor(AppColors.primaryText)
                        .fontWeight(.semibold)
                    
                    Text(message)
                        .font(StyleGuide.Typography.body)
                        .foregroundColor(AppColors.secondaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, StyleGuide.Spacing.lg)
                }
                
                if let actionTitle = actionTitle, let action = action {
                    PrimaryButton(title: actionTitle, action: action)
                        .padding(.horizontal, StyleGuide.Spacing.lg)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppColors.background)
        }
    }
}

// MARK: - Gradient Backgrounds
extension StyleGuide {
    struct Gradients {
        static let sunset = LinearGradient(
            colors: [AppColors.sunsetOrange, AppColors.sunsetPink, AppColors.sunsetPurple],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        static let coral = LinearGradient(
            colors: [AppColors.primary, AppColors.coralOrange],
            startPoint: .leading,
            endPoint: .trailing
        )
        
        static let warm = LinearGradient(
            colors: [AppColors.accentLight, AppColors.primaryLight],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

// MARK: - Animation Presets
extension StyleGuide {
    struct Animations {
        static let quick = Animation.easeInOut(duration: 0.2)
        static let smooth = Animation.easeInOut(duration: 0.3)
        static let bouncy = Animation.spring(response: 0.6, dampingFraction: 0.8)
        static let gentle = Animation.spring(response: 0.8, dampingFraction: 0.9)
    }
}

// MARK: - Custom Text Field Style
struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(StyleGuide.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: StyleGuide.CornerRadius.medium)
                    .fill(AppColors.secondaryBackground)
                    .stroke(AppColors.primary.opacity(0.3), lineWidth: 1)
            )
            .font(StyleGuide.Typography.body)
            .foregroundColor(AppColors.primaryText)
    }
}

// MARK: - Haptic Feedback
extension StyleGuide {
    struct Haptics {
        static func light() {
            let feedback = UIImpactFeedbackGenerator(style: .light)
            feedback.impactOccurred()
        }
        
        static func medium() {
            let feedback = UIImpactFeedbackGenerator(style: .medium)
            feedback.impactOccurred()
        }
        
        static func heavy() {
            let feedback = UIImpactFeedbackGenerator(style: .heavy)
            feedback.impactOccurred()
        }
        
        static func success() {
            let feedback = UINotificationFeedbackGenerator()
            feedback.notificationOccurred(.success)
        }
        
        static func error() {
            let feedback = UINotificationFeedbackGenerator()
            feedback.notificationOccurred(.error)
        }
        
        static func warning() {
            let feedback = UINotificationFeedbackGenerator()
            feedback.notificationOccurred(.warning)
        }
    }
}
