import Foundation
import Firebase
import FirebaseAuth
import FirebaseFirestore

class SimpleAuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var currentUser: User?
    @Published var username: String = ""
    @Published var currentVO2Max: Double = 50.0
    @Published var workoutHistory: [WorkoutSession] = []
    @Published var weight: Double = 70.0
    
    private let auth = Auth.auth()
    private let db = Firestore.firestore()
    
    init() {
        // Check if user is already signed in
        if let user = auth.currentUser {
            self.isAuthenticated = true
            print("✅ User already signed in: \(user.uid)")
            // Load user data
            Task {
                await loadUserData(userId: user.uid)
            }
        } else {
            print("👤 No user currently signed in")
        }
    }
    
    // MARK: - Load User Data
    private func loadUserData(userId: String) async {
        do {
            let document = try await db.collection("users").document(userId).getDocument()
            if let data = document.data() {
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
            }
        } catch {
            print("❌ Error loading user data: \(error.localizedDescription)")
            await MainActor.run {
                self.errorMessage = "Kunne ikke laste brukerdata: \(error.localizedDescription)"
            }
        }
    }
    
    // MARK: - Update VO2 Max
    func updateVO2Max(_ newValue: Double) {
        self.currentVO2Max = newValue
        print("✅ VO2 Max updated to: \(newValue)")
        
        // Save to Firestore if user is authenticated
        if let userId = auth.currentUser?.uid {
            Task {
                do {
                    try await db.collection("users").document(userId).updateData([
                        "vo2Max": newValue,
                        "lastUpdated": Timestamp()
                    ])
                    print("✅ VO2 Max saved to Firestore")
                } catch {
                    print("❌ Error saving VO2 Max to Firestore: \(error.localizedDescription)")
                    await MainActor.run {
                        self.errorMessage = "Kunne ikke lagre VO2 Max: \(error.localizedDescription)"
                    }
                }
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
        if let userId = auth.currentUser?.uid {
            Task {
                do {
                    let workoutData: [String: Any] = [
                        "id": workout.id.uuidString,
                        "date": workout.date,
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
                } catch {
                    print("❌ Error saving workout to Firestore: \(error.localizedDescription)")
                    await MainActor.run {
                        self.errorMessage = "Kunne ikke lagre treningsøkt: \(error.localizedDescription)"
                    }
                }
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
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            print("🚀 Starting simple sign up...")
            
            // Create Firebase user
            let result = try await auth.createUser(withEmail: email, password: password)
            print("✅ Firebase user created: \(result.user.uid)")
            
            // Create simple user document
            let userData: [String: Any] = [
                "username": username,
                "email": email,
                "createdAt": Date(),
                "vo2Max": 50,
                "weight": 70.0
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
            print("❌ Sign up error: \(error.localizedDescription)")
            await MainActor.run {
                self.errorMessage = "Registrering feilet: \(error.localizedDescription)"
                self.isLoading = false
            }
        }
    }
    
    // MARK: - Simple Sign In
    func simpleSignIn(email: String, password: String) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            print("🔑 Starting simple sign in...")
            
            let result = try await auth.signIn(withEmail: email, password: password)
            print("✅ User signed in: \(result.user.uid)")
            
            // Load user data
            await loadUserData(userId: result.user.uid)
            
            await MainActor.run {
                self.isAuthenticated = true
                self.isLoading = false
                print("🎉 User successfully signed in!")
            }
            
        } catch {
            print("❌ Sign in error: \(error.localizedDescription)")
            await MainActor.run {
                self.errorMessage = "Innlogging feilet: \(error.localizedDescription)"
                self.isLoading = false
            }
        }
    }
    
    // MARK: - Sign Out
    func signOut() {
        do {
            try auth.signOut()
            self.isAuthenticated = false
            self.currentUser = nil
            self.username = ""
            self.currentVO2Max = 50.0
            self.weight = 70.0
            self.workoutHistory = []
            print("👋 User signed out")
        } catch {
            print("❌ Sign out error: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Reset Password
    func resetPassword(email: String) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            try await auth.sendPasswordReset(withEmail: email)
            print("✅ Password reset email sent")
            await MainActor.run {
                self.isLoading = false
            }
        } catch {
            print("❌ Password reset error: \(error.localizedDescription)")
            await MainActor.run {
                self.errorMessage = "Kunne ikke sende tilbakestillings-e-post: \(error.localizedDescription)"
                self.isLoading = false
            }
        }
    }
}
