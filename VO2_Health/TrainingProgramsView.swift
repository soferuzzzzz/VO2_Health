import SwiftUI
import StoreKit

struct TrainingProgramsView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    @StateObject private var storeManager = StoreKitManager()
    @State private var selectedProgram: TrainingProgram?
    @State private var showingPurchase = false
    @State private var showingRandomWorkout = false
    @State private var randomWorkout: WorkoutPlan?
    @State private var showingPersonalTrainer = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: StyleGuide.Spacing.lg) {
                    // Header
                    VStack(spacing: StyleGuide.Spacing.md) {
                        Image(systemName: "dumbbell.fill")
                            .font(.system(size: 64))
                            .foregroundColor(AppColors.primary)
                        
                        Text("Treningsprogram")
                            .font(StyleGuide.Typography.title)
                            .foregroundColor(AppColors.primaryText)
                            .fontWeight(.bold)
                        
                        Text("Forbedre din kondisjon med profesjonelle treningsprogram")
                            .font(StyleGuide.Typography.body)
                            .foregroundColor(AppColors.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, StyleGuide.Spacing.lg)
                    
                    // Free Random Workout Generator
                    StyleGuide.Card {
                        VStack(spacing: StyleGuide.Spacing.md) {
                            HStack {
                                Image(systemName: "shuffle")
                                    .font(.system(size: 24))
                                    .foregroundColor(AppColors.primary)
                                
                                VStack(alignment: .leading, spacing: StyleGuide.Spacing.xs) {
                                    Text("Gratis Økt")
                                    .font(StyleGuide.Typography.title3)
                                    .foregroundColor(AppColors.primaryText)
                                    .fontWeight(.bold)
                                    
                                    Text("Få en tilfeldig treningsøkt")
                                        .font(StyleGuide.Typography.subheadline)
                                        .foregroundColor(AppColors.secondaryText)
                                }
                                
                                Spacer()
                            }
                            
                            StyleGuide.PrimaryButton(
                                title: "Generer Økt",
                                action: generateRandomWorkout
                            )
                        }
                    }
                    
                    // Training Programs
                    VStack(alignment: .leading, spacing: StyleGuide.Spacing.md) {
                        Text("Premium Treningsprogram")
                            .font(StyleGuide.Typography.title2)
                            .foregroundColor(AppColors.primaryText)
                            .fontWeight(.bold)
                            .padding(.horizontal, StyleGuide.Spacing.md)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: StyleGuide.Spacing.md) {
                            ForEach(TrainingProgram.allPrograms, id: \.id) { program in
                                TrainingProgramCard(
                                    program: program,
                                    onPurchase: { selectedProgram = program; showingPurchase = true }
                                )
                            }
                        }
                        .padding(.horizontal, StyleGuide.Spacing.md)
                    }
                    
                    // Personal Trainer Section
                    StyleGuide.Card {
                        VStack(spacing: StyleGuide.Spacing.md) {
                            HStack {
                                Image(systemName: "person.crop.circle.badge.checkmark")
                                    .font(.system(size: 24))
                                    .foregroundColor(AppColors.primary)
                                
                                VStack(alignment: .leading, spacing: StyleGuide.Spacing.xs) {
                                    Text("Personlig Trener")
                                        .font(StyleGuide.Typography.title3)
                                        .foregroundColor(AppColors.primaryText)
                                        .fontWeight(.bold)
                                    
                                    Text("Tilpasset treningsplan")
                                        .font(StyleGuide.Typography.subheadline)
                                        .foregroundColor(AppColors.secondaryText)
                                }
                                
                                Spacer()
                            }
                            
                            StyleGuide.SecondaryButton(
                                title: "Kontakt Oss",
                                action: { showingPersonalTrainer = true }
                            )
                        }
                    }
                    .padding(.horizontal, StyleGuide.Spacing.md)
                }
            }
            .navigationTitle("Trening")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingPurchase) {
                if let program = selectedProgram {
                    PurchaseView(program: program, storeManager: storeManager)
                }
            }
            .sheet(isPresented: $showingRandomWorkout) {
                if let workout = randomWorkout {
                    RandomWorkoutView(workout: workout)
                }
            }
            .sheet(isPresented: $showingPersonalTrainer) {
                PersonalTrainerContactView()
            }
        }
    }
    
    private func generateRandomWorkout() {
        randomWorkout = WorkoutPlanGenerator.generateRandomWorkout()
        showingRandomWorkout = true
    }
}

