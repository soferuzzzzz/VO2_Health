import SwiftUI
import Charts
import PhotosUI

enum TimeFrame: String, CaseIterable {
    case week = "Uke"
    case month = "Måned"
    case year = "År"
}

struct ProfileView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    @State private var showingEditProfile = false
    @State private var showingSettings = false
    @State private var selectedTimeframe: TimeFrame = .month
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var profileImage: UIImage?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Profile Header
                    ProfileHeaderView(
                        authViewModel: authViewModel,
                        selectedPhotoItem: $selectedPhotoItem,
                        profileImage: $profileImage
                    )
                    
                    // VO2 Max Progress Chart
                    VO2ProgressChartView(authViewModel: authViewModel, selectedTimeframe: $selectedTimeframe)
                    
                    // Stats Cards
                    StatsGridView(authViewModel: authViewModel)
                    
                    // Recent Activity
                    RecentActivityView(authViewModel: authViewModel)
                    
                    // Goals Section
                    GoalsSectionView(authViewModel: authViewModel)
                }
                .padding()
            }
            .navigationTitle("Profil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingSettings = true }) {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(AppColors.primary)
                    }
                }
            }
            .sheet(isPresented: $showingEditProfile) {
                EditProfileView(authViewModel: authViewModel)
            }
            .sheet(isPresented: $showingSettings) {
                SimpleSettingsView(authViewModel: authViewModel)
            }
            .onChange(of: selectedPhotoItem) { newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        profileImage = image
                    }
                }
            }
        }
    }
}

// MARK: - Profile Header
struct ProfileHeaderView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    @Binding var selectedPhotoItem: PhotosPickerItem?
    @Binding var profileImage: UIImage?
    
    var body: some View {
        StyleGuide.Card {
            VStack(spacing: StyleGuide.Spacing.md) {
                // Profile Image with Photo Picker
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    Group {
                        if let profileImage = profileImage {
                            Image(uiImage: profileImage)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 100, height: 100)
                                .clipShape(Circle())
                                .overlay(
                                    Circle()
                                        .stroke(AppColors.primary, lineWidth: 3)
                                )
                        } else {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 100))
                                .foregroundColor(AppColors.primary)
                        }
                    }
                    .overlay(
                        Image(systemName: "camera.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                            .frame(width: 30, height: 30)
                            .background(AppColors.primary)
                            .clipShape(Circle())
                            .offset(x: 35, y: 35)
                    )
                }
                
                // Username
                Text(authViewModel.username.isEmpty ? "Bruker" : authViewModel.username)
                    .font(StyleGuide.Typography.title)
                    .foregroundColor(AppColors.primaryText)
                    .fontWeight(.bold)
                
                // Current VO2 Max with emoji
                HStack(spacing: StyleGuide.Spacing.sm) {
                    StyleGuide.VO2MaxDisplay(value: Int(authViewModel.currentVO2Max))
                    
                    Text(getVO2Emoji())
                        .font(.system(size: 32))
                }
                
                // Level indicator
                Text(getVO2LevelText())
                    .font(StyleGuide.Typography.subheadline)
                    .foregroundColor(AppColors.primary)
                    .padding(.horizontal, StyleGuide.Spacing.md)
                    .padding(.vertical, StyleGuide.Spacing.sm)
                    .background(AppColors.primary.opacity(0.1))
                    .cornerRadius(StyleGuide.CornerRadius.round)
            }
        }
    }
    
    private func getVO2Emoji() -> String {
        switch authViewModel.currentVO2Max {
        case 0..<30: return "🫁"
        case 30..<40: return "💪"
        case 40..<50: return "🏃"
        case 50..<60: return "🚀"
        default: return "👑"
        }
    }
    
    private func getVO2LevelText() -> String {
        switch authViewModel.currentVO2Max {
        case 0..<30: return "Nybegynner"
        case 30..<40: return "Mellomnivå"
        case 40..<50: return "God"
        case 50..<60: return "Veldig God"
        default: return "Profesjonell"
        }
    }
}

