import SwiftUI

struct SimpleSettingsView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    @State private var showingWeightEditor = false
    @State private var showingPrivacyPolicy = false
    @State private var showingTermsOfService = false
    @State private var showingDataCollection = false
    @State private var showingSupport = false
    @State private var showingAbout = false
    
    var body: some View {
        NavigationView {
            List {
                // User Profile Section
                Section("Profil") {
                    HStack {
                        Text("Brukernavn")
                        Spacer()
                        Text(authViewModel.username.isEmpty ? "Ikke satt" : authViewModel.username)
                            .foregroundColor(AppColors.secondaryText)
                    }
                    
                    HStack {
                        Text("Vekt")
                        Spacer()
                        Text("\(String(format: "%.1f", authViewModel.weight)) kg")
                            .foregroundColor(AppColors.secondaryText)
                    }
                    .onTapGesture {
                        showingWeightEditor = true
                    }
                    
                    HStack {
                        Text("VO2 Max")
                        Spacer()
                        Text("\(String(format: "%.1f", authViewModel.currentVO2Max))")
                            .foregroundColor(AppColors.secondaryText)
                    }
                }
                
                // App Settings Section
                Section("App Innstillinger") {
                    NavigationLink("Notifikasjoner") {
                        NotificationSettingsView()
                    }
                    
                    NavigationLink("Personvern") {
                        PrivacySettingsView()
                    }
                    
                    NavigationLink("Språk") {
                        LanguageSettingsView()
                    }
                }
                
                // Legal & Support Section
                Section("Juridisk & Støtte") {
                    Button("Personvernpolicy") {
                        showingPrivacyPolicy = true
                    }
                    .foregroundColor(AppColors.primary)
                    
                    Button("Vilkår for bruk") {
                        showingTermsOfService = true
                    }
                    .foregroundColor(AppColors.primary)
                    
                    Button("Datainnsamling") {
                        showingDataCollection = true
                    }
                    .foregroundColor(AppColors.primary)
                    
                    Button("Kontakt støtte") {
                        showingSupport = true
                    }
                    .foregroundColor(AppColors.primary)
                }
                
                // Account Section
                Section("Konto") {
                    Button("Logg ut") {
                        authViewModel.signOut()
                    }
                    .foregroundColor(AppColors.error)
                }
                
                // About Section
                Section("Om appen") {
                    Button("Om VO2 Health") {
                        showingAbout = true
                    }
                    .foregroundColor(AppColors.primary)
                    
                    HStack {
                        Text("Versjon")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(AppColors.secondaryText)
                    }
                    
                    HStack {
                        Text("Bygget")
                        Spacer()
                        Text("2024")
                            .foregroundColor(AppColors.secondaryText)
                    }
                }
            }
            .navigationTitle("Innstillinger")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingWeightEditor) {
                WeightEditorView(authViewModel: authViewModel)
            }
            .sheet(isPresented: $showingPrivacyPolicy) {
                PrivacyPolicyView()
            }
            .sheet(isPresented: $showingTermsOfService) {
                TermsOfServiceView()
            }
            .sheet(isPresented: $showingDataCollection) {
                DataCollectionView()
            }
            .sheet(isPresented: $showingSupport) {
                SupportView()
            }
            .sheet(isPresented: $showingAbout) {
                AboutView()
            }
        }
    }
}

