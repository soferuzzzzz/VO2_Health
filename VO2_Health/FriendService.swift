import Foundation
import Firebase
import FirebaseFirestore
import FirebaseAuth

// MARK: - Friend Service for Firebase Operations
class FriendService: ObservableObject {
    private let db = Firestore.firestore()
    
    // MARK: - Send Friend Request
    func sendFriendRequest(to userId: String, username: String, email: String) async throws {
        guard let currentUserId = Auth.auth().currentUser?.uid else {
            throw FriendError.userNotAuthenticated
        }
        
        let friendRequest = Friend(
            userId: currentUserId,
            friendId: userId,
            friendUsername: username,
            friendEmail: email,
            status: .pending,
            requestedAt: Date(),
            acceptedAt: nil,
            currentVO2Max: nil
        )
        
        // Add to current user's friends collection
        try await db.collection("users")
            .document(currentUserId)
            .collection("friends")
            .document(userId)
            .setData([
                "id": UUID().uuidString,
                "userId": friendRequest.userId,
                "friendId": friendRequest.friendId,
                "friendUsername": friendRequest.friendUsername,
                "friendEmail": friendRequest.friendEmail,
                "status": friendRequest.status.rawValue,
                "requestedAt": friendRequest.requestedAt,
                "acceptedAt": friendRequest.acceptedAt,
                "currentVO2Max": friendRequest.currentVO2Max
            ])
        
        // Add to friend's pending requests
        try await db.collection("users")
            .document(userId)
            .collection("friendRequests")
            .document(currentUserId)
            .setData([
                "id": UUID().uuidString,
                "userId": currentUserId,
                "friendId": userId,
                "friendUsername": Auth.auth().currentUser?.displayName ?? "Ukjent",
                "friendEmail": Auth.auth().currentUser?.email ?? "",
                "status": friendRequest.status.rawValue,
                "requestedAt": friendRequest.requestedAt,
                "acceptedAt": friendRequest.acceptedAt,
                "currentVO2Max": nil
            ])
    }
    
    // MARK: - Accept Friend Request
    func acceptFriendRequest(from userId: String) async throws {
        guard let currentUserId = Auth.auth().currentUser?.uid else {
            throw FriendError.userNotAuthenticated
        }
        
        let batch = db.batch()
        
        // Update status in current user's friend requests
        let requestRef = db.collection("users")
            .document(currentUserId)
            .collection("friendRequests")
            .document(userId)
        
        batch.updateData([
            "status": FriendshipStatus.accepted.rawValue,
            "acceptedAt": Date()
        ], forDocument: requestRef)
        
        // Move to friends collection
        let friendRef = db.collection("users")
            .document(currentUserId)
            .collection("friends")
            .document(userId)
        
        let requestDoc = try await requestRef.getDocument()
        let requestData = requestDoc.data() ?? [:]
        
        batch.setData(requestData, forDocument: friendRef)
        batch.updateData([
            "status": FriendshipStatus.accepted.rawValue,
            "acceptedAt": Date()
        ], forDocument: friendRef)
        
        // Update friend's friends collection
        let friendFriendRef = db.collection("users")
            .document(userId)
            .collection("friends")
            .document(currentUserId)
        
        batch.updateData([
            "status": FriendshipStatus.accepted.rawValue,
            "acceptedAt": Date()
        ], forDocument: friendFriendRef)
        
        // Delete from friend requests
        batch.deleteDocument(requestRef)
        
        try await batch.commit()
    }
    
    // MARK: - Decline Friend Request
    func declineFriendRequest(from userId: String) async throws {
        guard let currentUserId = Auth.auth().currentUser?.uid else {
            throw FriendError.userNotAuthenticated
        }
        
        let batch = db.batch()
        
        // Update status to declined
        let requestRef = db.collection("users")
            .document(currentUserId)
            .collection("friendRequests")
            .document(userId)
        
        batch.updateData([
            "status": FriendshipStatus.declined.rawValue
        ], forDocument: requestRef)
        
        // Update friend's friends collection
        let friendRef = db.collection("users")
            .document(userId)
            .collection("friends")
            .document(currentUserId)
        
        batch.updateData([
            "status": FriendshipStatus.declined.rawValue
        ], forDocument: friendRef)
        
        try await batch.commit()
    }
    