// MARK: - Training Program Model
struct TrainingProgram: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let duration: String
    let difficulty: String
    let price: String
    let features: [String]
    let icon: String
    let color: Color
    
    static let allPrograms = [
        TrainingProgram(
            title: "VO2 Max Boost",
            description: "6-ukers program for å øke din VO2 max",
            duration: "6 uker",
            difficulty: "Middels",
            price: "299 kr",
            features: ["3 økter per uke", "GPS tracking", "Progresjonsrapport"],
            icon: "heart.fill",
            color: AppColors.primary
        ),
        TrainingProgram(
            title: "Kondisjon Elite",
            description: "Avansert kondisjonstrening for elitesport",
            duration: "8 uker",
            difficulty: "Avansert",
            price: "499 kr",
            features: ["4 økter per uke", "Personlig coach", "Video-instruksjoner"],
            icon: "trophy.fill",
            color: AppColors.accent
        ),
        TrainingProgram(
            title: "Fatburn Express",
            description: "Høyintensivt program for fettforbrenning",
            duration: "4 uker",
            difficulty: "Middels",
            price: "199 kr",
            features: ["5 økter per uke", "Matplan", "Motivasjonscoach"],
            icon: "flame.fill",
            color: AppColors.error
        ),
        TrainingProgram(
            title: "Recovery Plus",
            description: "Gentle trening for rehabilitering og recovery",
            duration: "6 uker",
            difficulty: "Lett",
            price: "249 kr",
            features: ["2 økter per uke", "Fysioterapi-tips", "Fleksibilitet"],
            icon: "leaf.fill",
            color: AppColors.green
        )
    ]
}

// MARK: - Training Program Card
struct TrainingProgramCard: View {
    let program: TrainingProgram
    let onPurchase: () -> Void
    
    var body: some View {
        StyleGuide.Card {
            VStack(alignment: .leading, spacing: StyleGuide.Spacing.sm) {
                HStack {
                    Image(systemName: program.icon)
                        .font(.system(size: 24))
                        .foregroundColor(program.color)
                    
                    Spacer()
                    
                    Text(program.difficulty)
                        .font(StyleGuide.Typography.caption)
                        .foregroundColor(AppColors.secondaryText)
                        .padding(.horizontal, StyleGuide.Spacing.sm)
                        .padding(.vertical, StyleGuide.Spacing.xs)
                        .background(AppColors.secondaryBackground)
                        .cornerRadius(StyleGuide.CornerRadius.small)
                }
                
                VStack(alignment: .leading, spacing: StyleGuide.Spacing.xs) {
                    Text(program.title)
                        .font(StyleGuide.Typography.title3)
                        .foregroundColor(AppColors.primaryText)
                        .fontWeight(.bold)
                    
                    Text(program.description)
                        .font(StyleGuide.Typography.caption)
                        .foregroundColor(AppColors.secondaryText)
                        .lineLimit(2)
                    
                    Text(program.duration)
                        .font(StyleGuide.Typography.caption)
                        .foregroundColor(AppColors.primary)
                        .fontWeight(.medium)
                }
                
                VStack(alignment: .leading, spacing: StyleGuide.Spacing.xs) {
                    ForEach(program.features.prefix(2), id: \.self) { feature in
                        HStack(spacing: StyleGuide.Spacing.xs) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 12))
                                .foregroundColor(AppColors.green)
                            
                            Text(feature)
                                .font(StyleGuide.Typography.caption)
                                .foregroundColor(AppColors.secondaryText)
                        }
                    }
                }
                
                HStack {
                    Text(program.price)
                        .font(StyleGuide.Typography.title3)
                        .foregroundColor(AppColors.primary)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    StyleGuide.PrimaryButton(
                        title: "Kjøp",
                        action: onPurchase
                    )
                    .frame(maxWidth: 80)
                }
            }
        }
    }
}