// MARK: - Weight Editor View
struct WeightEditorView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var newWeight: Double
    
    init(authViewModel: SimpleAuthViewModel) {
        self.authViewModel = authViewModel
        self._newWeight = State(initialValue: authViewModel.weight)
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: StyleGuide.Spacing.lg) {
                VStack(spacing: StyleGuide.Spacing.md) {
                    Text("Endre vekt")
                        .font(StyleGuide.Typography.title2)
                        .foregroundColor(AppColors.primaryText)
                        .fontWeight(.bold)
                    
                    Text("Din nåværende vekt: \(String(format: "%.1f", authViewModel.weight)) kg")
                        .font(StyleGuide.Typography.body)
                        .foregroundColor(AppColors.secondaryText)
                }
                
                VStack(spacing: StyleGuide.Spacing.sm) {
                    Text("Ny vekt (kg)")
                        .font(StyleGuide.Typography.body)
                        .foregroundColor(AppColors.primaryText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    TextField("Vekt", value: $newWeight, format: .number)
                        .textFieldStyle(CustomTextFieldStyle())
                        .keyboardType(.decimalPad)
                }
                
                Spacer()
                
                StyleGuide.PrimaryButton(
                    title: "Lagre endring",
                    action: saveWeight
                )
                .padding(.horizontal, StyleGuide.Spacing.lg)
            }
            .padding(StyleGuide.Spacing.lg)
            .navigationTitle("Vekt")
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
    
    private func saveWeight() {
        authViewModel.updateWeight(newWeight)
        dismiss()
    }
}

// MARK: - Privacy Policy View
struct PrivacyPolicyView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: StyleGuide.Spacing.lg) {
                    Text("Personvernpolicy")
                        .font(StyleGuide.Typography.title)
                        .foregroundColor(AppColors.primaryText)
                        .fontWeight(.bold)
                    
                    Text("Sist oppdatert: 1. januar 2024")
                        .font(StyleGuide.Typography.caption)
                        .foregroundColor(AppColors.secondaryText)
                    
                    VStack(alignment: .leading, spacing: StyleGuide.Spacing.md) {
                        PolicySection(
                            title: "1. Informasjon vi samler inn",
                            content: """
                            • Brukerprofil (navn, e-post, alder, kjønn)
                            • Treningsdata (VO₂ max, distanse, hastighet)
                            • Lokasjonsdata (kommune, fylke)
                            • App-bruk (funksjoner du bruker, feilmeldinger)
                            """
                        )
                        
                        PolicySection(
                            title: "2. Hvorfor vi samler informasjon",
                            content: """
                            • Forbedre app-opplevelsen
                            • Gi personlige treningsanbefalinger
                            • Sammenligne resultater med andre brukere
                            • Forbedre appens ytelse og stabilitet
                            """
                        )
                        
                        PolicySection(
                            title: "3. Hvordan vi deler informasjon",
                            content: """
                            • Kun anonymiserte data for statistikk
                            • Ingen personlig informasjon selges til tredjeparter
                            • Data deles kun med ditt samtykke
                            """
                        )
                        
                        PolicySection(
                            title: "4. Dine rettigheter",
                            content: """
                            • Tilgang til dine data
                            • Rettelse av feil informasjon
                            • Sletting av konto og data
                            • Eksport av dine data
                            """
                        )
                        
                        PolicySection(
                            title: "5. Kontakt oss",
                            content: """
                            E-post: privacy@vo2health.no
                            Telefon: +47 123 45 678
                            Adresse: VO2 Health AS, Oslo, Norge
                            """
                        )
                    }
                }
                .padding(StyleGuide.Spacing.lg)
            }
            .navigationTitle("Personvernpolicy")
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

// MARK: - Terms of Service View
struct TermsOfServiceView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: StyleGuide.Spacing.lg) {
                    Text("Vilkår for bruk")
                        .font(StyleGuide.Typography.title)
                        .foregroundColor(AppColors.primaryText)
                        .fontWeight(.bold)
                    
                    Text("Sist oppdatert: 1. januar 2024")
                        .font(StyleGuide.Typography.caption)
                        .foregroundColor(AppColors.secondaryText)
                    
