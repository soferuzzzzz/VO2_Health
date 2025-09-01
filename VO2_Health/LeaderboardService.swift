import Foundation
import Firebase
import FirebaseFirestore
import FirebaseAuth
import FirebaseCrashlytics

// MARK: - Leaderboard Error Types
enum LeaderboardError: LocalizedError {
    case networkError
    case dataNotFound
    case invalidData
    case permissionDenied
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .networkError:
            return "Nettverksfeil. Sjekk internettforbindelsen din."
        case .dataNotFound:
            return "Data ikke funnet."
        case .invalidData:
            return "Ugyldig data mottatt."
        case .permissionDenied:
            return "Ingen tilgang til data."
        case .unknown(let message):
            return "En feil oppstod: \(message)"
        }
    }
}

// MARK: - Leaderboard Service for Firebase Operations
class LeaderboardService: ObservableObject {
    private let db = Firestore.firestore()
    private let crashlytics = Crashlytics.crashlytics()
    
    // MARK: - Error Handling Helper
    private func handleError(_ error: Error, context: String) {
        let leaderboardError = mapFirebaseError(error)
        let errorMessage = leaderboardError.localizedDescription
        
        print("❌ \(context): \(error.localizedDescription)")
        
        // Log to Crashlytics
        crashlytics.record(error: error)
        crashlytics.setCustomValue(context, forKey: "error_context")
    }
    
    // MARK: - Firebase Error Mapping
    private func mapFirebaseError(_ error: Error) -> LeaderboardError {
        if let firestoreError = error as? FirestoreErrorCode {
            switch firestoreError.code {
            case .unavailable:
                return .networkError
            case .permissionDenied:
                return .permissionDenied
            case .notFound:
                return .dataNotFound
            case .invalidArgument:
                return .invalidData
            default:
                return .unknown(error.localizedDescription)
            }
        }
        return .unknown(error.localizedDescription)
    }
    
    // MARK: - Load Friends Leaderboard
    func loadFriendsLeaderboard(userId: String) async -> [Friend] {
        guard !userId.isEmpty else {
            handleError(NSError(domain: "ValidationError", code: 400, userInfo: [NSLocalizedDescriptionKey: "Ugyldig bruker-ID"]), context: "loadFriendsLeaderboard")
            return []
        }
        
        do {
            // Get user's friends
            let friendsSnapshot = try await db.collection("users")
                .document(userId)
                .collection("friends")
                .whereField("status", isEqualTo: "accepted")
                .getDocuments()
            
            var friends: [Friend] = []
            
            for document in friendsSnapshot.documents {
                let data = document.data()
                
                // Get friend's user data
                guard let friendId = data["friendId"] as? String else {
                    print("⚠️ Missing friendId in document: \(document.documentID)")
                    continue
                }
                
                let friendUserDoc = try await db.collection("users").document(friendId).getDocument()
                
                guard friendUserDoc.exists, let friendData = friendUserDoc.data() else {
                    print("⚠️ Friend user document not found: \(friendId)")
                    continue
                }
                
                let friend = Friend(
                    userId: userId,
                    friendId: friendId,
                    friendUsername: friendData["username"] as? String ?? "Ukjent",
                    friendEmail: friendData["email"] as? String ?? "",
                    status: .accepted,
                    requestedAt: (data["requestedAt"] as? Timestamp)?.dateValue() ?? Date(),
                    acceptedAt: (data["acceptedAt"] as? Timestamp)?.dateValue(),
                    currentVO2Max: friendData["vo2Max"] as? Int ?? 50
                )
                friends.append(friend)
            }
            
            // Sort by VO2 max (highest first)
            friends.sort { $0.currentVO2Max ?? 0 > $1.currentVO2Max ?? 0 }
            
            print("✅ Loaded \(friends.count) friends for leaderboard")
            return friends
            
        } catch {
            handleError(error, context: "loadFriendsLeaderboard")
            return []
        }
    }
    
    // MARK: - Load Global Leaderboard
    func loadGlobalLeaderboard() async -> [LeaderboardEntry] {
        do {
            // Get top users by VO2 max
            let usersSnapshot = try await db.collection("users")
                .order(by: "vo2Max", descending: true)
                .limit(to: 50)
                .getDocuments()
            
            var entries: [LeaderboardEntry] = []
            var rank = 1
            
            for document in usersSnapshot.documents {
                let data = document.data()
                
                let entry = LeaderboardEntry(
                    name: data["username"] as? String ?? "Ukjent",
                    vo2max: data["vo2Max"] as? Int ?? 50,
                    rank: rank,
                    isCurrentUser: document.documentID == Auth.auth().currentUser?.uid,
                    location: UserLocation(
                        municipality: data["municipality"] as? String ?? "Ukjent",
                        county: data["county"] as? String ?? "Ukjent"
                    )
                )
                entries.append(entry)
                rank += 1
            }
            
            return entries
            
        } catch {
            print("❌ Error loading global leaderboard: \(error.localizedDescription)")
            return []
        }
    }
    
    // MARK: - Load Regional Leaderboard
    func loadRegionalLeaderboard(county: String) async -> [LeaderboardEntry] {
        do {
            // Get users from specific county
            let usersSnapshot = try await db.collection("users")
                .whereField("county", isEqualTo: county)
                .order(by: "vo2Max", descending: true)
                .limit(to: 25)
                .getDocuments()
            
            var entries: [LeaderboardEntry] = []
            var rank = 1
            
            for document in usersSnapshot.documents {
                let data = document.data()
                
                let entry = LeaderboardEntry(
                    name: data["username"] as? String ?? "Ukjent",
                    vo2max: data["vo2Max"] as? Int ?? 50,
                    rank: rank,
                    isCurrentUser: document.documentID == Auth.auth().currentUser?.uid,
                    location: UserLocation(
                        municipality: data["municipality"] as? String ?? "Ukjent",
                        county: data["county"] as? String ?? "Ukjent"
                    )
                )
                entries.append(entry)
                rank += 1
            }
            
            return entries
            
        } catch {
            print("❌ Error loading regional leaderboard: \(error.localizedDescription)")
            return []
        }
    }
    
