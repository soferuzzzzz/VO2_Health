import SwiftUI
import Firebase
import FirebaseMessaging
import FirebaseAuth
import FirebaseFirestore
import UserNotifications

// MARK: - Push Notification Manager
@MainActor
class NotificationManager: NSObject, ObservableObject {
    @Published var hasPermission = false
    @Published var fcmToken: String?
    @Published var notifications: [PushNotification] = []
    
    private let db = Firestore.firestore()
    
    override init() {
        super.init()
        setupNotifications()
    }
    
    // MARK: - Setup
    private func setupNotifications() {
        UNUserNotificationCenter.current().delegate = self
        Messaging.messaging().delegate = self
        
        requestPermission()
        getFCMToken()
    }
    
    // MARK: - Permission Request
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                self.hasPermission = granted
                print("📱 Notification permission: \(granted)")
                
                if granted {
                    UIApplication.shared.registerForRemoteNotifications()
                }
            }
        }
    }
    
    // MARK: - FCM Token
    private func getFCMToken() {
        Messaging.messaging().token { token, error in
            if let error = error {
                print("❌ Error fetching FCM token: \(error)")
            } else if let token = token {
                DispatchQueue.main.async {
                    self.fcmToken = token
                    print("🔑 FCM token: \(token)")
                    self.saveFCMTokenToFirestore(token)
                }
            }
        }
    }
    
    private func saveFCMTokenToFirestore(_ token: String) {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        Task {
            do {
                try await db.collection("users").document(userId).updateData([
                    "fcmToken": token,
                    "lastTokenUpdate": Timestamp()
                ])
                print("✅ FCM token saved to Firestore")
            } catch {
                print("❌ Error saving FCM token: \(error)")
            }
        }
    }
    
    // MARK: - Send Push Notifications
    func sendVO2AchievementNotification(newVO2Max: Int, userId: String) {
        let notification = PushNotification(
            userId: userId,
            title: "🎉 Ny VO2 max rekord!",
            body: "Gratulerer! Du har nådd \(newVO2Max) i VO2 max. Det er en fantastisk prestasjon!",
            notificationType: .vo2Achievement,
            data: ["vo2Max": "\(newVO2Max)"],
            scheduledAt: nil,
            sentAt: Date(),
            isRead: false
        )
        
        scheduleLocalNotification(notification)
        saveNotificationToFirestore(notification)
    }
    
    func sendMotivationalNotification() {
        let motivationalMessages = [
            "🏃‍♀️ Tid for 6-minutter test! Din kondisjon venter på deg!",
            "💪 Du har ikke logget aktivitet på 3 dager. Kom igjen!",
            "🎯 Ny toppliste-champion i Oslo! Se hvem som har tatt føringen!",
            "🔥 Din biologiske alder kan være yngre enn du tror! Test nå!",
            "⭐ Gratulerer med ny personlig rekord denne uken!",
            "🏆 Du er 2 poeng unna neste nivå på leaderboard!"
        ]
        
        let randomMessage = motivationalMessages.randomElement() ?? motivationalMessages[0]
        
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        let notification = PushNotification(
            userId: userId,
            title: "VO2 Health",
            body: randomMessage,
            notificationType: .motivational,
            data: nil,
            scheduledAt: nil,
            sentAt: Date(),
            isRead: false
        )
        
        scheduleLocalNotification(notification)
        saveNotificationToFirestore(notification)
    }
    
    func sendFriendRequestNotification(fromUser: String, toUserId: String) {
        let notification = PushNotification(
            userId: toUserId,
            title: "👥 Ny vennforespørsel",
            body: "\(fromUser) vil være venn med deg på VO2 Health!",
            notificationType: .friendRequest,
            data: ["fromUser": fromUser],
            scheduledAt: nil,
            sentAt: Date(),
            isRead: false
        )
        
        scheduleLocalNotification(notification)
        saveNotificationToFirestore(notification)
    }
    
    func sendBiologicalAgeNotification(biologicalAge: Int, chronologicalAge: Int) {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        let difference = chronologicalAge - biologicalAge
        let message: String
        
        if difference > 0 {
            message = "🧬 Fantastisk! Din biologiske alder er \(biologicalAge) - hele \(difference) år yngre enn din faktiske alder!"
        } else if difference < 0 {
            message = "🧬 Din biologiske alder er \(biologicalAge). Du har rom for forbedring!"
        } else {
            message = "🧬 Din biologiske alder matcher din faktiske alder på \(biologicalAge) år."
        }
        
        let notification = PushNotification(
            userId: userId,
            title: "Biologisk Alder Beregnet",
            body: message,
            notificationType: .biologicalAge,
            data: ["biologicalAge": "\(biologicalAge)", "chronologicalAge": "\(chronologicalAge)"],
            scheduledAt: nil,
            sentAt: Date(),
            isRead: false
        )
        
        scheduleLocalNotification(notification)
        saveNotificationToFirestore(notification)
    }
    
    // MARK: - Local Notifications
    private func scheduleLocalNotification(_ notification: PushNotification) {
        let content = UNMutableNotificationContent()
        content.title = notification.title
        content.body = notification.body
        content.sound = .default
        content.badge = 1
        
        // Add custom data
        if let data = notification.data {
            content.userInfo = data
        }
        content.userInfo["notificationId"] = notification.id.uuidString
        content.userInfo["notificationType"] = notification.notificationType.rawValue
        
        let request = UNNotificationRequest(
            identifier: notification.id.uuidString,
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ Error scheduling notification: \(error)")
            } else {
                print("✅ Notification scheduled: \(notification.title)")
            }
        }
    }
    
    // MARK: - Firestore Operations
    private func saveNotificationToFirestore(_ notification: PushNotification) {
        Task {
            do {
                try await db.collection("notifications").addDocument(from: notification)
                print("✅ Notification saved to Firestore")
            } catch {
                print("❌ Error saving notification: \(error)")
            }
        }
    }
    
    func loadUserNotifications() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        Task {
            do {
                let snapshot = try await db.collection("notifications")
                    .whereField("userId", isEqualTo: userId)
                    .order(by: "sentAt", descending: true)
                    .limit(to: 50)
                    .getDocuments()
                
                let notifications = try snapshot.documents.compactMap { document in
                    try document.data(as: PushNotification.self)
                }
                
                DispatchQueue.main.async {
                    self.notifications = notifications
                }
                
                print("✅ Loaded \(notifications.count) notifications")
            } catch {
                print("❌ Error loading notifications: \(error)")
            }
        }
    }
    
    // MARK: - Biological Age Calculation
    func calculateBiologicalAge(vo2Max: Int, age: Int, gender: String) -> Int {
        // Simplified biological age calculation based on VO2 max
        // These are approximate values based on fitness standards
        
        let genderFactor = gender.lowercased() == "male" ? 1.0 : 0.9
        let adjustedVO2 = Double(vo2Max) * genderFactor
        
        // Age-based VO2 max standards (approximate)
        let expectedVO2ForAge: Double
        
        switch age {
        case 20...29:
            expectedVO2ForAge = gender.lowercased() == "male" ? 44.0 : 38.0
        case 30...39:
            expectedVO2ForAge = gender.lowercased() == "male" ? 41.0 : 35.0
        case 40...49:
            expectedVO2ForAge = gender.lowercased() == "male" ? 38.0 : 32.0
        case 50...59:
            expectedVO2ForAge = gender.lowercased() == "male" ? 35.0 : 29.0
        case 60...69:
            expectedVO2ForAge = gender.lowercased() == "male" ? 32.0 : 26.0
        default:
            expectedVO2ForAge = gender.lowercased() == "male" ? 30.0 : 24.0
        }
        
        // Calculate biological age based on VO2 max performance
        let vo2Ratio = adjustedVO2 / expectedVO2ForAge
        let ageDifference = (1.0 - vo2Ratio) * 10.0 // Rough estimate
        
        let biologicalAge = max(18, age + Int(ageDifference))
        
        return biologicalAge
    }
    
    // MARK: - Schedule Recurring Notifications
    func scheduleRecurringMotivationalNotifications() {
        // Clear existing scheduled notifications
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        
        // Schedule daily motivational notification
        let content = UNMutableNotificationContent()
        content.title = "VO2 Health"
        content.body = "🏃‍♀️ Din daglige dose motivasjon venter! Sjekk inn for å se fremgang."
        content.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.hour = 19 // 7 PM
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "daily_motivation", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ Error scheduling daily motivation: \(error)")
            } else {
                print("✅ Daily motivational notifications scheduled")
            }
        }
    }
}