                    VStack(alignment: .leading, spacing: StyleGuide.Spacing.md) {
                        PolicySection(
                            title: "1. Godkjenning av vilkår",
                            content: """
                            Ved å bruke VO2 Health appen godtar du disse vilkårene.
                            Hvis du ikke godtar vilkårene, må du slutte å bruke appen.
                            """
                        )
                        
                        PolicySection(
                            title: "2. Bruk av appen",
                            content: """
                            • Du må være minst 13 år for å bruke appen
                            • Du er ansvarlig for å oppgi riktig informasjon
                            • Du må ikke misbruke appen eller andre brukere
                            • Du må følge alle gjeldende lover og regler
                            """
                        )
                        
                        PolicySection(
                            title: "3. Treningssikkerhet",
                            content: """
                            • Konsulter lege før du starter ny treningsrutine
                            • Appen gir ikke medisinsk rådgivning
                            • Du er ansvarlig for din egen sikkerhet under trening
                            • Stopp umiddelbart hvis du opplever smerter
                            """
                        )
                        
                        PolicySection(
                            title: "4. Betalingsbetingelser",
                            content: """
                            • Premium-funksjoner krever betaling
                            • Alle kjøp er endelige
                            • Refusjon gis kun i spesielle tilfeller
                            • Priser kan endres med forvarsel
                            """
                        )
                        
                        PolicySection(
                            title: "5. Ansvar og begrensninger",
                            content: """
                            • VO2 Health er ikke ansvarlig for skader
                            • Appen leveres "som den er"
                            • Vi garanterer ikke kontinuerlig tilgjengelighet
                            • Du bruker appen på egen risiko
                            """
                        )
                    }
                }
                .padding(StyleGuide.Spacing.lg)
            }
            .navigationTitle("Vilkår for bruk")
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

// MARK: - Data Collection View
struct DataCollectionView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: StyleGuide.Spacing.lg) {
                    Text("Datainnsamling")
                        .font(StyleGuide.Typography.title)
                        .foregroundColor(AppColors.primaryText)
                        .fontWeight(.bold)
                    
                    Text("Sist oppdatert: 1. januar 2024")
                        .font(StyleGuide.Typography.caption)
                        .foregroundColor(AppColors.secondaryText)
                    
                    VStack(alignment: .leading, spacing: StyleGuide.Spacing.md) {
                        PolicySection(
                            title: "Hvilke data samler vi inn?",
                            content: """
                            • Treningsdata (VO₂ max, distanse, hastighet, puls)
                            • Brukerprofil (navn, alder, kjønn, vekt)
                            • Lokasjonsdata (GPS-koordinater under trening)
                            • App-bruk (hvilke funksjoner du bruker)
                            • Tekniske data (app-versjon, enhetstype, feilmeldinger)
                            """
                        )
                        
                        PolicySection(
                            title: "Hvorfor samler vi disse dataene?",
                            content: """
                            • Gi personlige treningsanbefalinger
                            • Beregne og vise VO₂ max-verdier
                            • Sammenligne resultater med andre brukere
                            • Forbedre appens ytelse og stabilitet
                            • Gi kundestøtte og feilsøking
                            """
                        )
                        
                        PolicySection(
                            title: "Hvordan beskytter vi dine data?",
                            content: """
                            • All data krypteres under overføring og lagring
                            • Tilgang begrenses til autorisert personell
                            • Regelmessige sikkerhetsoppdateringer
                            • Overholdelse av GDPR og norsk personvernlov
                            """
                        )
                        
                        PolicySection(
                            title: "Dine rettigheter",
                            content: """
                            • Tilgang: Se alle data vi har om deg
                            • Rettelse: Korriger feil informasjon
                            • Sletting: Be om sletting av konto og data
                            • Eksport: Last ned dine data
                            • Begrensning: Begrens hvordan data brukes
                            """
                        )
                        
                        PolicySection(
                            title: "Kontakt oss om datainnsamling",
                            content: """
                            E-post: data@vo2health.no
                            Telefon: +47 123 45 678
                            Adresse: VO2 Health AS, Oslo, Norge
                            """
                        )
                    }
                }
                .padding(StyleGuide.Spacing.lg)
            }
            .navigationTitle("Datainnsamling")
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

