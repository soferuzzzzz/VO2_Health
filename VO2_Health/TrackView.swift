import SwiftUI
import CoreLocation
import Firebase
import FirebaseAuth
import FirebaseStorage
import FirebaseFirestore

// MARK: - Clean Track View - 6-Minute Test Focus
struct TrackView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    @StateObject private var locationManager = SimpleLocationManager()
    
    // MARK: - Test States
    @State private var isTestActive = false
    @State private var testStartTime: Date?
    @State private var testDuration: TimeInterval = 0
    @State private var currentDistance: Double = 0.0
    @State private var currentSpeed: Double = 0.0
    @State private var currentGradient: Double = 0.0
    
    // MARK: - Test Results
    @State private var testResults: TestResults?
    @State private var showingResults = false
    
    // MARK: - Lab Test Upload
    @State private var showingLabTestUpload = false
    @State private var selectedPDF: Data?
    @State private var selectedPDFName: String?
    @State private var showingDocumentPicker = false
    @State private var showingPDFPreview = false
    
    // MARK: - Manual Input
    @State private var manualDistance: Double = 1.0
    @State private var manualGradient: Double = 2.0
    @State private var showingManualInput = false
    
    // MARK: - Timer Management (Fixed)
    @State private var timer: Timer?
    @State private var isCountingDown = false
    @State private var countdownNumber: Int = 3
    @State private var countdownTimer: Timer?
    
    // MARK: - Performance Optimization
    private let locationUpdateInterval: TimeInterval = 2.0
    private var lastLocationUpdate = Date()
    
    // MARK: - Initializer
    init(authViewModel: SimpleAuthViewModel) {
        self.authViewModel = authViewModel
    }
    
    var body: some View {
        Group {
            if isTestActive {
                // Fullscreen Test Experience
                FullscreenTestView(
                    testDuration: testDuration,
                    currentDistance: currentDistance,
                    currentSpeed: currentSpeed,
                    currentGradient: currentGradient,
                    onStopTest: stopTest
                )
            } else {
                // Normal Track View
                NavigationView {
                    ScrollView {
                        VStack(spacing: 20) {
                            // Header
                            TrackHeaderView()
                            
                            // Main Test Card
                            MainTestCardView(
                                isTestActive: $isTestActive,
                                manualDistance: $manualDistance,
                                manualGradient: $manualGradient,
                                onStartTest: startCountdown,
                                onSubmitManual: submitManualTest
                            )
                            
                            // Lab Test Upload Section
                            LabTestUploadSectionView(
                                selectedPDF: $selectedPDF,
                                selectedPDFName: $selectedPDFName,
                                showingDocumentPicker: $showingDocumentPicker,
                                showingPDFPreview: $showingPDFPreview,
                                onUpload: uploadLabTest
                            )
                            
                            Spacer(minLength: 100)
                        }
                        .padding(.horizontal)
                    }
                }
                .navigationTitle("VO₂ Test")
                .navigationBarTitleDisplayMode(.inline)
            }
        }
        .sheet(isPresented: $showingResults) {
            if let results = testResults {
                TestResultsView(results: results, auth: authViewModel)
            }
        }
        .sheet(isPresented: $showingDocumentPicker) {
            DocumentPicker(selectedPDF: $selectedPDF, selectedPDFName: $selectedPDFName)
        }
        .sheet(isPresented: $showingPDFPreview) {
            if let selectedPDF = selectedPDF {
                PDFPreviewView(pdfData: selectedPDF, fileName: selectedPDFName ?? "PDF")
            }
        }
        .onAppear {
            locationManager.requestLocationPermission()
        }
        .onDisappear {
            // Clean up timers when view disappears
            cleanupTimers()
        }
        .overlay(
            // Countdown overlay
            Group {
                if isCountingDown {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                    Text("\(countdownNumber)")
                        .font(.system(size: 120, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .padding(40)
                        .background(
                            Circle()
                                .fill(Color.black.opacity(0.6))
                        )
                }
            }
        )
    }
    
    // MARK: - Timer Management (Fixed)
    private func cleanupTimers() {
        timer?.invalidate()
        timer = nil
        countdownTimer?.invalidate()
        countdownTimer = nil
    }
    
    // MARK: - Countdown Methods
    func startCountdown() {
        guard !isTestActive else { 
            print("🚫 Test already active, cannot start countdown")
            return 
        }
        
        print("🔢 Starting countdown...")
        
        // Clean up existing timer first
        cleanupTimers()
        
        isCountingDown = true
        countdownNumber = 3
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            Task { @MainActor in
                print("🔢 Countdown: \(countdownNumber)")
                if countdownNumber > 1 {
                    countdownNumber -= 1
                } else {
                    print("🚀 Countdown finished, starting test...")
                    countdownTimer?.invalidate()
                    countdownTimer = nil
                    isCountingDown = false
                    startTest()
                }
            }
        }
    }
    
    // MARK: - Test Control Methods
    func startTest() {
        print("📍 Starting test...")
        print("📍 Location enabled: \(locationManager.isLocationEnabled)")
        print("📍 Authorization status: \(locationManager.authorizationStatus.rawValue)")
        
        guard locationManager.isLocationEnabled else { 
            print("❌ Location not enabled, cannot start test")
            locationManager.requestLocationPermission()
            return 
        }
        
        print("✅ Location enabled, starting test...")
        
        // Clean up existing timer first
        cleanupTimers()
        
        isTestActive = true
        testStartTime = Date()
        testDuration = 0
        currentDistance = 0.0
        currentSpeed = 0.0
        currentGradient = 0.0
        
        print("✅ Test started successfully")
        
        // Start timer for test updates
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            Task { @MainActor in
                testDuration += 1
                
                // Update live stats
                currentDistance = locationManager.totalDistance / 1000.0 // Convert to km
                currentSpeed = locationManager.currentSpeed * 3.6 // Convert m/s to km/h
                currentGradient = locationManager.averageGradient
                
                // Log every 10 seconds
                if Int(testDuration) % 10 == 0 {
                    print("⏱️ Test progress: \(Int(testDuration))s, Distance: \(String(format: "%.2f", currentDistance))km")
                }
                
                // Auto-stop at 6 minutes
                if testDuration >= 360 {
                    print("⏰ 6 minutes reached, stopping test")
                    stopTest()
                }
            }
        }
        
        // Start location tracking
        locationManager.startLocationUpdates()
        print("📍 Location updates started")
    }
    
    func stopTest() {
        isTestActive = false
        
        // Clean up timers properly
        cleanupTimers()
        
        // Stop location tracking
        locationManager.stopLocationUpdates()
        
        // Calculate results
        calculateTestResults()
        
        // Success haptic feedback
        StyleGuide.Haptics.success()
        
        // Show results
        showingResults = true
    }
    
    func calculateTestResults() {
        let averageSpeed = locationManager.averageSpeed * 3.6 // Convert m/s to km/h
        let averageGradient = locationManager.averageGradient
        let weight = authViewModel.weight
        
        // Calculate VO₂ max using the formula
        let vo2Max = calculateVO2Max(speed: averageSpeed, gradient: averageGradient)
        
        testResults = TestResults(
            duration: testDuration,
            distance: currentDistance,
            averageSpeed: averageSpeed,
            averageGradient: averageGradient,
            vo2Max: vo2Max,
            date: Date(),
            testType: .sixMinuteTest
        )
    }
    
    func calculateVO2Max(speed: Double, gradient: Double) -> Double {
        // Convert speed from km/h to m/min
        let speedInMetersPerMinute = speed * 1000.0 / 60.0
        
        // Convert gradient from percentage to decimal (e.g., 5% = 0.05)
        let gradientDecimal = gradient / 100.0
        
        // Apply the correct formula: VO₂ = 0.2 × speed + 0.9 × speed × grade + 3.5
        // speed in m/min, grade in decimal
        let vo2Max = (0.2 * speedInMetersPerMinute) + (0.9 * speedInMetersPerMinute * gradientDecimal) + 3.5
        return vo2Max
    }
    
    func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    // MARK: - Manual Test Submission
    func submitManualTest() {
        let speed = (manualDistance / 6.0) * 60 // km/h
        let vo2Max = calculateVO2Max(speed: speed, gradient: manualGradient)
        
        // Create test results
        let results = TestResults(
            duration: 6.0 * 60, // 6 minutes in seconds
            distance: manualDistance,
            averageSpeed: speed,
            averageGradient: manualGradient,
            vo2Max: vo2Max,
            date: Date(),
            testType: .sixMinuteTest
        )
        
        testResults = results
        showingResults = true
        
        // Update user's VO2 max
        authViewModel.updateVO2Max(vo2Max)
        
        // Add to workout history
        let workout = WorkoutSession(
            type: .sixMinuteTest,
            duration: Int(6.0 * 60), // Convert to Int
            distance: manualDistance,
            averageSpeed: speed,
            averageGradient: manualGradient,
            vo2Max: vo2Max,
            date: Date()
        )
        authViewModel.addWorkoutSession(workout)
    }
    
    // MARK: - Firebase Lab Test Upload
    private func uploadLabTest() {
        guard let selectedPDF = selectedPDF, let selectedPDFName = selectedPDFName else { return }
        
        Task {
            await uploadLabTestToFirebase(pdfData: selectedPDF, fileName: selectedPDFName)
        }
    }
    
    private func uploadLabTestToFirebase(pdfData: Data, fileName: String) async {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("❌ No authenticated user for Storage upload")
            await MainActor.run {
                // Show error to user
                print("❌ Du må være logget inn for å laste opp PDF")
            }
            return
        }
        
        print("🔐 User authenticated: \(userId)")
        print("📄 Starting PDF upload: \(fileName) (\(pdfData.count) bytes)")
        
        do {
            // 1. Upload PDF to Firebase Storage
            let storage = Storage.storage()
            let storageRef = storage.reference()
            let pdfRef = storageRef.child("lab-tests/\(userId)/\(UUID().uuidString)_\(fileName)")
            
            let metadata = StorageMetadata()
            metadata.contentType = "application/pdf"
            metadata.customMetadata = [
                "uploadedAt": ISO8601DateFormatter().string(from: Date()),
                "fileName": fileName,
                "fileSize": "\(pdfData.count)"
            ]
            
            print("📤 Uploading to Firebase Storage...")
            let _ = try await pdfRef.putDataAsync(pdfData, metadata: metadata)
            
            // 2. Get download URL
            let downloadURL = try await pdfRef.downloadURL()
            print("✅ PDF uploaded successfully. URL: \(downloadURL)")
            
            // 3. Create lab test submission document
            let submission = LabTestSubmission(
                userId: userId,
                username: authViewModel.username,
                testType: .treadmill,
                testDate: Date(),
                vo2MaxValue: Double(authViewModel.currentVO2Max),
                testLocation: "Ukjent",
                notes: nil,
                status: .pending,
                submittedAt: Date(),
                verifiedAt: nil,
                verifiedBy: nil,
                pdfFileName: fileName,
                pdfData: Data() // Don't store data in Firestore
            )
            
            // 4. Save submission to Firestore
            var submissionData = try JSONSerialization.jsonObject(with: JSONEncoder().encode(submission)) as! [String: Any]
            submissionData["pdfUrl"] = downloadURL.absoluteString
            submissionData.removeValue(forKey: "pdfData")
            
            let db = Firestore.firestore()
            let _ = try await db.collection("labTests").addDocument(data: submissionData)
            
            print("✅ Lab test submission saved to Firestore")
            
            // 5. Update UI on main thread
            await MainActor.run {
                showingLabTestUpload = false
                self.selectedPDF = nil
                self.selectedPDFName = nil
                print("✅ Lab test uploaded successfully: \(fileName)")
            }
            
        } catch {
            print("❌ Error uploading lab test: \(error)")
            await MainActor.run {
                // Show error to user
                print("❌ Feil ved opplasting av PDF: \(error.localizedDescription)")
            }
        }
    }
}