// MARK: - VO2 Progress Chart
struct VO2ProgressChartView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    @Binding var selectedTimeframe: TimeFrame
    
    var body: some View {
        StyleGuide.Card {
            VStack(alignment: .leading, spacing: StyleGuide.Spacing.md) {
                VStack(alignment: .leading, spacing: StyleGuide.Spacing.xs) {
                    Text("VO2 Max Utvikling")
                        .font(StyleGuide.Typography.title2)
                        .foregroundColor(AppColors.primaryText)
                        .fontWeight(.bold)
                    
                    Text("Høyeste måling fra hver måned")
                        .font(StyleGuide.Typography.subheadline)
                        .foregroundColor(AppColors.secondaryText)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // Chart
                Chart {
                    ForEach(getMonthlyMaxData(), id: \.date) { dataPoint in
                        LineMark(
                            x: .value("Måned", dataPoint.date),
                            y: .value("VO2 Max", dataPoint.value)
                        )
                        .foregroundStyle(AppColors.primary)
                        .lineStyle(StrokeStyle(lineWidth: 3))
                        
                        PointMark(
                            x: .value("Måned", dataPoint.date),
                            y: .value("VO2 Max", dataPoint.value)
                        )
                        .foregroundStyle(AppColors.primary)
                        .symbolSize(120)
                    }
                }
                .frame(height: 200)
                .chartYScale(domain: getYAxisRange())
                .chartXAxis {
                    AxisMarks(values: .automatic) { value in
                        AxisGridLine()
                            .foregroundStyle(AppColors.secondaryText.opacity(0.3))
                        AxisValueLabel(format: .dateTime.month(.abbreviated))
                            .foregroundStyle(AppColors.secondaryText)
                    }
                }
                .chartYAxis {
                    AxisMarks(values: .automatic) { value in
                        AxisGridLine()
                            .foregroundStyle(AppColors.secondaryText.opacity(0.3))
                        AxisValueLabel()
                            .foregroundStyle(AppColors.secondaryText)
                    }
                }
            }
        }
    }
    
    private func getMonthlyMaxData() -> [ChartDataPoint] {
        // Generate data showing highest measurement from each of the last 6 months
        let calendar = Calendar.current
        let now = Date()
        var data: [ChartDataPoint] = []
        
        // Get the last 6 months
        for i in 0..<6 {
            if let monthDate = calendar.date(byAdding: .month, value: -i, to: now) {
                // Simulate highest measurement for each month
                let baseValue = authViewModel.currentVO2Max
                let monthlyVariation = Double.random(in: -3...5) // Allow for improvement over time
                let value = max(20, baseValue + monthlyVariation - Double(i * 2)) // Slight decline over time
                
                data.append(ChartDataPoint(date: monthDate, value: value))
            }
        }
        
        return data.reversed() // Show oldest to newest
    }
    
    private func getYAxisRange() -> ClosedRange<Double> {
        let minValue = max(20, authViewModel.currentVO2Max - 10)
        let maxValue = min(80, authViewModel.currentVO2Max + 10)
        // Ensure minValue <= maxValue to avoid Range error
        if minValue <= maxValue {
            return minValue...maxValue
        } else {
            return 20...80 // Fallback range
        }
    }
}

// ChartDataPoint is now defined in Models.swift

