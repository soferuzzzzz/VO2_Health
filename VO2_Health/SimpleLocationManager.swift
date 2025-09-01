import Foundation
import CoreLocation
import SwiftUI

// MARK: - Enhanced Location Manager for GPS Tracking
class SimpleLocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    
    @Published var isLocationEnabled = false
    @Published var currentLocation: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var locationError: String?
    
    // GPS tracking properties
    @Published var currentSpeed: Double = 0.0 // m/s
    @Published var currentDistance: Double = 0.0 // meters
    @Published var totalDistance: Double = 0.0 // meters
    @Published var averageSpeed: Double = 0.0 // m/s
    @Published var averageGradient: Double = 0.0 // percentage (calculated average)
    @Published var currentGradient: Double = 0.0 // percentage (current)
    
    private var previousLocation: CLLocation?
    private var locationHistory: [CLLocation] = []
    
    override init() {
        super.init()
        setupLocationManager()
    }
    
    // MARK: - Setup Location Manager
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 5 // Update every 5 meters
        locationManager.activityType = .fitness
    }
    
    // MARK: - Request Location Permission
    func requestLocationPermission() {
        switch authorizationStatus {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .restricted, .denied:
            locationError = "Lokasjonstilgang er nødvendig for 6-minutters testen"
        case .authorizedWhenInUse, .authorizedAlways:
            startLocationUpdates()
        @unknown default:
            break
        }
    }
    
    // MARK: - Start Location Updates
    func startLocationUpdates() {
        guard authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways else {
            locationError = "Lokasjonstilgang ikke gitt"
            return
        }
        
        locationManager.startUpdatingLocation()
        isLocationEnabled = true
        locationError = nil
    }
    
    // MARK: - Stop Location Updates
    func stopLocationUpdates() {
        locationManager.stopUpdatingLocation()
        isLocationEnabled = false
    }
    
    // MARK: - Reset Tracking
    func resetTracking() {
        totalDistance = 0.0
        averageSpeed = 0.0
        locationHistory.removeAll()
        previousLocation = nil
    }
    
    // MARK: - CLLocationManagerDelegate
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        currentLocation = location
        locationHistory.append(location)
        
        // Calculate speed
        currentSpeed = location.speed > 0 ? location.speed : 0
        
        // Calculate distance and gradient
        if let previousLocation = previousLocation {
            let distance = location.distance(from: previousLocation)
            totalDistance += distance
            
            // Calculate gradient (elevation change)
            let elevationChange = location.altitude - previousLocation.altitude
            let horizontalDistance = sqrt(pow(distance, 2) - pow(elevationChange, 2))
            if horizontalDistance > 0 {
                currentGradient = (elevationChange / horizontalDistance) * 100
            }
        }
        
        // Calculate average speed
        if locationHistory.count > 1 {
            let totalTime = locationHistory.last!.timestamp.timeIntervalSince(locationHistory.first!.timestamp)
            if totalTime > 0 {
                averageSpeed = totalDistance / totalTime
            }
        }
        
        // Calculate average gradient
        if locationHistory.count > 2 {
            var totalElevationChange = 0.0
            var totalHorizontalDistance = 0.0
            
            for i in 1..<locationHistory.count {
                let previous = locationHistory[i - 1]
                let current = locationHistory[i]
                
                let elevationChange = current.altitude - previous.altitude
                let distance = current.distance(from: previous)
                let horizontalDistance = sqrt(pow(distance, 2) - pow(elevationChange, 2))
                
                totalElevationChange += elevationChange
                totalHorizontalDistance += horizontalDistance
            }
            
            if totalHorizontalDistance > 0 {
                averageGradient = (totalElevationChange / totalHorizontalDistance) * 100
            }
        }
        
        previousLocation = location
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        locationError = "Lokasjonsfeil: \(error.localizedDescription)"
        isLocationEnabled = false
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        authorizationStatus = status
        
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            startLocationUpdates()
        case .denied, .restricted:
            locationError = "Lokasjonstilgang avvist"
            isLocationEnabled = false
        case .notDetermined:
            break
        @unknown default:
            break
        }
    }
    
    // MARK: - Get Current GPS Status
    var gpsStatus: GPSStatus {
        if !CLLocationManager.locationServicesEnabled() {
            return .disabled
        }
        
        switch locationManager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            return isLocationEnabled ? .enabled : .searching
        case .denied, .restricted:
            return .denied
        case .notDetermined:
            return .unknown
        @unknown default:
            return .unknown
        }
    }
    
    // MARK: - Memory Management & Cleanup
    deinit {
        print("🗑️ SimpleLocationManager deinit - cleaning up resources")
        stopLocationUpdates()
        locationManager.delegate = nil
        
        // Clear arrays to prevent retain cycles
        locationHistory.removeAll()
        previousLocation = nil
    }
    
    // MARK: - App Lifecycle Management
    func handleAppDidEnterBackground() {
        print("📱 App entered background - stopping location updates")
        stopLocationUpdates()
    }
    
    func handleAppWillEnterForeground() {
        print("📱 App will enter foreground - resuming location updates if needed")
        if authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways {
            startLocationUpdates()
        }
    }
    
    // MARK: - Memory Warning Handler
    func handleMemoryWarning() {
        print("⚠️ Memory warning received - clearing location history")
        // Keep only last 100 locations to prevent memory buildup
        if locationHistory.count > 100 {
            let excessCount = locationHistory.count - 100
            locationHistory.removeFirst(excessCount)
        }
    }
}

// MARK: - GPS Status Enum
enum GPSStatus: String, CaseIterable {
    case unknown = "Ukjent"
    case disabled = "Deaktivert"
    case denied = "Avvist"
    case searching = "Søker..."
    case enabled = "Aktiv"
    
    var color: Color {
        switch self {
        case .unknown: return .gray
        case .disabled: return .red
        case .denied: return .red
        case .searching: return .orange
        case .enabled: return .green
        }
    }
    
    var icon: String {
        switch self {
        case .unknown: return "location.slash"
        case .disabled: return "location.slash"
        case .denied: return "location.slash"
        case .searching: return "location"
        case .enabled: return "location.fill"
        }
    }
}