// MARK: - Track Header View
struct TrackHeaderView: View {
    var body: some View {
        VStack(spacing: 8) {
            Text("6-minutter test 🔥")
                .font(.largeTitle)
                .bold()
        }
        .padding(.top)
    }
}

// MARK: - Main Test Card View
struct MainTestCardView: View {
    @Binding var isTestActive: Bool
    @Binding var manualDistance: Double
    @Binding var manualGradient: Double
    let onStartTest: () -> Void
    let onSubmitManual: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "timer")
                    .font(.title2)
                    .foregroundColor(.appPrimary)
                Text("6-Minutt Test")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
            }
            
            Text("Test din kondisjon med standardisert 6-minutters test")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.leading)
            
            // Instructions
            VStack(alignment: .leading, spacing: 8) {
                Text("• Løp i 6 minutter med jevn stigning")
                Text("• Hold så jevn hastighet som mulig")
                Text("• Appen beregner din VO₂ maks basert på:")
                Text("  - Gjennomsnittlig hastighet")
                Text("  - Gjennomsnittlig stigning")
                Text("  - Standardisert formel")
            }
            .font(.caption)
            .foregroundColor(.secondary)
            .padding()
            .background(Color(.quaternarySystemFill))
            .cornerRadius(8)
            
            // Start Test Button
            Button(action: onStartTest) {
                HStack {
                    Image(systemName: "play.fill")
                    Text("Start 6-Minutt Test")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.appPrimary)
                .cornerRadius(12)
            }
            .disabled(isTestActive)
            
            // Manual Input Section
            VStack(spacing: 12) {
                HStack {
                    Text("Manuell Test")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    Spacer()
                }
                
                HStack {
                    VStack(alignment: .leading) {
                        Text("Distanse (km)")
                            .font(.caption)
                        TextField("Distanse", value: $manualDistance, format: .number)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.decimalPad)
                    }
                    
                    VStack(alignment: .leading) {
                        Text("Stigning (%)")
                            .font(.caption)
                        TextField("Stigning", value: $manualGradient, format: .number)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.decimalPad)
                    }
                }
                
                // Preview calculations
                VStack(spacing: 8) {
                    HStack {
                        Text("Beregnet Hastighet")
                            .font(.subheadline)
                            .bold()
                        Spacer()
                        Text(String(format: "%.2f km/t", (manualDistance / 6.0) * 60))
                            .font(.subheadline)
                            .foregroundColor(.appAccent)
                    }
                    
                    HStack {
                        Text("Hastighet i m/min")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(String(format: "%.0f m/min", ((manualDistance / 6.0) * 60) * 1000.0 / 60.0))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Stigning i desimal")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(String(format: "%.3f", manualGradient / 100.0))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .background(Color(.quaternarySystemFill))
                .cornerRadius(8)
                
                // Manual Test Button
                Button(action: onSubmitManual) {
                    HStack {
                        Image(systemName: "paperplane.fill")
                        Text("Send inn Manuell Test")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.appAccent)
                    .cornerRadius(12)
                }
            }
        }
        .padding()
        .background(Color(.tertiarySystemBackground))
        .cornerRadius(16)
    }
}