    // MARK: - Load Local Leaderboard
    func loadLocalLeaderboard(municipality: String) async -> [LeaderboardEntry] {
        do {
            // Get users from specific municipality
            let usersSnapshot = try await db.collection("users")
                .whereField("municipality", isEqualTo: municipality)
                .order(by: "vo2Max", descending: true)
                .limit(to: 25)
                .getDocuments()
            
            var entries: [LeaderboardEntry] = []
            var rank = 1
            
            for document in usersSnapshot.documents {
                let data = document.data()
                
                let entry = LeaderboardEntry(
                    name: data["username"] as? String ?? "Ukjent",
                    vo2max: data["vo2Max"] as? Int ?? 50,
                    rank: rank,
                    isCurrentUser: document.documentID == Auth.auth().currentUser?.uid,
                    location: UserLocation(
                        municipality: data["municipality"] as? String ?? "Ukjent",
                        county: data["county"] as? String ?? "Ukjent"
                    )
                )
                entries.append(entry)
                rank += 1
            }
            
            return entries
            
        } catch {
            print("❌ Error loading local leaderboard: \(error.localizedDescription)")
            return []
        }
    }
    
    // MARK: - Add Friend
    func addFriend(userId: String, friendEmail: String) async -> Bool {
        do {
            // Find user by email
            let usersSnapshot = try await db.collection("users")
                .whereField("email", isEqualTo: friendEmail)
                .limit(to: 1)
                .getDocuments()
            
            guard let friendDoc = usersSnapshot.documents.first else {
                print("❌ Friend not found with email: \(friendEmail)")
                return false
            }
            
            let friendId = friendDoc.documentID
            
            // Check if already friends
            let existingFriendDoc = try await db.collection("users")
                .document(userId)
                .collection("friends")
                .document(friendId)
                .getDocument()
            
            if existingFriendDoc.exists {
                print("❌ Already friends or request pending")
                return false
            }
            
            // Add friend request
            try await db.collection("users")
                .document(userId)
                .collection("friends")
                .document(friendId)
                .setData([
                    "friendId": friendId,
                    "status": "pending",
                    "requestedAt": Timestamp()
                ])
            
            // Add reverse friend request
            try await db.collection("users")
                .document(friendId)
                .collection("friends")
                .document(userId)
                .setData([
                    "friendId": userId,
                    "status": "pending",
                    "requestedAt": Timestamp()
                ])
            
            print("✅ Friend request sent to: \(friendEmail)")
            return true
            
        } catch {
            print("❌ Error adding friend: \(error.localizedDescription)")
            return false
        }
    }
    
    // MARK: - Accept Friend Request
    func acceptFriendRequest(userId: String, friendId: String) async -> Bool {
        do {
            // Update both users' friend status
            try await db.collection("users")
                .document(userId)
                .collection("friends")
                .document(friendId)
                .updateData([
                    "status": "accepted",
                    "acceptedAt": Timestamp()
                ])
            
            try await db.collection("users")
                .document(friendId)
                .collection("friends")
                .document(userId)
                .updateData([
                    "status": "accepted",
                    "acceptedAt": Timestamp()
                ])
            
            print("✅ Friend request accepted")
            return true
            
        } catch {
            print("❌ Error accepting friend request: \(error.localizedDescription)")
            return false
        }
    }
    
    // MARK: - Decline Friend Request
    func declineFriendRequest(userId: String, friendId: String) async -> Bool {
        do {
            // Remove friend requests from both users
            try await db.collection("users")
                .document(userId)
                .collection("friends")
                .document(friendId)
                .delete()
            
            try await db.collection("users")
                .document(friendId)
                .collection("friends")
                .document(userId)
                .delete()
            
            print("✅ Friend request declined")
            return true
            
        } catch {
            print("❌ Error declining friend request: \(error.localizedDescription)")
            return false
        }
    }
    
    // MARK: - Get Pending Friend Requests
    func getPendingFriendRequests(userId: String) async -> [Friend] {
        do {
            let friendsSnapshot = try await db.collection("users")
                .document(userId)
                .collection("friends")
                .whereField("status", isEqualTo: "pending")
                .getDocuments()
            
            var pendingFriends: [Friend] = []
            
            for document in friendsSnapshot.documents {
                let data = document.data()
                
                // Get friend's user data
                if let friendId = data["friendId"] as? String {
                    let friendUserDoc = try await db.collection("users").document(friendId).getDocument()
                    let friendData = friendUserDoc.data() ?? [:]
                    
                    let friend = Friend(
                        userId: userId,
                        friendId: friendId,
                        friendUsername: friendData["username"] as? String ?? "Ukjent",
                        friendEmail: friendData["email"] as? String ?? "",
                        status: .pending,
                        requestedAt: (data["requestedAt"] as? Timestamp)?.dateValue() ?? Date(),
                        acceptedAt: nil,
                        currentVO2Max: friendData["vo2Max"] as? Int ?? 50
                    )
                    pendingFriends.append(friend)
                }
            }
            
            return pendingFriends
            
        } catch {
            print("❌ Error loading pending friend requests: \(error.localizedDescription)")
            return []
        }
    }
}