// MARK: - Stats Grid
struct StatsGridView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    
    var body: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            StatCard(
                title: "Tester Gjennomført",
                value: "\(authViewModel.workoutHistory.count)",
                icon: "🏃‍♂️",
                color: .green
            )
            
            StatCard(
                title: "Total Distanse",
                value: "\(String(format: "%.1f", getTotalDistance())) km",
                icon: "📍",
                color: .blue
            )
            
            StatCard(
                title: "Total Tid",
                value: formatTime(getTotalTime()),
                icon: "⏱️",
                color: .orange
            )
            
            StatCard(
                title: "Gjennomsnitt",
                value: "\(String(format: "%.1f", getAverageVO2()))",
                icon: "📊",
                color: .purple
            )
        }
    }
    
    private func getTotalDistance() -> Double {
        return authViewModel.workoutHistory.reduce(0) { $0 + $1.distance }
    }
    
    private func getTotalTime() -> TimeInterval {
        return authViewModel.workoutHistory.reduce(0) { $0 + TimeInterval($1.duration) }
    }
    
    private func getAverageVO2() -> Double {
        let values = authViewModel.workoutHistory.map { $0.vo2Max }
        return values.isEmpty ? 0 : values.reduce(0, +) / Double(values.count)
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = Int(time) % 3600 / 60
        return "\(hours)t \(minutes)m"
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Text(icon)
                .font(.title)
            
                Text(value)
                    .font(.title2)
                    .bold()
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.tertiarySystemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Recent Activity
struct RecentActivityView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Nylig Aktivitet")
                .font(.headline)
                .bold()
            
            if authViewModel.workoutHistory.isEmpty {
                VStack(spacing: 12) {
                    Text("🎯")
                        .font(.title)
                    
                    Text("Ingen aktivitet ennå")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text("Gjennomfør din første 6-minutters test!")
                        .font(.caption)
                .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.tertiarySystemBackground))
                .cornerRadius(12)
            } else {
                ForEach(Array(authViewModel.workoutHistory.prefix(3)), id: \.id) { workout in
                    WorkoutRowView(workout: workout)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
}

struct WorkoutRowView: View {
    let workout: WorkoutSession
    
    var body: some View {
        HStack {
            Text("🏃‍♂️")
                .font(.title2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("6-minutters test")
                    .font(.subheadline)
                    .bold()
                
                Text("VO2 Max: \(String(format: "%.1f", workout.vo2Max))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(formatDate(workout.date))
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("\(String(format: "%.1f", workout.distance)) km")
                    .font(.caption)
                    .foregroundColor(.blue)
            }
        }
        .padding()
        .background(Color(.tertiarySystemBackground))
        .cornerRadius(12)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Goals Section
struct GoalsSectionView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Mål & Prestasjoner")
                .font(.headline)
                .bold()
            
            VStack(spacing: 12) {
                GoalRowView(
                    title: "Neste VO2 Max Mål",
                    target: "\(String(format: "%.1f", getNextGoal()))",
                    progress: getProgress(),
                    emoji: "🎯"
                )
                
                GoalRowView(
                    title: "Ukesmål: 2 Tester",
                    target: "\(authViewModel.workoutHistory.count)/2",
                    progress: min(1.0, Double(authViewModel.workoutHistory.count) / 2.0),
                    emoji: "📈"
                )
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    private func getNextGoal() -> Double {
        let current = authViewModel.currentVO2Max
        if current < 30 { return 30 }
        if current < 40 { return 40 }
        if current < 50 { return 50 }
        if current < 60 { return 60 }
        return current + 5
    }
    
    private func getProgress() -> Double {
        let current = authViewModel.currentVO2Max
        let nextGoal = getNextGoal()
        let previousGoal = nextGoal - 10
        return (current - previousGoal) / (nextGoal - previousGoal)
    }
}

struct GoalRowView: View {
    let title: String
    let target: String
    let progress: Double
    let emoji: String
    
    var body: some View {
        HStack {
            Text(emoji)
                .font(.title2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                
                ProgressView(value: progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: .blue))
            }
            
            Spacer()
            
            Text(target)
                .font(.subheadline)
                .bold()
                .foregroundColor(.blue)
        }
        .padding()
        .background(Color(.tertiarySystemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Edit Profile View
struct EditProfileView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var username = ""
    @State private var weight = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Brukerinformasjon") {
                    TextField("Brukernavn", text: $username)
                    TextField("Vekt (kg)", text: $weight)
                        .keyboardType(.decimalPad)
                }
                
                Section("Konto") {
                    Button("Logg ut") {
                        authViewModel.signOut()
                        dismiss()
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("Rediger Profil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Avbryt") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Lagre") {
                        // Save changes
                        dismiss()
                    }
                }
            }
            .onAppear {
                username = authViewModel.username
                weight = String(format: "%.1f", authViewModel.weight)
            }
        }
    }
}

#Preview {
    ProfileView(authViewModel: SimpleAuthViewModel())
}
