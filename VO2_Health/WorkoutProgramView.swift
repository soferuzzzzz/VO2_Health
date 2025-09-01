import SwiftUI

// MARK: - Workout Program View
struct WorkoutProgramView: View {
    @State private var selectedCategory: WorkoutCategory = .beginner
    @State private var showingPaywall = false
    @State private var selectedWorkout: WorkoutProgram?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 16) {
                        Text("VO₂ Treningsøkter")
                            .font(.largeTitle)
                            .bold()
                            .foregroundColor(.primary)
                        
                        Text("Velg fra våre ekspertutviklede økter for å forbedre din kondisjon")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top)
                    
                    // Category Selector
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(WorkoutCategory.allCases, id: \.self) { category in
                                CategoryButton(
                                    category: category,
                                    isSelected: selectedCategory == category
                                ) {
                                    selectedCategory = category
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Workout Programs Grid
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 2), spacing: 16) {
                        ForEach(getWorkoutsForCategory(selectedCategory), id: \.id) { workout in
                            WorkoutCard(
                                workout: workout,
                                onTap: {
                                    if workout.isPremium {
                                        selectedWorkout = workout
                                        showingPaywall = true
                                    } else {
                                        // Handle free workout
                                        print("Starting free workout: \(workout.title)")
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal)
                    
                    // Premium Banner
                    VStack(spacing: 12) {
                        HStack {
                            Image(systemName: "crown.fill")
                                .foregroundColor(.yellow)
                            Text("Premium Treningsprogram")
                                .font(.headline)
                                .foregroundColor(.primary)
                        }
                        
                        Text("Få tilgang til alle 50+ ekspertutviklede økter, personlig tilpasning og detaljerte analyser")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        Button("Oppgrader til Premium") {
                            showingPaywall = true
                        }
                        .buttonStyle(.borderedProminent)
                        .font(.headline)
                    }
                    .padding()
                    .background(Color(red: 0.3, green: 0.7, blue: 0.7).opacity(0.1))
                    .cornerRadius(16)
                    .padding(.horizontal)
                }
            }
            .navigationTitle("Treningsprogram")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingPaywall) {
                PaywallView(selectedWorkout: selectedWorkout)
            }
        }
    }
    
    private func getWorkoutsForCategory(_ category: WorkoutCategory) -> [WorkoutProgram] {
        return WorkoutProgram.allWorkouts.filter { $0.category == category }
    }
}

// MARK: - Workout Category
enum WorkoutCategory: String, CaseIterable {
    case beginner = "Nybegynner"
    case intermediate = "Mellomnivå"
    case advanced = "Avansert"
    case elite = "Elite"
    
    var icon: String {
        switch self {
        case .beginner: return "figure.walk"
        case .intermediate: return "figure.run"
        case .advanced: return "figure.hiking"
        case .elite: return "figure.climbing"
        }
    }
    
    var color: Color {
        switch self {
        case .beginner: return .green
        case .intermediate: return .blue
        case .advanced: return .orange
        case .elite: return .purple
        }
    }
}

// MARK: - Workout Program Model
struct WorkoutProgram: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let duration: String
    let intensity: String
    let category: WorkoutCategory
    let isPremium: Bool
    let targetVO2: String
    let calories: String
    let icon: String
}

// MARK: - Workout Programs Data
extension WorkoutProgram {
    static let allWorkouts: [WorkoutProgram] = [
        // Beginner Workouts (Free)
        WorkoutProgram(
            title: "Første Steg",
            description: "Enkel gange for nybegynnere",
            duration: "20 min",
            intensity: "Lav",
            category: .beginner,
            isPremium: false,
            targetVO2: "25-30",
            calories: "120-150",
            icon: "figure.walk"
        ),
        WorkoutProgram(
            title: "Basis Kondisjon",
            description: "Grunnleggende kondisjonstrening",
            duration: "30 min",
            intensity: "Lav-Medium",
            category: .beginner,
            isPremium: false,
            targetVO2: "30-35",
            calories: "180-220",
            icon: "figure.run"
        ),
        
        // Intermediate Workouts (Premium)
        WorkoutProgram(
            title: "Intervall Løping",
            description: "Effektiv intervalltrening for bedre kondisjon",
            duration: "45 min",
            intensity: "Medium",
            category: .intermediate,
            isPremium: true,
            targetVO2: "40-50",
            calories: "350-450",
            icon: "timer"
        ),
        WorkoutProgram(
            title: "Høyintensitet",
            description: "Kort men intens trening for maksimal effekt",
            duration: "25 min",
            intensity: "Høy",
            category: .intermediate,
            isPremium: true,
            targetVO2: "45-55",
            calories: "300-400",
            icon: "flame.fill"
        ),
        
        // Advanced Workouts (Premium)
        WorkoutProgram(
            title: "Elite Intervaller",
            description: "Avansert intervalltrening for elitesport",
            duration: "60 min",
            intensity: "Høy",
            category: .advanced,
            isPremium: true,
            targetVO2: "55-65",
            calories: "500-650",
            icon: "bolt.fill"
        ),
        WorkoutProgram(
            title: "Maraton Prep",
            description: "Langsiktig utholdenhetstrening",
            duration: "90 min",
            intensity: "Medium-Høy",
            category: .advanced,
            isPremium: true,
            targetVO2: "50-60",
            calories: "600-750",
            icon: "flag.filled"
        ),
        
        // Elite Workouts (Premium)
        WorkoutProgram(
            title: "Olympisk Nivå",
            description: "Profesjonell trening for eliteutøvere",
            duration: "120 min",
            intensity: "Ekstrem",
            category: .elite,
            isPremium: true,
            targetVO2: "65-75",
            calories: "800-1000",
            icon: "medal.fill"
        ),
        WorkoutProgram(
            title: "Ultra Kondisjon",
            description: "Ultra-utholdenhet for ekstremt sports",
            duration: "180 min",
            intensity: "Ekstrem",
            category: .elite,
            isPremium: true,
            targetVO2: "70-80",
            calories: "1200-1500",
            icon: "mountain.2.fill"
        )
    ]
}