// MARK: - Active Test Panel View
struct ActiveTestPanelView: View {
    let testDuration: TimeInterval
    let currentDistance: Double
    let onStopTest: () -> Void
    
    func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "timer.circle.fill")
                    .foregroundColor(.blue)
                Text("Test pågår")
                    .font(.headline)
                    .bold()
                Spacer()
            }
            
            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text(timeString(from: testDuration))
                        .font(.system(size: 32, weight: .bold, design: .monospaced))
                        .foregroundColor(.blue)
                    Text("Tid")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                VStack(spacing: 4) {
                    Text(String(format: "%.2f km", currentDistance))
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.green)
                    Text("Distanse")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Button(action: onStopTest) {
                HStack {
                    Image(systemName: "stop.fill")
                    Text("Stopp Test")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.red)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
}

// MARK: - Lab Test Upload Section View
struct LabTestUploadSectionView: View {
    @Binding var selectedPDF: Data?
    @Binding var selectedPDFName: String?
    @Binding var showingDocumentPicker: Bool
    @Binding var showingPDFPreview: Bool
    let onUpload: () -> Void
    
    var body: some View {
        StyleGuide.Card {
            VStack(spacing: StyleGuide.Spacing.md) {
                VStack(alignment: .leading, spacing: StyleGuide.Spacing.xs) {
                    Text("Last opp Lab Test")
                        .font(StyleGuide.Typography.title2)
                        .foregroundColor(AppColors.primaryText)
                        .fontWeight(.bold)
                    
                    Text("Last opp PDF fra din lab test for verifisert VO₂ maks")
                        .font(StyleGuide.Typography.subheadline)
                        .foregroundColor(AppColors.secondaryText)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                if let _ = selectedPDF, let selectedPDFName = selectedPDFName {
                    // PDF Preview
                    VStack(spacing: StyleGuide.Spacing.sm) {
                        HStack {
                            Image(systemName: "doc.text.fill")
                                .foregroundColor(AppColors.primary)
                            Text(selectedPDFName)
                                .font(StyleGuide.Typography.subheadline)
                                .foregroundColor(AppColors.primaryText)
                                .bold()
                            Spacer()
                            Button("Fjern") {
                                self.selectedPDF = nil
                                self.selectedPDFName = nil
                            }
                            .font(StyleGuide.Typography.caption)
                            .foregroundColor(AppColors.error)
                        }
                        
                        StyleGuide.SecondaryButton(
                            title: "Forhåndsvis PDF",
                            action: { showingPDFPreview = true }
                        )
                    }
                    .padding(StyleGuide.Spacing.md)
                    .background(AppColors.primary.opacity(0.1))
                    .cornerRadius(StyleGuide.CornerRadius.medium)
                }
                
                StyleGuide.SecondaryButton(
                    title: selectedPDF == nil ? "Velg PDF" : "Endre PDF",
                    action: { showingDocumentPicker = true }
                )
                
                if selectedPDF != nil {
                    StyleGuide.PrimaryButton(
                        title: "Last opp Lab Test",
                        action: onUpload
                    )
                }
            }
        }
    }
}

// MARK: - Test Results Model (using the one from Models.swift)

// MARK: - Test Results View
struct TestResultsView: View {
    let results: TestResults
    let auth: SimpleAuthViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.appSuccess)
                    
