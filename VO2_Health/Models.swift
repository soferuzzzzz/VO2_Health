import Foundation
import SwiftUI

// MARK: - Clean Models for VO2 App

// MARK: - User Model
struct User: Identifiable, Codable {
    var id = UUID()
    var username: String
    var email: String
    var currentVO2Max: Int
    var weight: Double
    var age: Int
    var gender: String
    var location: UserLocation // Add location information
}

// MARK: - User Location Model
struct UserLocation: Codable {
    let municipality: String // Kommune
    let county: String // Fylke
    let country: String // Land
    let coordinates: Coordinates? // Optional GPS coordinates
    
    init(municipality: String, county: String, country: String = "Norge", coordinates: Coordinates? = nil) {
        self.municipality = municipality
        self.county = county
        self.country = country
        self.coordinates = coordinates
    }
}

struct Coordinates: Codable {
    let latitude: Double
    let longitude: Double
}

// MARK: - Workout Models
struct WorkoutSession: Identifiable, Codable {
    var id = UUID()
    var userId: String? // Firebase user ID
    let type: WorkoutType
    let duration: Int // seconds
    let distance: Double // km
    let averageSpeed: Double // km/h
    let averageGradient: Double // %
    let vo2Max: Double
    let date: Date
    
    // Firestore compatibility
    enum CodingKeys: String, CodingKey {
        case id, userId, type, duration, distance, averageSpeed, averageGradient, vo2Max, date
    }
}

// MARK: - Test Results Model
struct TestResults: Identifiable, Codable {
    let id = UUID()
    let duration: TimeInterval
    let distance: Double
    let averageSpeed: Double
    let averageGradient: Double
    let vo2Max: Double
    let date: Date
    let testType: WorkoutType
    
    var formattedDuration: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var performanceLevel: String {
        switch vo2Max {
        case 0..<30: return "Nybegynner"
        case 30..<40: return "Grunnleggende"
        case 40..<50: return "God"
        case 50..<60: return "Veldig god"
        case 60..<70: return "Utmerket"
        default: return "Elite"
        }
    }
}

enum WorkoutType: String, CaseIterable, Codable {
    case running = "Løping"
    case walking = "Gang"
    case cycling = "Sykling"
    case sixMinuteTest = "6-minutter test"
}

// MARK: - Lab Test Models
struct LabTestSubmission: Identifiable, Codable {
    var id = UUID()
    let userId: String
    let username: String
    let testType: LabTestType
    let testDate: Date
    let vo2MaxValue: Double
    let testLocation: String
    let notes: String?
    let status: SubmissionStatus
    let submittedAt: Date
    let verifiedAt: Date?
    let verifiedBy: String?
    let pdfFileName: String
    let pdfData: Data
}

enum LabTestType: String, CaseIterable, Codable {
    case treadmill = "Løpeband"
    case cycle = "Sykkel"
    case rowing = "Rowing"
    case swimming = "Svømming"
    case other = "Annet"
    
    var displayName: String {
        switch self {
        case .treadmill: return "Løpeband"
        case .cycle: return "Sykkel"
        case .rowing: return "Rowing"
        case .swimming: return "Svømming"
        case .other: return "Annet"
        }
    }
}

enum SubmissionStatus: String, CaseIterable, Codable {
    case pending = "Venter på verifisering"
    case approved = "Godkjent"
    case rejected = "Avvist"
    case underReview = "Under gjennomgang"
    
    var displayName: String {
        switch self {
        case .pending: return "Venter på verifisering"
        case .approved: return "Godkjent"
        case .rejected: return "Avvist"
        case .underReview: return "Under gjennomgang"
        }
    }
    
    var color: Color {
        switch self {
        case .pending: return .orange
        case .approved: return .green
        case .rejected: return .red
        case .underReview: return .blue
        }
    }
}

// MARK: - Leaderboard Models
struct LeaderboardEntry: Identifiable, Codable {
    let id = UUID()
    let name: String
    let vo2max: Int
    let rank: Int
    let isCurrentUser: Bool
    let location: UserLocation? // Optional location for geographical leaderboards
}