// MARK: - Workout Plan Generator
struct WorkoutPlanGenerator {
    static func generateRandomWorkout() -> WorkoutPlan {
        let workouts = [
            WorkoutPlan(
                title: "Intervall Løping",
                description: "Høyintensiv intervalltrening for å øke VO2 max",
                duration: 30,
                exercises: [
                    "5 min oppvarming i lett tempo",
                    "4 x 4 min hard løping (90% maks puls)",
                    "3 min gange mellom intervaller",
                    "5 min nedkjøling"
                ],
                tips: "Hold konstant tempo gjennom intervaller. Pust dypt og fokuser på teknikken."
            ),
            WorkoutPlan(
                title: "Fartlek Trening",
                description: "Spontan fartstrening i naturen",
                duration: 45,
                exercises: [
                    "10 min lett oppvarming",
                    "20 min fartlek (varier tempo etter følelse)",
                    "10 min lett løping",
                    "5 min nedkjøling og stretching"
                ],
                tips: "Bruk naturen som motivasjon. Løp hardt opp bakker, lett nedover."
            ),
            WorkoutPlan(
                title: "Tempo Løping",
                description: "Sustained effort løping for å bygge aerob kapasitet",
                duration: 40,
                exercises: [
                    "10 min oppvarming",
                    "20 min tempo løping (80% maks puls)",
                    "10 min nedkjøning"
                ],
                tips: "Hold et tempo du kan opprettholde i 20 min. Snakk i setninger, ikke hele setninger."
            ),
            WorkoutPlan(
                title: "Hill Repeats",
                description: "Bakkeløping for styrke og kondisjon",
                duration: 35,
                exercises: [
                    "10 min oppvarming på flat mark",
                    "6 x 2 min hard løping opp bakke",
                    "2 min gange ned bakke mellom reps",
                    "5 min nedkjøning"
                ],
                tips: "Fokuser på å løpe opp bakken, ikke ned. Hold god løpeteknikk."
            ),
            WorkoutPlan(
                title: "Long Slow Distance",
                description: "Lang løpetur for å bygge aerob base",
                duration: 60,
                exercises: [
                    "5 min oppvarming",
                    "50 min lett løping (70% maks puls)",
                    "5 min nedkjøning og stretching"
                ],
                tips: "Dette er en 'conversation pace' - du skal kunne snakke underveis. Fokuser på å fullføre, ikke hastighet."
            )
        ]
        
        return workouts.randomElement() ?? workouts[0]
    }
}

// MARK: - Workout Plan Model
struct WorkoutPlan: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let duration: Int // minutes
    let exercises: [String]
    let tips: String
}

// MARK: - Random Workout View
struct RandomWorkoutView: View {
    let workout: WorkoutPlan
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: StyleGuide.Spacing.lg) {
                    // Header
                    VStack(spacing: StyleGuide.Spacing.md) {
                        Image(systemName: "shuffle")
                            .font(.system(size: 48))
                            .foregroundColor(AppColors.primary)
                        
                        Text(workout.title)
                            .font(StyleGuide.Typography.title)
                            .foregroundColor(AppColors.primaryText)
                            .fontWeight(.bold)
                        
                        Text(workout.description)
                            .font(StyleGuide.Typography.body)
                            .foregroundColor(AppColors.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, StyleGuide.Spacing.lg)
                    
                    // Duration
                    StyleGuide.Card {
                        HStack {
                            Image(systemName: "clock")
                                .font(.system(size: 20))
                                .foregroundColor(AppColors.primary)
                            
                            Text("Varighet: \(workout.duration) minutter")
                                .font(StyleGuide.Typography.title3)
                                .foregroundColor(AppColors.primaryText)
                                .fontWeight(.medium)
                            
                            Spacer()
                        }
                    }
                    
                    // Exercises
                    StyleGuide.Card {
                        VStack(alignment: .leading, spacing: StyleGuide.Spacing.md) {
                            Text("Øvelser")
                                .font(StyleGuide.Typography.title3)
                                .foregroundColor(AppColors.primaryText)
                                .fontWeight(.bold)
                            
                            ForEach(Array(workout.exercises.enumerated()), id: \.offset) { index, exercise in
                                HStack(alignment: .top, spacing: StyleGuide.Spacing.sm) {
                                    Text("\(index + 1)")
                                        .font(StyleGuide.Typography.caption)
                                        .foregroundColor(.white)
                                        .frame(width: 20, height: 20)
                                        .background(AppColors.primary)
                                        .clipShape(Circle())
                                    
                                    Text(exercise)
                                        .font(StyleGuide.Typography.body)
                                        .foregroundColor(AppColors.primaryText)
                                    
                                    Spacer()
                                }
                            }
                        }
                    }
                    
                    // Tips
                    StyleGuide.Card {
                        VStack(alignment: .leading, spacing: StyleGuide.Spacing.sm) {
                            HStack {
                                Image(systemName: "lightbulb.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(AppColors.accent)
                                
                                Text("Tips")
                                    .font(StyleGuide.Typography.title3)
                                    .foregroundColor(AppColors.primaryText)
                                    .fontWeight(.bold)
                            }
                            
                            Text(workout.tips)
                                .font(StyleGuide.Typography.body)
                                .foregroundColor(AppColors.secondaryText)
                        }
                    }
                    
                    // Start Button
                    StyleGuide.PrimaryButton(
                        title: "Start Treningsøkt",
                        action: { /* Start workout */ }
                    )
                    .padding(.horizontal, StyleGuide.Spacing.lg)
                }
            }
            .navigationTitle("Tilfeldig Økt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Ferdig") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Purchase View
struct PurchaseView: View {
    let program: TrainingProgram
    let storeManager: StoreKitManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: StyleGuide.Spacing.lg) {
                VStack(spacing: StyleGuide.Spacing.md) {
                    Image(systemName: program.icon)
                        .font(.system(size: 64))
                        .foregroundColor(program.color)
                    
                    Text(program.title)
                        .font(StyleGuide.Typography.title)
                        .foregroundColor(AppColors.primaryText)
                        .fontWeight(.bold)
                    
                    Text(program.description)
                        .font(StyleGuide.Typography.body)
                        .foregroundColor(AppColors.secondaryText)
                        .multilineTextAlignment(.center)
                }
                
                VStack(alignment: .leading, spacing: StyleGuide.Spacing.sm) {
                    ForEach(program.features, id: \.self) { feature in
                        HStack(spacing: StyleGuide.Spacing.sm) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 16))
                                .foregroundColor(AppColors.green)
                            
                            Text(feature)
                                .font(StyleGuide.Typography.body)
                                .foregroundColor(AppColors.primaryText)
                            
                            Spacer()
                        }
                    }
                }
                
                Spacer()
                
                VStack(spacing: StyleGuide.Spacing.md) {
                    Text(program.price)
                        .font(StyleGuide.Typography.title)
                        .foregroundColor(AppColors.primary)
                        .fontWeight(.bold)
                    
                    StyleGuide.PrimaryButton(
                        title: "Kjøp Nå",
                        action: { /* Purchase logic */ }
                    )
                }
            }
            .padding(StyleGuide.Spacing.lg)
            .navigationTitle("Kjøp Program")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Avbryt") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Personal Trainer Contact View