    // MARK: - Remove Friend
    func removeFriend(userId: String) async throws {
        guard let currentUserId = Auth.auth().currentUser?.uid else {
            throw FriendError.userNotAuthenticated
        }
        
        let batch = db.batch()
        
        // Remove from current user's friends
        let currentUserFriendRef = db.collection("users")
            .document(currentUserId)
            .collection("friends")
            .document(userId)
        
        batch.deleteDocument(currentUserFriendRef)
        
        // Remove from friend's friends
        let friendRef = db.collection("users")
            .document(userId)
            .collection("friends")
            .document(currentUserId)
        
        batch.deleteDocument(friendRef)
        
        try await batch.commit()
    }
    
    // MARK: - Get Friend Requests
    func getFriendRequests() async throws -> [Friend] {
        guard let currentUserId = Auth.auth().currentUser?.uid else {
            throw FriendError.userNotAuthenticated
        }
        
        let snapshot = try await db.collection("users")
            .document(currentUserId)
            .collection("friendRequests")
            .whereField("status", isEqualTo: FriendshipStatus.pending.rawValue)
            .getDocuments()
        
        return snapshot.documents.compactMap { document in
            let data = document.data()
            return Friend(
                userId: data["userId"] as? String ?? "",
                friendId: data["friendId"] as? String ?? "",
                friendUsername: data["friendUsername"] as? String ?? "",
                friendEmail: data["friendEmail"] as? String ?? "",
                status: FriendshipStatus(rawValue: data["status"] as? String ?? "") ?? .pending,
                requestedAt: (data["requestedAt"] as? Timestamp)?.dateValue() ?? Date(),
                acceptedAt: (data["acceptedAt"] as? Timestamp)?.dateValue(),
                currentVO2Max: data["currentVO2Max"] as? Int
            )
        }
    }
    
    // MARK: - Get Friends
    func getFriends() async throws -> [Friend] {
        guard let currentUserId = Auth.auth().currentUser?.uid else {
            throw FriendError.userNotAuthenticated
        }
        
        let snapshot = try await db.collection("users")
            .document(currentUserId)
            .collection("friends")
            .whereField("status", isEqualTo: FriendshipStatus.accepted.rawValue)
            .getDocuments()
        
        return snapshot.documents.compactMap { document in
            let data = document.data()
            return Friend(
                userId: data["userId"] as? String ?? "",
                friendId: data["friendId"] as? String ?? "",
                friendUsername: data["friendUsername"] as? String ?? "",
                friendEmail: data["friendEmail"] as? String ?? "",
                status: FriendshipStatus(rawValue: data["status"] as? String ?? "") ?? .accepted,
                requestedAt: (data["requestedAt"] as? Timestamp)?.dateValue() ?? Date(),
                acceptedAt: (data["acceptedAt"] as? Timestamp)?.dateValue(),
                currentVO2Max: data["currentVO2Max"] as? Int
            )
        }
    }
    
    // MARK: - Search Users
    func searchUsers(query: String) async throws -> [User] {
        guard let currentUserId = Auth.auth().currentUser?.uid else {
            throw FriendError.userNotAuthenticated
        }
        
        let snapshot = try await db.collection("users")
            .whereField("username", isGreaterThanOrEqualTo: query)
            .whereField("username", isLessThan: query + "z")
            .limit(to: 20)
            .getDocuments()
        
        var users: [User] = []
        
        for document in snapshot.documents {
            let data = document.data()
            let userId = document.documentID
            
            // Skip current user
            if userId == currentUserId { continue }
            
            let user = User(
                id: UUID(uuidString: userId) ?? UUID(),
                username: data["username"] as? String ?? "",
                email: data["email"] as? String ?? "",
                currentVO2Max: data["currentVO2Max"] as? Int ?? 0,
                weight: data["weight"] as? Double ?? 0.0,
                age: data["age"] as? Int ?? 25,
                gender: data["gender"] as? String ?? "Ikke spesifisert",
                location: UserLocation(
                    municipality: data["municipality"] as? String ?? "Ukjent",
                    county: data["county"] as? String ?? "Ukjent"
                )
            )
            
            users.append(user)
        }
        
        return users
    }
}

// MARK: - Friend Errors
enum FriendError: LocalizedError {
    case userNotAuthenticated
    case friendNotFound
    case requestAlreadySent
    case invalidOperation
    
    var errorDescription: String? {
        switch self {
        case .userNotAuthenticated:
            return "Du må være logget inn for å utføre denne handlingen"
        case .friendNotFound:
            return "Venn ikke funnet"
        case .requestAlreadySent:
            return "Venneforespørsel allerede sendt"
        case .invalidOperation:
            return "Ugyldig operasjon"
        }
    }
}
