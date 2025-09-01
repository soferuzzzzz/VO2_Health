import SwiftUI

// MARK: - Clean Home View
struct HomeView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    @Binding var selectedTab: Int
    @State private var currentTipIndex: Int = 0
    
    private let dailyTips = [
        "💡 Konsistent trening 3-4 ganger i uken gir best resultat for VO2 max",
        "💡 Intervalltrening øker din kondisjon raskere enn jevn intensitet",
        "💡 God nattesøvn er avgjørende for å oppnå optimal ytelse",
        "💡 Hydratering før, under og etter trening forbedrer ytelsen",
        "💡 Kombiner styrke- og kondisjonstrening for maksimal effekt",
        "💡 Varm opp grundig i 10-15 minutter før intensiv trening",
        "💡 Varier treningsintensiteten for å unngå plateauer",
        "💡 Høyt intensitetsintervall (HIIT) er svært effektivt for VO2 max",
        "💡 Konsistent rutine er viktigere enn perfekt trening hver gang",
        "💡 Lyt til kroppen din - hvile er like viktig som trening",
        "💡 Mål progress regelmessig for å holde motivasjonen oppe",
        "💡 Gruppetrening kan øke motivasjonen og ytelsen",
        "💡 Fokus på teknikk først, deretter intensitet",
        "💡 Regelmessig stretching forbedrer fleksibilitet og ytelse",
        "💡 Kosthold påvirker treningsevnen og gjenoppretting"
    ]
    
    private let dailyQuotes = [
        "🎭 'Jeg løper ikke for å komme noe sted, jeg løper for å unngå å være noe sted' - En AI som har lest for mye filosofi",
        "🤖 'VO2 max er som en CPU - jo høyere, jo bedre, men vifta må også fungere' - Teknisk AI",
        "🏃 'Jeg løper fordi jeg kan, jeg løper fordi jeg må, jeg løper fordi jeg glemte å ta bussen' - Praktisk AI",
        "💪 'Kondisjon er som en god vits - det tar tid å bygge opp, men når det fungerer, er det magisk' - Humoristisk AI",
        "🧠 'Min hjerne sier stopp, men min AI-algoritme sier fortsett' - Selvbevisst AI",
        "🌟 'Jeg er ikke rask, jeg er bare i en annen tidsone enn alle andre' - Relativistisk AI",
        "🎯 'Målet er ikke å være perfekt, det er å være bedre enn i går, og bedre enn forrige uke' - Optimistisk AI",
        "🔥 'Jeg brenner kalorier som en AI brenner CPU-sykluser - effektivt og med støtte' - Effektivitets-AI",
        "🚀 'Jeg løper ikke for å flykte fra noe, jeg løper for å møte meg selv på veien' - Eksistensiell AI",
        "⚡ 'Hastighet er relativ, men utmattelse er absolutt' - Einsteinsk AI",
        "🎪 'Jeg er ikke en løper, jeg er en kunstner som bruker asfalt som mitt medium' - Kunstnerisk AI",
        "🔬 'Jeg eksperimenterer med min ytelse som en vitenskapsmann - systematisk og med nysgjerrighet' - Vitenskapelig AI",
        "🎭 'Jeg spiller rollen som en atlet, men i virkeligheten er jeg bare en AI som prøver å forstå menneskelig bevegelse' - Teatralsk AI",
        "🌊 'Jeg flyter over bakken som en AI flyter over data - glatt og med mål' - Flytende AI",
        "🎵 'Jeg har min egen rytme, min egen melodi, min egen AI-genererte playlist' - Musikalsk AI"
    ]
    
    private var currentTip: String {
        let calendar = Calendar.current
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return dailyTips[dayOfYear % dailyTips.count]
    }
    
    private var currentQuote: String {
        let calendar = Calendar.current
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return dailyQuotes[dayOfYear % dailyQuotes.count]
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Error Alert
                    if let errorMessage = authViewModel.errorMessage {
                        ErrorAlertView(
                            message: errorMessage,
                            onDismiss: { authViewModel.clearError() }
                        )
                    }
                    
                    welcomeHeader
                    vo2MaxSection
                    quickActionsSection
                    weeklyProgressSection
                    dailyTipSection
                    dailyQuoteSection
                }
                .padding()
            }
            .navigationTitle("Hjem")
            .navigationBarHidden(true)
            .onReceive(NotificationCenter.default.publisher(for: .vo2MaxUpdated)) { _ in
                // Refresh view when VO₂ max is updated
            }
        }
    }
    
    // MARK: - View Components
    private var welcomeHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text("Velkommen tilbake!")
                    .font(StyleGuide.Typography.title2)
                    .foregroundColor(AppColors.secondaryText)
                
                Text(authViewModel.username.isEmpty ? "Bruker" : authViewModel.username)
                    .font(StyleGuide.Typography.largeTitle)
                    .foregroundColor(AppColors.primaryText)
                    .fontWeight(.bold)
            }
            
            Spacer()
            
            // Animated pulse circle
            Circle()
                .fill(AppColors.primary.gradient)
                .frame(width: 60, height: 60)
                .overlay(
                    Image(systemName: "heart.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                )
                .shadow(color: AppColors.primary.opacity(0.3), radius: 8, x: 0, y: 4)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: StyleGuide.CornerRadius.large)
                .fill(AppColors.primary.opacity(0.1))
        )
    }
    
    private var vo2MaxSection: some View {
        StyleGuide.Card {
            VStack(spacing: StyleGuide.Spacing.lg) {
                HStack {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 32))
                        .foregroundColor(AppColors.primary)
                    Text("DIN VO₂ MAKS")
                        .font(StyleGuide.Typography.title2)
                        .foregroundColor(AppColors.primaryText)
                        .fontWeight(.bold)
                    Spacer()
                }
                
                HStack(spacing: StyleGuide.Spacing.lg) {
                    StyleGuide.MetricDisplay(
                        value: "\(Int(authViewModel.currentVO2Max))",
                        label: "ml/kg/min"
                    )
                    
                    StyleGuide.MetricDisplay(
                        value: String(format: "%.1f", authViewModel.weight),
                        label: "kg"
                    )
                }
                
                // Performance info
                HStack {
                    Image(systemName: "info.circle")
                        .foregroundColor(AppColors.blue)
                    Text("Treningshistorikk: \(authViewModel.workoutHistorySize)")
                        .font(StyleGuide.Typography.caption)
                        .foregroundColor(AppColors.secondaryText)
                    Spacer()
                }
            }
        }
    }
    
    private var quickActionsSection: some View {
        StyleGuide.Card {
            VStack(spacing: StyleGuide.Spacing.md) {
                StyleGuide.SectionHeader(title: "Hurtig Handlinger")
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: StyleGuide.Spacing.md) {
                    QuickActionCard(
                        title: "Start Test",
                        icon: "timer",
                        color: AppColors.primary
                    ) {
                        selectedTab = 1 // Navigate to TrackView
                    }
                    
                    QuickActionCard(
                        title: "Se Toppliste",
                        icon: "trophy",
                        color: AppColors.accent
                    ) {
                        selectedTab = 2 // Navigate to LeaderboardView
                    }
                    
                    QuickActionCard(
                        title: "Trening",
                        icon: "dumbbell",
                        color: AppColors.green
                    ) {
                        selectedTab = 3 // Navigate to TrainingProgramsView
                    }
                    
                    QuickActionCard(
                        title: "Profil",
                        icon: "person",
                        color: AppColors.blue
                    ) {
                        selectedTab = 4 // Navigate to ProfileView
                    }
                }
            }
        }
    }
    
    private var weeklyProgressSection: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.title2)
                    .foregroundColor(.blue)
                Text("Ukentlig Progress")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
            }
            
            // Simple progress chart placeholder
            HStack(spacing: 8) {
                ForEach(0..<7, id: \.self) { day in
                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.appPrimary.opacity(0.3))
                            .frame(height: 60)
                        
                        Text(["M", "T", "O", "T", "F", "L", "S"][day])
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Text("Ingen aktivitet denne uken")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.top, 8)
        }
        .padding()
        .background(Color(.tertiarySystemBackground))
        .cornerRadius(16)
    }
    
    private var dailyTipSection: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .font(.title2)
                    .foregroundColor(.yellow)
                Text("Dagens Tips")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
            }
            
            Text(currentTip)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.leading)
                .padding()
                .background(Color.yellow.opacity(0.1))
                .cornerRadius(12)
        }
        .padding()
        .background(Color(.tertiarySystemBackground))
        .cornerRadius(16)
    }
    
    private var dailyQuoteSection: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "quote.bubble.fill")
                    .font(.title2)
                    .foregroundColor(.purple)
                Text("Dagens Sitater")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
            }
            
            Text(currentQuote)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.leading)
                .padding()
                .background(Color.purple.opacity(0.1))
                .cornerRadius(12)
        }
        .padding()
        .background(Color(.tertiarySystemBackground))
        .cornerRadius(16)
    }
}

// MARK: - Quick Action Card
struct QuickActionCard: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.quaternarySystemFill))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Error Alert View
struct ErrorAlertView: View {
    let message: String
    let onDismiss: () -> Void
    
    var body: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.red)
            
            Text(message)
                .font(.caption)
                .foregroundColor(.primary)
                .multilineTextAlignment(.leading)
            
            Spacer()
            
            Button("✕") {
                onDismiss()
            }
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.red.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.red.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    HomeView(authViewModel: SimpleAuthViewModel(), selectedTab: .constant(0)) // Pass a mock or dummy instance for preview
}