// MARK: - Geographical Leaderboard Models
struct GeographicalLeaderboard: Identifiable, Codable {
    let id = UUID()
    let level: LeaderboardLevel
    let name: String
    let participants: Int
    let entries: [LeaderboardEntry]
    let lastUpdated: Date
}

enum LeaderboardLevel: String, CaseIterable, Codable {
    case local = "Lokalt"
    case regional = "Regionalt"
    case national = "Nasjonalt"
    
    var displayName: String {
        switch self {
        case .local: return "Lokalt (Kommune)"
        case .regional: return "Regionalt (Fylke)"
        case .national: return "Nasjonalt"
        }
    }
    
    var icon: String {
        switch self {
        case .local: return "house.fill"
        case .regional: return "map.fill"
        case .national: return "flag.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .local: return .green
        case .regional: return .blue
        case .national: return .red
        }
    }
}

// MARK: - Location Data Models
struct Municipality: Identifiable, Codable {
    let id = UUID()
    let name: String
    let county: String
    let population: Int
    let activeUsers: Int
}

struct County: Identifiable, Codable {
    let id = UUID()
    let name: String
    let municipalities: [String]
    let population: Int
    let activeUsers: Int
}

// MARK: - VO2 Calculation
struct VO2Formula {
    let speedMultiplier: Double
    let gradientMultiplier: Double
    let baseConstant: Double
    
    func calculate(speed: Double, gradient: Double) -> Double {
        return (speedMultiplier * speed) + (gradientMultiplier * speed * gradient) + baseConstant
    }
}

// MARK: - Profile Models
struct ProfileVO2Entry: Identifiable, Codable {
    let id = UUID()
    let month: String
    let value: Int
}

struct Post: Identifiable, Codable {
    let id = UUID()
    let title: String
    let content: String
    let date: Date
}

struct Trophy: Identifiable, Codable {
    let id = UUID()
    let title: String
    let description: String
    let requiredVO2: Int
    let icon: String
}

// MARK: - Notification Names
extension Notification.Name {
    static let vo2MaxUpdated = Notification.Name("vo2MaxUpdated")
    static let labTestSubmitted = Notification.Name("labTestSubmitted")
    static let labTestVerified = Notification.Name("labTestVerified")
}

// MARK: - Club Models
struct Club: Identifiable, Codable {
    let id = UUID()
    let name: String
    let description: String
    let members: Int
    let leaderboard: [LeaderboardEntry]
    let posts: [ClubPost]
}

struct ClubPost: Identifiable, Codable {
    let id = UUID()
    let title: String
    let content: String
    let author: String
    let date: Date
    let type: PostType
}

enum PostType: Codable {
    case testPlanning
    case general
    case event
    
    var icon: String {
        switch self {
        case .testPlanning:
            return "timer"
        case .general:
            return "message"
        case .event:
            return "calendar"
        }
    }
    
    var color: Color {
        switch self {
        case .testPlanning:
            return .blue
        case .general:
            return .green
        case .event:
            return .orange
        }
    }
}

// MARK: - Social Features Models

// MARK: - Friend System
struct Friend: Identifiable, Codable {
    let id = UUID()
    let userId: String // Current user ID
    let friendId: String // Friend's user ID
    let friendUsername: String
    let friendEmail: String
    let status: FriendshipStatus
    let requestedAt: Date
    let acceptedAt: Date?
    let currentVO2Max: Int?
}

enum FriendshipStatus: String, CaseIterable, Codable {
    case pending = "pending"
    case accepted = "accepted"
    case declined = "declined"
    case blocked = "blocked"
    
    var displayName: String {
        switch self {
        case .pending: return "Venter på svar"
        case .accepted: return "Venn"
        case .declined: return "Avslått"
        case .blocked: return "Blokkert"
        }
    }
    
    var color: Color {
        switch self {
        case .pending: return .orange
        case .accepted: return .green
        case .declined: return .red
        case .blocked: return .gray
        }
    }
}

// MARK: - Group Messaging
struct GroupMessage: Identifiable, Codable {
    let id = UUID()
    let groupId: String
    let senderId: String
    let senderUsername: String
    let content: String
    let timestamp: Date
    let messageType: MessageType
}