// MARK: - Category Button
struct CategoryButton: View {
    let category: WorkoutCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: category.icon)
                    .font(.system(size: 16))
                Text(category.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(isSelected ? category.color : Color(.systemGray6))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(20)
        }
    }
}

// MARK: - Workout Card
struct WorkoutCard: View {
    let workout: WorkoutProgram
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                // Header
                HStack {
                    Image(systemName: workout.icon)
                        .font(.title2)
                        .foregroundColor(workout.category.color)
                    
                    Spacer()
                    
                    if workout.isPremium {
                        Image(systemName: "crown.fill")
                            .font(.caption)
                            .foregroundColor(.yellow)
                    }
                }
                
                // Title and Description
                VStack(alignment: .leading, spacing: 4) {
                    Text(workout.title)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                    
                    Text(workout.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                }
                
                // Stats
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Label(workout.duration, systemImage: "clock")
                        Spacer()
                        Label(workout.intensity, systemImage: "flame")
                    }
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    
                    HStack {
                        Label("VO₂ \(workout.targetVO2)", systemImage: "heart")
                        Spacer()
                        Label(workout.calories, systemImage: "burn")
                    }
                    .font(.caption2)
                    .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color(red: 0.3, green: 0.7, blue: 0.7).opacity(0.08))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(workout.category.color.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Paywall View (Simplified for Testing)
struct PaywallView: View {
    let selectedWorkout: WorkoutProgram?
    @Environment(\.dismiss) private var dismiss
    @State private var showingPurchaseAlert = false
    @State private var purchaseMessage = ""
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 16) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.yellow)
                        
                        Text("Oppgrader til Premium")
                            .font(.largeTitle)
                            .bold()
                        
                        Text("Få tilgang til alle 50+ ekspertutviklede VO₂ økter")
                            .font(.title3)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    // Features
                    VStack(spacing: 16) {
                        PremiumFeatureRow(icon: "figure.run", title: "50+ Treningsprogram", description: "Fra nybegynner til elite-nivå")
                        PremiumFeatureRow(icon: "chart.line.uptrend.xyaxis", title: "Detaljert Analyse", description: "Se din VO₂ utvikling over tid")
                        PremiumFeatureRow(icon: "person.crop.circle.badge.checkmark", title: "Personlig Tilpasning", description: "Økter tilpasset din kondisjon")
                        PremiumFeatureRow(icon: "video.fill", title: "Video Instruksjoner", description: "Lær riktig teknikk fra eksperter")
                    }
                    
                    // Pricing
                    VStack(spacing: 16) {
                        Text("Kun 99 kr/mnd")
                            .font(.title)
                            .bold()
                        
                        Text("Eller 999 kr/år (Spar 189 kr)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(red: 0.3, green: 0.7, blue: 0.7).opacity(0.1))
                    .cornerRadius(16)
                    
                    // Action Buttons (Simplified for Testing)
                    VStack(spacing: 12) {
                        Button("Start Premium Prøveperiode") {
                            // Simulate purchase for testing
                            purchaseMessage = "�� Prøveperiode startet! Du har nå Premium tilgang i 7 dager."
                            showingPurchaseAlert = true
                        }
                        .buttonStyle(.borderedProminent)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        
                        Button("Kjøp Årlig (Spar 189 kr)") {
                            // Simulate purchase for testing
                            purchaseMessage = "🎉 Årlig abonnement aktivert! Du sparer 189 kr."
                            showingPurchaseAlert = true
                        }
                        .buttonStyle(.bordered)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                    }
                    
                    // Terms
                    Text("7 dagers gratis prøveperiode. Avbryt når som helst.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
            }
            .navigationTitle("Premium")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Lukk") {
                        dismiss()
                    }
                }
            }
            .alert("Kjøp Bekreftet", isPresented: $showingPurchaseAlert) {
                Button("OK") {
                    // Auto-dismiss after 2 seconds
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        dismiss()
                    }
                }
            } message: {
                Text(purchaseMessage)
            }
        }
    }
}

// MARK: - Premium Feature Row
struct PremiumFeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    WorkoutProgramView()
}
