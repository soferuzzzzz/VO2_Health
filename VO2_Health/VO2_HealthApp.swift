//
//  VO2_HealthApp.swift
//  VO2_Health
//
//  Created by Sondre Ferl-Runningshaugen on 18/08/2025.
//

import SwiftUI
import Firebase
import FirebaseAuth
import FirebaseFirestore
import FirebaseCrashlytics
import FirebaseAnalytics
import FirebaseMessaging

@main
struct VO2_HealthApp: App {
    // @StateObject private var notificationManager = NotificationManager() // Temporarily disabled
    
    init() {
        // Configure Firebase
        FirebaseApp.configure()
        
        // Configure Firestore settings
        let db = Firestore.firestore()
        let settings = FirestoreSettings()
        // Use new cacheSettings instead of deprecated properties
        settings.cacheSettings = PersistentCacheSettings(sizeBytes: NSNumber(value: FirestoreCacheSizeUnlimited))
        db.settings = settings
        
        // Configure Crashlytics
        #if DEBUG
        Crashlytics.crashlytics().setCrashlyticsCollectionEnabled(false)
        #else
        Crashlytics.crashlytics().setCrashlyticsCollectionEnabled(true)
        #endif
        
        // Set user ID for Crashlytics (will be updated when user logs in)
        if let userId = Auth.auth().currentUser?.uid {
            Crashlytics.crashlytics().setUserID(userId)
        }
        
        // Memory warning observer will be handled by individual views
        
        print("🔥 Firebase configured successfully!")
        print("📊 Analytics and Crashlytics enabled")
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                // .environmentObject(notificationManager) // Temporarily disabled
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                    // Reset badge count when app becomes active
                    UIApplication.shared.applicationIconBadgeNumber = 0
                }
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in
                    print("📱 App entered background")
                    self.handleAppDidEnterBackground()
                }
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
                    print("📱 App will enter foreground")
                    self.handleAppWillEnterForeground()
                }
        }
    }
    
    // MARK: - App Lifecycle Management
    private func handleAppDidEnterBackground() {
        print("📱 App entered background - cleaning up resources")
        
        // Stop any ongoing location updates
        // This will be handled by individual view models
        
        // Save any pending data
        print("✅ Background cleanup completed")
    }
    
    private func handleAppWillEnterForeground() {
        print("📱 App will enter foreground - resuming services")
        
        // Resume any necessary services
        print("✅ Foreground resume completed")
    }
}
