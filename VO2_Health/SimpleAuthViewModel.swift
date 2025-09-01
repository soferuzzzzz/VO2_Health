import Foundation
import Firebase
import FirebaseAuth
import FirebaseFirestore
import FirebaseCrashlytics

// MARK: - Authentication Error Types
enum AuthError: LocalizedError {
    case networkError
    case invalidCredentials
    case userNotFound
    case emailAlreadyInUse
    case weakPassword
    case tooManyRequests
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .networkError:
            return "Nettverksfeil. Sjekk internettforbindelsen din."
        case .invalidCredentials:
            return "Ugyldig e-post eller passord."
        case .userNotFound:
            return "Bruker ikke funnet."
        case .emailAlreadyInUse:
            return "E-postadressen er allerede i bruk."
        case .weakPassword:
            return "Passordet er for svakt. Velg et sterkere passord."
        case .tooManyRequests:
            return "For mange forsøk. Prøv igjen senere."
        case .unknown(let message):
            return "En feil oppstod: \(message)"
        }
    }
}

class SimpleAuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isFirstTime = false
    @Published var currentUser: User?
    @Published var username: String = ""
    @Published var currentVO2Max: Double = 50.0
    @Published var workoutHistory: [WorkoutSession] = []
    @Published var weight: Double = 70.0
    
    private let auth = Auth.auth()
    private let db = Firestore.firestore()
    private let crashlytics = Crashlytics.crashlytics()
    
    init() {
        // Check if user is already signed in
        if let user = auth.currentUser {
            self.isAuthenticated = true
            print("✅ User already signed in: \(user.uid)")
            
            // Set user ID for Crashlytics
            crashlytics.setUserID(user.uid)
            
            // Load user data
            Task {
                await loadUserData(userId: user.uid)
            }
        } else {
            print("👤 No user currently signed in")
        }
    }
    
    // MARK: - Error Handling Helper
    private func handleError(_ error: Error, context: String) {
        let authError = mapFirebaseError(error)
        let errorMessage = authError.localizedDescription
        
        print("❌ \(context): \(error.localizedDescription)")
        
        // Log to Crashlytics
        crashlytics.record(error: error)
        crashlytics.setCustomValue(context, forKey: "error_context")
        
        // Update UI on main thread
        Task { @MainActor in
            self.errorMessage = errorMessage
        }
    }
    
    // MARK: - Firebase Error Mapping
    private func mapFirebaseError(_ error: Error) -> AuthError {
        if let authError = error as? AuthErrorCode {
            switch authError.code {
            case .networkError:
                return .networkError
            case .invalidEmail, .wrongPassword:
                return .invalidCredentials
            case .userNotFound:
                return .userNotFound
            case .emailAlreadyInUse:
                return .emailAlreadyInUse
            case .weakPassword:
                return .weakPassword
            case .tooManyRequests:
                return .tooManyRequests
            default:
                return .unknown(error.localizedDescription)
            }
        }
        return .unknown(error.localizedDescription)
    }
    
    // MARK: - Load User Data
    private func loadUserData(userId: String) async {
        do {
            let document = try await db.collection("users").document(userId).getDocument()
            
            guard document.exists, let data = document.data() else {
                throw NSError(domain: "UserDataError", code: 404, userInfo: [NSLocalizedDescriptionKey: "Brukerdata ikke funnet"])
            }
            
            await MainActor.run {
                self.username = data["username"] as? String ?? "Bruker"
                self.currentVO2Max = data["vo2Max"] as? Double ?? 50.0
                self.weight = data["weight"] as? Double ?? 70.0
                
                // Create currentUser object
                let userLocation = UserLocation(
                    municipality: data["municipality"] as? String ?? "Ukjent",
                    county: data["county"] as? String ?? "Ukjent"
                )
                
                self.currentUser = User(
                    username: self.username,
                    email: data["email"] as? String ?? "",
                    currentVO2Max: Int(self.currentVO2Max),
                    weight: self.weight,
                    age: data["age"] as? Int ?? 25,
                    gender: data["gender"] as? String ?? "Ukjent",
                    location: userLocation
                )
                
                print("✅ User data loaded: \(self.username), VO2: \(self.currentVO2Max), Weight: \(self.weight)")
            }
        } catch {
            handleError(error, context: "loadUserData")
        }
    }
    
    // MARK: - Update VO2 Max
    func updateVO2Max(_ newValue: Double) {
        guard newValue > 0 && newValue <= 100 else {
            handleError(NSError(domain: "ValidationError", code: 400, userInfo: [NSLocalizedDescriptionKey: "Ugyldig VO2 Max verdi"]), context: "updateVO2Max")
            return
        }
        
        self.currentVO2Max = newValue
        print("✅ VO2 Max updated to: \(newValue)")
        
        // Save to Firestore if user is authenticated
        guard let userId = auth.currentUser?.uid else {
            handleError(NSError(domain: "AuthError", code: 401, userInfo: [NSLocalizedDescriptionKey: "Bruker ikke autentisert"]), context: "updateVO2Max")
            return
        }
        
        Task {
            do {
                try await db.collection("users").document(userId).updateData([
                    "vo2Max": newValue,
                    "lastUpdated": Timestamp()
                ])
                print("✅ VO2 Max saved to Firestore")
            } catch {
                handleError(error, context: "updateVO2Max")
            }
        }
    }
    
    // MARK: - Update Weight
    func updateWeight(_ newValue: Double) {
        guard newValue > 0 && newValue <= 300 else {
            handleError(NSError(domain: "ValidationError", code: 400, userInfo: [NSLocalizedDescriptionKey: "Ugyldig vekt verdi"]), context: "updateWeight")
            return
        }
        
        self.weight = newValue
        print("✅ Weight updated to: \(newValue)")
        
        // Update currentUser object
        if var user = self.currentUser {
            user.weight = newValue
            self.currentUser = user
        }
        
        // Save to Firestore if user is authenticated
        guard let userId = auth.currentUser?.uid else {
            handleError(NSError(domain: "AuthError", code: 401, userInfo: [NSLocalizedDescriptionKey: "Bruker ikke autentisert"]), context: "updateWeight")
            return
        }
        
        Task {
            do {
                try await db.collection("users").document(userId).updateData([
                    "weight": newValue,
                    "lastUpdated": Timestamp()
                ])
                print("✅ Weight saved to Firestore")
            } catch {
                handleError(error, context: "updateWeight")
            }
        }
    }
    
    // MARK: - Add Workout Session
    func addWorkoutSession(_ workout: WorkoutSession) {
        // Limit workout history size
        if workoutHistory.count >= 100 { // Assuming maxWorkoutHistorySize was removed, using a placeholder
            workoutHistory.removeFirst()
        }
        
        self.workoutHistory.append(workout)
        print("✅ Workout session added: \(workout)")
        
        // Save to Firestore if user is authenticated
        guard let userId = auth.currentUser?.uid else {
            handleError(NSError(domain: "AuthError", code: 401, userInfo: [NSLocalizedDescriptionKey: "Bruker ikke autentisert - kan ikke lagre treningsøkt"]), context: "addWorkoutSession")
            return
        }
        
        Task {
            do {
                let workoutData: [String: Any] = [
                    "id": workout.id.uuidString,
                    "userId": userId, // Ensure userId is included
                    "date": Timestamp(date: workout.date), // Convert Date to Timestamp
                    "distance": workout.distance,
                    "duration": workout.duration,
                    "averageSpeed": workout.averageSpeed,
                    "averageGradient": workout.averageGradient,
                    "vo2Max": workout.vo2Max,
                    "type": workout.type.rawValue,
                    "createdAt": Timestamp()
                ]
                
                try await db.collection("users").document(userId).collection("workouts").addDocument(data: workoutData)
                print("✅ Workout saved to Firestore")
                
                // Update user's current VO2 Max if this is a new record
                if workout.vo2Max > self.currentVO2Max {
                    await updateVO2Max(workout.vo2Max)
                }
                
            } catch {
                handleError(error, context: "addWorkoutSession")
            }
        }
    }
    
    // MARK: - Clear Error
    func clearError() {
        errorMessage = nil
    }
    
    // MARK: - Performance Monitoring
    var workoutHistorySize: String {
        return "\(workoutHistory.count) workouts"
    }
    
    // MARK: - Simple Sign Up
    func simpleSignUp(email: String, password: String, username: String) async {
        // Input validation
        guard !email.isEmpty, !password.isEmpty, !username.isEmpty else {
            handleError(NSError(domain: "ValidationError", code: 400, userInfo: [NSLocalizedDescriptionKey: "Alle felt må fylles ut"]), context: "simpleSignUp")
            return
        }
        
        guard password.count >= 6 else {
            handleError(NSError(domain: "ValidationError", code: 400, userInfo: [NSLocalizedDescriptionKey: "Passord må være minst 6 tegn"]), context: "simpleSignUp")
            return
        }
        
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            print("🚀 Starting simple sign up...")
            
            // Create Firebase user
            let result = try await auth.createUser(withEmail: email, password: password)
            print("✅ Firebase user created: \(result.user.uid)")
            
            // Set user ID for Crashlytics
            crashlytics.setUserID(result.user.uid)
            
            // Create simple user document
            let userData: [String: Any] = [
                "username": username,
                "email": email,
                "createdAt": Timestamp(),
                "vo2Max": 50,
                "weight": 70.0,
                "municipality": "Ukjent",
                "county": "Ukjent",
                "age": 25,
                "gender": "Ukjent"
            ]
            
            try await db.collection("users").document(result.user.uid).setData(userData)
            print("✅ User data saved to Firestore")
            
            // Update local state
            await MainActor.run {
                self.username = username
                self.currentVO2Max = 50.0
                self.weight = 70.0
                
                // Create currentUser object
                let userLocation = UserLocation(
                    municipality: "Ukjent",
                    county: "Ukjent"
                )
                
                self.currentUser = User(
                    username: username,
                    email: email,
                    currentVO2Max: 50,
                    weight: 70.0,
                    age: 25,
                    gender: "Ukjent",
                    location: userLocation
                )
                
                self.isAuthenticated = true
                self.isLoading = false
                print("🎉 User successfully signed up and logged in!")
            }
            
        } catch {
            handleError(error, context: "simpleSignUp")
            await MainActor.run {
                self.isLoading = false
            }
        }
    }
    
    // MARK: - Simple Sign In
    func simpleSignIn(email: String, password: String) async {
        // Input validation
        guard !email.isEmpty, !password.isEmpty else {
            handleError(NSError(domain: "ValidationError", code: 400, userInfo: [NSLocalizedDescriptionKey: "E-post og passord må fylles ut"]), context: "simpleSignIn")
            return
        }
        
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            print("🔑 Starting simple sign in...")
            
            let result = try await auth.signIn(withEmail: email, password: password)
            print("✅ User signed in: \(result.user.uid)")
            
            // Set user ID for Crashlytics
            crashlytics.setUserID(result.user.uid)
            
            // Load user data
            await loadUserData(userId: result.user.uid)
            
            await MainActor.run {
                self.isAuthenticated = true
                self.isLoading = false
                print("🎉 User successfully signed in!")
            }
            
        } catch {
            handleError(error, context: "simpleSignIn")
            await MainActor.run {
                self.isLoading = false
            }
        }
    }
    
    // MARK: - Sign Out
    func signOut() {
        do {
            try auth.signOut()
            
            // Clear Crashlytics user ID
            crashlytics.setUserID(nil)
            
            // Reset local state
            self.isAuthenticated = false
            self.currentUser = nil
            self.username = ""
            self.currentVO2Max = 50.0
            self.weight = 70.0
            self.workoutHistory = []
            self.errorMessage = nil
            
            print("👋 User signed out")
        } catch {
            handleError(error, context: "signOut")
        }
    }
    
    // MARK: - Reset Password
    func resetPassword(email: String) async {
        // Input validation
        guard !email.isEmpty else {
            handleError(NSError(domain: "ValidationError", code: 400, userInfo: [NSLocalizedDescriptionKey: "E-post må fylles ut"]), context: "resetPassword")
            return
        }
        
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            try await auth.sendPasswordReset(withEmail: email)
            print("✅ Password reset email sent")
            
            await MainActor.run {
                self.isLoading = false
                // Show success message
                self.errorMessage = "Tilbakestillings-e-post sendt til \(email)"
            }
        } catch {
            handleError(error, context: "resetPassword")
            await MainActor.run {
                self.isLoading = false
            }
        }
    }
}