// MARK: - Policy Section Component
struct PolicySection: View {
    let title: String
    let content: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: StyleGuide.Spacing.sm) {
            Text(title)
                .font(StyleGuide.Typography.title3)
                .foregroundColor(AppColors.primaryText)
                .fontWeight(.bold)
            
            Text(content)
                .font(StyleGuide.Typography.body)
                .foregroundColor(AppColors.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Support View
struct SupportView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: StyleGuide.Spacing.lg) {
                VStack(spacing: StyleGuide.Spacing.md) {
                    Image(systemName: "questionmark.circle.fill")
                        .font(.system(size: 64))
                        .foregroundColor(AppColors.primary)
                    
                    Text("Trenger du hjelp?")
                        .font(StyleGuide.Typography.title2)
                        .foregroundColor(AppColors.primaryText)
                        .fontWeight(.bold)
                    
                    Text("Vi er her for å hjelpe deg med spørsmål om VO2 Health appen.")
                        .font(StyleGuide.Typography.body)
                        .foregroundColor(AppColors.secondaryText)
                        .multilineTextAlignment(.center)
                }
                
                VStack(spacing: StyleGuide.Spacing.md) {
                    StyleGuide.SecondaryButton(
                        title: "E-post: support@vo2health.no",
                        action: { /* Open email */ }
                    )
                    
                    StyleGuide.SecondaryButton(
                        title: "FAQ",
                        action: { /* Open FAQ */ }
                    )
                }
                
                Spacer()
            }
            .padding(StyleGuide.Spacing.lg)
            .navigationTitle("Støtte")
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

// MARK: - About View
struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: StyleGuide.Spacing.lg) {
                VStack(spacing: StyleGuide.Spacing.md) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 64))
                        .foregroundColor(AppColors.primary)
                    
                    Text("VO2 Health")
                        .font(StyleGuide.Typography.title)
                        .foregroundColor(AppColors.primaryText)
                        .fontWeight(.bold)
                    
                    Text("Din personlige kondisjonscoach")
                        .font(StyleGuide.Typography.body)
                        .foregroundColor(AppColors.secondaryText)
                }
                
                VStack(spacing: StyleGuide.Spacing.sm) {
                    HStack {
                        Text("Versjon:")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(AppColors.secondaryText)
                    }
                    
                    HStack {
                        Text("Bygget:")
                        Spacer()
                        Text("2024")
                            .foregroundColor(AppColors.secondaryText)
                    }
                    
                    HStack {
                        Text("Utviklet av:")
                        Spacer()
                        Text("VO2 Health Team")
                            .foregroundColor(AppColors.secondaryText)
                    }
                }
                .font(StyleGuide.Typography.body)
                
                Spacer()
            }
            .padding(StyleGuide.Spacing.lg)
            .navigationTitle("Om appen")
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

// MARK: - Notification Settings View
struct NotificationSettingsView: View {
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("workoutReminders") private var workoutReminders = true
    @AppStorage("friendRequests") private var friendRequests = true
    @AppStorage("leaderboardUpdates") private var leaderboardUpdates = false
    @AppStorage("reminderTime") private var reminderTime = Date()
    