struct PersonalTrainerContactView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var email = ""
    @State private var message = ""
    @State private var showingAlert = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: StyleGuide.Spacing.lg) {
                    VStack(spacing: StyleGuide.Spacing.md) {
                        Image(systemName: "person.crop.circle.badge.checkmark")
                            .font(.system(size: 64))
                            .foregroundColor(AppColors.primary)
                        
                        Text("Personlig Trener")
                            .font(StyleGuide.Typography.title)
                            .foregroundColor(AppColors.primaryText)
                            .fontWeight(.bold)
                        
                        Text("Få en tilpasset treningsplan laget spesielt for deg")
                            .font(StyleGuide.Typography.body)
                            .foregroundColor(AppColors.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, StyleGuide.Spacing.lg)
                    
                    VStack(spacing: StyleGuide.Spacing.md) {
                        TextField("Navn", text: $name)
                            .textFieldStyle(CustomTextFieldStyle())
                        
                        TextField("E-post", text: $email)
                            .textFieldStyle(CustomTextFieldStyle())
                            .keyboardType(.emailAddress)
                        
                        VStack(alignment: .leading, spacing: StyleGuide.Spacing.xs) {
                            Text("Beskriv dine mål og behov")
                                .font(StyleGuide.Typography.body)
                                .foregroundColor(AppColors.primaryText)
                            
                            TextEditor(text: $message)
                                .frame(minHeight: 120)
                                .padding(StyleGuide.Spacing.sm)
                                .background(
                                    RoundedRectangle(cornerRadius: StyleGuide.CornerRadius.medium)
                                        .fill(AppColors.secondaryBackground)
                                        .stroke(AppColors.primary.opacity(0.3), lineWidth: 1)
                                )
                        }
                    }
                    
                    StyleGuide.PrimaryButton(
                        title: "Send Forespørsel",
                        action: sendRequest
                    )
                }
                .padding(StyleGuide.Spacing.lg)
            }
            .navigationTitle("Kontakt Oss")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Ferdig") {
                        dismiss()
                    }
                }
            }
            .alert("Forespørsel sendt!", isPresented: $showingAlert) {
                Button("OK") { dismiss() }
            } message: {
                Text("Vi kommer tilbake til deg innen 24 timer.")
            }
        }
    }
    
    private func sendRequest() {
        // Send request logic
        showingAlert = true
    }
}

#Preview {
    TrainingProgramsView(authViewModel: SimpleAuthViewModel())
}
