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
                    
                    // Active Test Panel
                    if isTestActive {
                        ActiveTestPanelView(
                            testDuration: testDuration,
                            currentDistance: currentDistance,
                            onStopTest: stopTest
                        )
                    }
                    
                    Spacer()
                    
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
            weight: weight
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
            weight: authViewModel.weight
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
            return
        }
        
        print("🔐 User authenticated: \(userId)")
        
        do {
            // 1. Upload PDF to Firebase Storage
            let storage = Storage.storage()
            let storageRef = storage.reference()
            let pdfRef = storageRef.child("lab-tests/\(userId)/\(UUID().uuidString)_\(fileName)")
            
            let metadata = StorageMetadata()
            metadata.contentType = "application/pdf"
            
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
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "doc.text.fill")
                    .font(.title2)
                    .foregroundColor(.green)
                Text("Last opp Lab Test")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
            }
            
            Text("Last opp PDF fra din lab test for verifisert VO₂ maks")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.leading)
            
            if let _ = selectedPDF, let selectedPDFName = selectedPDFName {
                // PDF Preview
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: "doc.text.fill")
                            .foregroundColor(.blue)
                        Text(selectedPDFName)
                            .font(.subheadline)
                            .bold()
                        Spacer()
                        Button("Fjern") {
                            self.selectedPDF = nil
                            self.selectedPDFName = nil
                        }
                        .font(.caption)
                        .foregroundColor(.red)
                    }
                    
                    Button("Forhåndsvis PDF") {
                        showingPDFPreview = true
                    }
                    .buttonStyle(.bordered)
                    .font(.caption)
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
            }
            
            Button(action: {
                showingDocumentPicker = true
            }) {
                HStack {
                    Image(systemName: "doc.badge.plus")
                    Text(selectedPDF == nil ? "Velg PDF" : "Endre PDF")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.green)
                .cornerRadius(12)
            }
            
            if selectedPDF != nil {
                Button("Last opp Lab Test") {
                    onUpload()
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.appPrimary)
                .cornerRadius(12)
            }
        }
        .padding()
        .background(Color(.tertiarySystemBackground))
        .cornerRadius(16)
    }
}

// MARK: - Test Results Model
struct TestResults {
    let duration: TimeInterval
    let distance: Double
    let averageSpeed: Double
    let averageGradient: Double
    let vo2Max: Double
    let weight: Double
}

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
                        .foregroundColor(.appPrimary)
                    
                    Text("ml/kg/min")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.appPrimary.opacity(0.1))
                .cornerRadius(16)
                
                // Test Details
                VStack(spacing: 16) {
                    TrackDetailRow(title: "Test Tid", value: timeString(from: results.duration))
                    TrackDetailRow(title: "Distanse", value: String(format: "%.2f km", results.distance))
                    TrackDetailRow(title: "Gjennomsnittlig Hastighet", value: String(format: "%.1f km/h", results.averageSpeed))
                    TrackDetailRow(title: "Gjennomsnittlig Stigning", value: String(format: "%.1f%%", results.averageGradient))
                    TrackDetailRow(title: "Din Vekt", value: String(format: "%.1f kg", results.weight))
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