    var body: some View {
        List {
            Section("Notifikasjoner") {
                Toggle("Aktiver notifikasjoner", isOn: $notificationsEnabled)
                    .toggleStyle(SwitchToggleStyle(tint: AppColors.primary))
            }
            
            if notificationsEnabled {
                Section("Notifikasjonstyper") {
                    Toggle("Treningspåminnelser", isOn: $workoutReminders)
                        .toggleStyle(SwitchToggleStyle(tint: AppColors.primary))
                    
                    Toggle("Vennforespørsler", isOn: $friendRequests)
                        .toggleStyle(SwitchToggleStyle(tint: AppColors.primary))
                    
                    Toggle("Toppliste-oppdateringer", isOn: $leaderboardUpdates)
                        .toggleStyle(SwitchToggleStyle(tint: AppColors.primary))
                }
                
                Section("Påminnelser") {
                    DatePicker("Treningspåminnelse", selection: $reminderTime, displayedComponents: .hourAndMinute)
                        .accentColor(AppColors.primary)
                }
            }
        }
        .navigationTitle("Notifikasjoner")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Privacy Settings View
struct PrivacySettingsView: View {
    @AppStorage("shareWorkouts") private var shareWorkouts = false
    @AppStorage("shareLocation") private var shareLocation = false
    @AppStorage("analyticsEnabled") private var analyticsEnabled = true
    @AppStorage("crashlyticsEnabled") private var crashlyticsEnabled = true
    @State private var showingDataExport = false
    @State private var showingDeleteAccount = false
    
    var body: some View {
        List {
            Section("Data deling") {
                Toggle("Del treningsøkter med venner", isOn: $shareWorkouts)
                    .toggleStyle(SwitchToggleStyle(tint: AppColors.primary))
                
                Toggle("Del lokasjon i topplister", isOn: $shareLocation)
                    .toggleStyle(SwitchToggleStyle(tint: AppColors.primary))
            }
            
            Section("Analytikk") {
                Toggle("Hjelp oss forbedre appen (anonym data)", isOn: $analyticsEnabled)
                    .toggleStyle(SwitchToggleStyle(tint: AppColors.primary))
                
                Toggle("Crash-rapportering", isOn: $crashlyticsEnabled)
                    .toggleStyle(SwitchToggleStyle(tint: AppColors.primary))
            }
            
            Section("Data kontroll") {
                Button("Eksporter mine data") {
                    showingDataExport = true
                }
                .foregroundColor(AppColors.primary)
                
                Button("Slett konto") {
                    showingDeleteAccount = true
                }
                .foregroundColor(AppColors.error)
            }
        }
        .navigationTitle("Personvern")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Eksporter data", isPresented: $showingDataExport) {
            Button("OK") { }
        } message: {
            Text("En e-post med dine data vil bli sendt til deg innen 24 timer.")
        }
        .alert("Slett konto", isPresented: $showingDeleteAccount) {
            Button("Avbryt", role: .cancel) { }
            Button("Slett", role: .destructive) { /* Delete account logic */ }
        } message: {
            Text("Er du sikker på at du vil slette kontoen din? Denne handlingen kan ikke angres.")
        }
    }
}

// MARK: - Language Settings View
struct LanguageSettingsView: View {
    @AppStorage("selectedLanguage") private var selectedLanguage = "no"
    @AppStorage("selectedRegion") private var selectedRegion = "NO"
    
    private let languages = [
        ("no", "Norsk", "🇳🇴"),
        ("en", "English", "🇺🇸"),
        ("sv", "Svenska", "🇸🇪"),
        ("da", "Dansk", "🇩🇰")
    ]
    
    private let regions = [
        ("NO", "Norge", "🇳🇴"),
        ("SE", "Sverige", "🇸🇪"),
        ("DK", "Danmark", "🇩🇰"),
        ("US", "United States", "🇺🇸")
    ]
    
    var body: some View {
        List {
            Section("Språk") {
                ForEach(languages, id: \.0) { code, name, flag in
                    HStack {
                        Text(flag)
                        Text(name)
                        Spacer()
                        if selectedLanguage == code {
                            Image(systemName: "checkmark")
                                .foregroundColor(AppColors.primary)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedLanguage = code
                    }
                }
            }
            
            Section("Region") {
                ForEach(regions, id: \.0) { code, name, flag in
                    HStack {
                        Text(flag)
                        Text(name)
                        Spacer()
                        if selectedRegion == code {
                            Image(systemName: "checkmark")
                                .foregroundColor(AppColors.primary)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedRegion = code
                    }
                }
            }
            
            Section {
                Text("Endringer trer i kraft ved neste app-oppstart")
                    .font(StyleGuide.Typography.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
        }
        .navigationTitle("Språk")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    SimpleSettingsView(authViewModel: SimpleAuthViewModel())
}