                    Text("Test Fullført!")
                        .font(.title)
                        .bold()
                    
                    Text("Din nye VO₂ maks er beregnet")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                // VO₂ Max Result
                VStack(spacing: 12) {
                    Text("DIN VO₂ MAKS")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Text("\(Int(round(results.vo2Max)))")
                        .font(.system(size: 72, weight: .bold, design: .rounded))
                        .foregroundColor(AppColors.primary)
                    
                    Text("ml/kg/min")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(AppColors.primary.opacity(0.1))
                .cornerRadius(16)
                
                // Test Details
                VStack(spacing: 16) {
                    TrackDetailRow(title: "Test Tid", value: timeString(from: results.duration))
                    TrackDetailRow(title: "Distanse", value: String(format: "%.2f km", results.distance))
                    TrackDetailRow(title: "Gjennomsnittlig Hastighet", value: String(format: "%.1f km/h", results.averageSpeed))
                    TrackDetailRow(title: "Gjennomsnittlig Stigning", value: String(format: "%.1f%%", results.averageGradient))
                    TrackDetailRow(title: "Test Type", value: results.testType.rawValue)
                }
                .padding()
                .background(Color(.tertiarySystemBackground))
                .cornerRadius(16)
                
                // Save Button
                Button("Lagre som OFFISIEL VO₂ Maks") {
                    auth.updateVO2Max(results.vo2Max)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .font(.headline)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Test Resultater")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Lukk") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// MARK: - Fullscreen Test View
struct FullscreenTestView: View {
    let testDuration: TimeInterval
    let currentDistance: Double
    let currentSpeed: Double
    let currentGradient: Double
    let onStopTest: () -> Void
    
    @State private var pulseAnimation = false
    
    func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [AppColors.primary.opacity(0.1), AppColors.accent.opacity(0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top status bar
                HStack {
                    Text("6-MINUTTER TEST")
                        .font(StyleGuide.Typography.title3)
                        .foregroundColor(AppColors.primaryText)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    // GPS indicator
                    HStack(spacing: 4) {
                        Circle()
                            .fill(AppColors.success)
                            .frame(width: 8, height: 8)
                            .scaleEffect(pulseAnimation ? 1.2 : 1.0)
                            .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: pulseAnimation)
                        
                        Text("GPS")
                            .font(StyleGuide.Typography.caption)
                            .foregroundColor(AppColors.secondaryText)
                    }
                }
                .padding(.horizontal, StyleGuide.Spacing.lg)
                .padding(.top, StyleGuide.Spacing.md)
                
                Spacer()
                
                // Main timer display
                VStack(spacing: StyleGuide.Spacing.sm) {
                    Text(timeString(from: testDuration))
                        .font(.system(size: 80, weight: .bold, design: .monospaced))
                        .foregroundColor(AppColors.primary)
                        .fontWeight(.black)
                    
                    Text("TID")
                        .font(StyleGuide.Typography.caption)
                        .foregroundColor(AppColors.secondaryText)
                        .textCase(.uppercase)
                        .tracking(2)
                }
                
                Spacer()
                
                // Live stats grid
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: StyleGuide.Spacing.lg) {
                    // Distance
                    VStack(spacing: StyleGuide.Spacing.sm) {
                        Text(String(format: "%.2f", currentDistance))
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(AppColors.success)
                        
                        Text("KM")
                            .font(StyleGuide.Typography.caption)
                            .foregroundColor(AppColors.secondaryText)
                            .textCase(.uppercase)
                            .tracking(1)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(StyleGuide.Spacing.lg)
                    .background(
                        RoundedRectangle(cornerRadius: StyleGuide.CornerRadius.large)
                            .fill(AppColors.secondaryBackground)
                            .shadow(color: AppColors.primary.opacity(0.1), radius: 8, x: 0, y: 4)
                    )
                    
                    // Speed
                    VStack(spacing: StyleGuide.Spacing.sm) {
                        Text(String(format: "%.1f", currentSpeed))
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(AppColors.accent)
                        
                        Text("KM/T")
                            .font(StyleGuide.Typography.caption)
                            .foregroundColor(AppColors.secondaryText)
                            .textCase(.uppercase)
                            .tracking(1)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(StyleGuide.Spacing.lg)
                    .background(
                        RoundedRectangle(cornerRadius: StyleGuide.CornerRadius.large)
                            .fill(AppColors.secondaryBackground)
                            .shadow(color: AppColors.primary.opacity(0.1), radius: 8, x: 0, y: 4)
                    )
                    
                    // Gradient
                    VStack(spacing: StyleGuide.Spacing.sm) {
                        Text(String(format: "%.1f", currentGradient))
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(AppColors.blue)
                        
                        Text("STIGNING %")
                            .font(StyleGuide.Typography.caption)
                            .foregroundColor(AppColors.secondaryText)
                            .textCase(.uppercase)
                            .tracking(1)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(StyleGuide.Spacing.lg)
                    .background(
                        RoundedRectangle(cornerRadius: StyleGuide.CornerRadius.large)
                            .fill(AppColors.secondaryBackground)
                            .shadow(color: AppColors.primary.opacity(0.1), radius: 8, x: 0, y: 4)
                    )
                    
                    // Progress indicator
                    VStack(spacing: StyleGuide.Spacing.sm) {
                        let progress = min(testDuration / (6 * 60), 1.0)
                        Text(String(format: "%.0f", progress * 100))
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(AppColors.primary)
                        
                        Text("PROGRESS %")
                            .font(StyleGuide.Typography.caption)
                            .foregroundColor(AppColors.secondaryText)
                            .textCase(.uppercase)
                            .tracking(1)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(StyleGuide.Spacing.lg)
                    .background(
                        RoundedRectangle(cornerRadius: StyleGuide.CornerRadius.large)
                            .fill(AppColors.secondaryBackground)
                            .shadow(color: AppColors.primary.opacity(0.1), radius: 8, x: 0, y: 4)
                    )
                }
                .padding(.horizontal, StyleGuide.Spacing.lg)
                
                Spacer()
                
                // Stop button
                StyleGuide.PrimaryButton(
                    title: "STOPP TEST",
                    action: onStopTest
                )
                .padding(.horizontal, StyleGuide.Spacing.xl)
                .padding(.bottom, StyleGuide.Spacing.xl)
            }
        }
        .onAppear {
            pulseAnimation = true
        }
        .onDisappear {
            pulseAnimation = false
        }
    }
}

// MARK: - Track Detail Row View
struct TrackDetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .bold()
        }
    }
}