// MARK: - UNUserNotificationCenterDelegate
extension NotificationManager: UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // Show notification even when app is in foreground
        completionHandler([.banner, .sound, .badge])
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        
        // Handle notification tap
        if let notificationId = userInfo["notificationId"] as? String,
           let notificationType = userInfo["notificationType"] as? String {
            handleNotificationTap(id: notificationId, type: notificationType, userInfo: userInfo)
        }
        
        completionHandler()
    }
    
    private func handleNotificationTap(id: String, type: String, userInfo: [AnyHashable: Any]) {
        print("📱 Notification tapped: \(type)")
        
        // Mark notification as read
        markNotificationAsRead(id: id)
        
        // Handle different notification types
        switch type {
        case "friend_request":
            // Navigate to friends view
            print("Navigate to friends view")
        case "vo2_achievement":
            // Navigate to profile view
            print("Navigate to profile view")
        case "leaderboard_update":
            // Navigate to leaderboard view
            print("Navigate to leaderboard view")
        default:
            print("Unknown notification type: \(type)")
        }
    }
    
    private func markNotificationAsRead(id: String) {
        Task {
            do {
                let snapshot = try await db.collection("notifications")
                    .whereField("id", isEqualTo: id)
                    .getDocuments()
                
                for document in snapshot.documents {
                    try await document.reference.updateData(["isRead": true])
                }
                
                print("✅ Notification marked as read")
            } catch {
                print("❌ Error marking notification as read: \(error)")
            }
        }
    }
}

// MARK: - MessagingDelegate
extension NotificationManager: MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        guard let fcmToken = fcmToken else { return }
        
        DispatchQueue.main.async {
            self.fcmToken = fcmToken
            print("🔄 FCM token refreshed: \(fcmToken)")
            self.saveFCMTokenToFirestore(fcmToken)
        }
    }
}