struct ChatGroup: Identifiable, Codable {
    let id = UUID()
    let name: String
    let description: String?
    let createdBy: String
    let createdAt: Date
    let members: [String] // User IDs
    let isPublic: Bool
    let category: GroupCategory
}

enum MessageType: String, CaseIterable, Codable {
    case text = "text"
    case vo2Update = "vo2_update"
    case workoutShare = "workout_share"
    case system = "system"
}

enum GroupCategory: String, CaseIterable, Codable {
    case general = "general"
    case training = "training"
    case local = "local"
    case challenges = "challenges"
    
    var displayName: String {
        switch self {
        case .general: return "Generell"
        case .training: return "Trening"
        case .local: return "Lokalt"
        case .challenges: return "Utfordringer"
        }
    }
    
    var icon: String {
        switch self {
        case .general: return "message"
        case .training: return "figure.run"
        case .local: return "location"
        case .challenges: return "trophy"
        }
    }
}

// MARK: - Social Posts
struct SocialPost: Identifiable, Codable {
    let id = UUID()
    let userId: String
    let username: String
    let content: String
    let postType: SocialPostType
    let timestamp: Date
    let likes: Int
    let comments: [PostComment]
    let workoutData: WorkoutSession? // Optional workout data
    let vo2MaxAchievement: Int? // Optional VO2 max achievement
}

struct PostComment: Identifiable, Codable {
    let id = UUID()
    let postId: String
    let userId: String
    let username: String
    let content: String
    let timestamp: Date
}

enum SocialPostType: String, CaseIterable, Codable {
    case general = "general"
    case workoutShare = "workout_share"
    case vo2Achievement = "vo2_achievement"
    case milestone = "milestone"
    case motivation = "motivation"
    
    var displayName: String {
        switch self {
        case .general: return "Generelt"
        case .workoutShare: return "Treningsøkt"
        case .vo2Achievement: return "VO2 prestasjon"
        case .milestone: return "Milepæl"
        case .motivation: return "Motivasjon"
        }
    }
    
    var icon: String {
        switch self {
        case .general: return "message"
        case .workoutShare: return "figure.run"
        case .vo2Achievement: return "heart.fill"
        case .milestone: return "flag.fill"
        case .motivation: return "flame.fill"
        }
    }
}

// MARK: - Push Notification Models
struct PushNotification: Identifiable, Codable {
    let id = UUID()
    let userId: String
    let title: String
    let body: String
    let notificationType: NotificationType
    let data: [String: String]? // Additional data
    let scheduledAt: Date?
    let sentAt: Date?
    let isRead: Bool
}

enum NotificationType: String, CaseIterable, Codable {
    case friendRequest = "friend_request"
    case vo2Achievement = "vo2_achievement"
    case workoutReminder = "workout_reminder"
    case leaderboardUpdate = "leaderboard_update"
    case groupMessage = "group_message"
    case biologicalAge = "biological_age"
    case motivational = "motivational"
    
    var title: String {
        switch self {
        case .friendRequest: return "Vennforespørsel"
        case .vo2Achievement: return "VO2 prestasjon"
        case .workoutReminder: return "Treningspåminnelse"
        case .leaderboardUpdate: return "Toppliste oppdatering"
        case .groupMessage: return "Gruppe melding"
        case .biologicalAge: return "Biologisk alder"
        case .motivational: return "Motivasjon"
        }
    }
}

// MARK: - Friend Models (duplicate removed - using the one above)

// MARK: - Celebrity Entry Model
struct CelebrityEntry: Identifiable, Codable {
    let id = UUID()
    let name: String
    let sport: String
    let vo2max: Int
    let rank: Int
}

// MARK: - Chart Data Models
struct ChartDataPoint: Identifiable, Codable {
    let id = UUID()
    let date: Date
    let value: Double
}

// MARK: - Conversation Model
struct Conversation: Identifiable, Codable {
    let id = UUID()
    let participant: String
    let lastMessage: String
    let timestamp: Date
    let unreadCount: Int
}


