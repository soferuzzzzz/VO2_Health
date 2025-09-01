import SwiftUI
import Firebase
import FirebaseAuth

struct LeaderboardView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    @StateObject private var leaderboardService = LeaderboardService()
    @State private var selectedTab = 0
    @State private var friendsData: [Friend] = []
    @State private var regionalLeaderboardData: [LeaderboardEntry] = []
    @State private var celebritiesData: [CelebrityEntry] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    // Sunset Coral Color Theme
    private let sunsetCoral = Color(red: 1.0, green: 0.5, blue: 0.31)
    private let sunsetCoralLight = Color(red: 1.0, green: 0.6, blue: 0.4)
    private let sunsetCoralDark = Color(red: 0.9, green: 0.4, blue: 0.25)
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Error Alert
                if let errorMessage = errorMessage {
                    TrackErrorAlertView(
                        message: errorMessage,
                        sunsetCoral: sunsetCoral,
                        onDismiss: { self.errorMessage = nil }
                    )
                    .padding(.horizontal)
                    .padding(.top, 8)
                }
                
                // Custom Tab Picker with Sunset Coral Theme
                VStack(spacing: 0) {
                    HStack(spacing: 0) {
                        ForEach(0..<4) { index in
                            Button(action: {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    selectedTab = index
                                }
                            }) {
                                VStack(spacing: 4) {
                                    Image(systemName: tabIcon(for: index))
                                        .font(.system(size: 20, weight: .medium))
                                    
                                    Text(tabTitle(for: index))
                                        .font(.caption)
                                        .fontWeight(.medium)
                                }
                                .foregroundColor(selectedTab == index ? .white : sunsetCoralDark)
                                .frame(maxWidth: .infinity)
                                .frame(height: 60)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(selectedTab == index ? sunsetCoral : Color.clear)
                                        .shadow(color: selectedTab == index ? sunsetCoral.opacity(0.3) : Color.clear, radius: 8, x: 0, y: 4)
                                )
                                .scaleEffect(selectedTab == index ? 1.05 : 1.0)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.tertiarySystemBackground))
                            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                    )
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                
                // Content based on selected tab
                if isLoading {
                    TrackLoadingView(sunsetCoral: sunsetCoral)
                } else {
                    TabView(selection: $selectedTab) {
                        SocialFriendsTabView(
                            friendsData: friendsData,
                            sunsetCoral: sunsetCoral,
                            onAddFriend: { /* Add friend functionality */ },
                            onRemoveFriend: { friend in 
                                // Remove friend functionality
                                Task {
                                    await removeFriend(friend)
                                }
                            }
                        )
                        .tag(0)
                        
                        RegionalTrackTabView(
                            regionalData: regionalLeaderboardData,
                            sunsetCoral: sunsetCoral
                        )
                        .tag(1)
                        
                        CelebritiesTrackTabView(
                            celebritiesData: celebritiesData,
                            sunsetCoral: sunsetCoral
                        )
                        .tag(2)
                        
                        GlobalTrackTabView(
                            globalData: [], // Will be loaded from your existing global data
                            sunsetCoral: sunsetCoral
                        )
                        .tag(3)
                    }
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                }
            }
            .navigationTitle("Toppliste")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                loadData()
            }
            .refreshable {
                await refreshData()
            }
        }
    }
    
    private func tabIcon(for index: Int) -> String {
        switch index {
        case 0: return "person.2.fill"
        case 1: return "map.fill"
        case 2: return "star.fill"
        case 3: return "globe"
        default: return "circle"
        }
    }
    
    private func tabTitle(for index: Int) -> String {
        switch index {
        case 0: return "Venner"
        case 1: return "Regional"
        case 2: return "Kjendiser"
        case 3: return "Global"
        default: return ""
        }
    }
    
    private func loadData() {
        isLoading = true
        errorMessage = nil
        
        Task {
            await loadAllData()
        }
    }
    
    private func loadAllData() async {
        guard let userId = Auth.auth().currentUser?.uid else {
            await MainActor.run {
                errorMessage = "Du må være innlogget for å se topplister"
                isLoading = false
            }
            return
        }
        
        // Load friends leaderboard
        let friends = await leaderboardService.loadFriendsLeaderboard(userId: userId)
        
        // Load regional leaderboard
        let userCounty = authViewModel.currentUser?.location.county ?? "Oslo"
        let regional = await leaderboardService.loadRegionalLeaderboard(county: userCounty)
        
        // Load celebrities data
        let celebrities = await leaderboardService.loadCelebritiesLeaderboard()
        
        await MainActor.run {
            self.friendsData = friends
            self.regionalLeaderboardData = regional
            self.celebritiesData = celebrities
            self.isLoading = false
        }
    }
    
    private func refreshData() async {
        await loadAllData()
    }
    
    // MARK: - Friend Actions
    private func removeFriend(_ friend: Friend) async {
        await MainActor.run {
            friendsData.removeAll { $0.id == friend.id }
        }
        print("✅ Friend removed: \(friend.friendUsername)")
    }
}

// MARK: - Friends Track Tab View
struct SocialFriendsTabView: View {
    let friendsData: [Friend]
    let sunsetCoral: Color
    let onAddFriend: () -> Void
    let onRemoveFriend: (Friend) -> Void
    @State private var showingAddFriend = false
    @State private var searchQuery = ""
    @State private var searchResults: [User] = []
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Add Friend Section
                StyleGuide.Card {
                    VStack(spacing: StyleGuide.Spacing.md) {
                        HStack {
                            Image(systemName: "person.badge.plus")
                                .font(.system(size: 24))
                                .foregroundColor(sunsetCoral)
                            
                            VStack(alignment: .leading, spacing: StyleGuide.Spacing.xs) {
                                Text("Legg til venner")
                                    .font(StyleGuide.Typography.title3)
                                    .foregroundColor(AppColors.primaryText)
                                    .fontWeight(.bold)
                                
                                Text("Søk etter brukere og send vennforespørsler")
                                    .font(StyleGuide.Typography.subheadline)
                                    .foregroundColor(AppColors.secondaryText)
                            }
                            
                            Spacer()
                        }
                        
                        StyleGuide.PrimaryButton(
                            title: "Søk etter venner",
                            action: { showingAddFriend = true }
                        )
                    }
                }
                .padding(.horizontal)
                
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Dine Venner")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Se hvordan du presterer mot vennene dine")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "person.2.circle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(sunsetCoral)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                if friendsData.isEmpty {
                    EmptyFriendsView(sunsetCoral: sunsetCoral)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(Array(friendsData.enumerated()), id: \.element.id) { index, friend in
                            SocialFriendRow(
                                friend: friend,
                                rank: index + 1,
                                sunsetCoral: sunsetCoral,
                                onRemove: { onRemoveFriend(friend) }
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
        .sheet(isPresented: $showingAddFriend) {
            AddFriendView(
                searchQuery: $searchQuery,
                searchResults: $searchResults,
                onSendRequest: { /* Send friend request */ }
            )
        }
    }
}

// MARK: - Regional Track Tab View
struct RegionalTrackTabView: View {
    let regionalData: [LeaderboardEntry]
    let sunsetCoral: Color
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Din Region")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Topp utøvere i ditt fylke")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "map.circle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(sunsetCoral)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                if regionalData.isEmpty {
                    EmptyRegionalView(sunsetCoral: sunsetCoral)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(regionalData) { entry in
                            RegionalTrackRow(
                                entry: entry,
                                sunsetCoral: sunsetCoral
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
    }
}

// MARK: - Celebrities Track Tab View
struct CelebritiesTrackTabView: View {
    let celebritiesData: [CelebrityEntry]
    let sunsetCoral: Color
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Kjendiser")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Sammenlign med kjente utøvere")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "star.circle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(sunsetCoral)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                if celebritiesData.isEmpty {
                    EmptyCelebritiesView(sunsetCoral: sunsetCoral)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(Array(celebritiesData.enumerated()), id: \.element.id) { index, celebrity in
                            CelebrityTrackRow(
                                celebrity: celebrity,
                                rank: index + 1,
                                sunsetCoral: sunsetCoral
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
    }
}

// MARK: - Global Track Tab View
struct GlobalTrackTabView: View {
    let globalData: [LeaderboardEntry]
    let sunsetCoral: Color
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Global Elite")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Verdens beste VO₂ max verdier")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "globe.badge.chevron.backward")
                        .font(.system(size: 40))
                        .foregroundColor(sunsetCoral)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                if globalData.isEmpty {
                    EmptyGlobalView(sunsetCoral: sunsetCoral)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(globalData) { entry in
                            GlobalTrackRow(
                                entry: entry,
                                sunsetCoral: sunsetCoral
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
    }
}

// MARK: - Row Components
struct FriendTrackRow: View {
    let friend: Friend
    let rank: Int
    let sunsetCoral: Color
    
    var body: some View {
        HStack(spacing: 16) {
            // Rank Badge
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        gradient: Gradient(colors: [sunsetCoral, sunsetCoral.opacity(0.8)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 40, height: 40)
                    .shadow(color: sunsetCoral.opacity(0.3), radius: 4, x: 0, y: 2)
                
                Text("\(rank)")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            // Profile and Info
            VStack(alignment: .leading, spacing: 6) {
                Text(friend.friendUsername)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(.primary)
                
                HStack(spacing: 8) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 12))
                        .foregroundColor(sunsetCoral)
                    
                    Text("Venn")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // VO2 Display
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(friend.currentVO2Max ?? 50)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(sunsetCoral)
                
                Text("VO₂ max")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
        )
    }
}

struct RegionalTrackRow: View {
    let entry: LeaderboardEntry
    let sunsetCoral: Color
    
    var body: some View {
        HStack(spacing: 16) {
            // Rank Badge
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        gradient: Gradient(colors: [sunsetCoral, sunsetCoral.opacity(0.8)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 40, height: 40)
                    .shadow(color: sunsetCoral.opacity(0.3), radius: 4, x: 0, y: 2)
                
                Text("\(entry.rank)")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            // Profile and Info
            VStack(alignment: .leading, spacing: 6) {
                Text(entry.name)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(entry.isCurrentUser ? sunsetCoral : .primary)
                
                HStack(spacing: 8) {
                    Image(systemName: "location.fill")
                        .font(.system(size: 12))
                        .foregroundColor(sunsetCoral)
                    
                    Text(entry.location?.municipality ?? "Ukjent")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // VO2 Display
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(entry.vo2max)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(sunsetCoral)
                
                Text("VO₂ max")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(entry.isCurrentUser ? sunsetCoral.opacity(0.1) : Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(entry.isCurrentUser ? sunsetCoral : Color.clear, lineWidth: 2)
        )
    }
}

struct CelebrityTrackRow: View {
    let celebrity: CelebrityEntry
    let rank: Int
    let sunsetCoral: Color
    
    var body: some View {
        HStack(spacing: 16) {
            // Rank Badge with special styling for top 3
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        gradient: Gradient(colors: rankGradient),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 40, height: 40)
                    .shadow(color: rankColor.opacity(0.4), radius: 6, x: 0, y: 3)
                
                if rank <= 3 {
                    Image(systemName: rankIcon)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                } else {
                    Text("\(rank)")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
            }
            
            // Celebrity Profile
            VStack(alignment: .leading, spacing: 6) {
                Text(celebrity.name)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(.primary)
                
                HStack(spacing: 8) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.yellow)
                    
                    Text(celebrity.sport)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // VO2 Display
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(celebrity.vo2max)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(sunsetCoral)
                
                Text("VO₂ max")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(rank <= 3 ? rankColor.opacity(0.1) : Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(rank <= 3 ? rankColor : Color.clear, lineWidth: rank <= 3 ? 2 : 0)
        )
    }
    
    private var rankColor: Color {
        switch rank {
        case 1: return .yellow
        case 2: return .gray
        case 3: return Color(.systemOrange)
        default: return sunsetCoral
        }
    }
    
    private var rankGradient: [Color] {
        switch rank {
        case 1: return [.yellow, Color(.systemYellow)]
        case 2: return [.gray, Color(.systemGray2)]
        case 3: return [Color(.systemOrange), Color(.systemOrange).opacity(0.8)]
        default: return [sunsetCoral, sunsetCoral.opacity(0.8)]
        }
    }
    
    private var rankIcon: String {
        switch rank {
        case 1: return "crown.fill"
        case 2: return "medal.fill"
        case 3: return "trophy.fill"
        default: return ""
        }
    }
}

struct GlobalTrackRow: View {
    let entry: LeaderboardEntry
    let sunsetCoral: Color
    
    var body: some View {
        HStack(spacing: 16) {
            // Rank Badge
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        gradient: Gradient(colors: [sunsetCoral, sunsetCoral.opacity(0.8)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 40, height: 40)
                    .shadow(color: sunsetCoral.opacity(0.3), radius: 4, x: 0, y: 2)
                
                Text("\(entry.rank)")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            // Profile and Info
            VStack(alignment: .leading, spacing: 6) {
                Text(entry.name)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(entry.isCurrentUser ? sunsetCoral : .primary)
                
                HStack(spacing: 8) {
                    Image(systemName: "globe")
                        .font(.system(size: 12))
                        .foregroundColor(sunsetCoral)
                    
                    Text("\(entry.location?.municipality ?? "Global"), \(entry.location?.county ?? "")")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // VO2 Display
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(entry.vo2max)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(sunsetCoral)
                
                Text("VO₂ max")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(entry.isCurrentUser ? sunsetCoral.opacity(0.1) : Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(entry.isCurrentUser ? sunsetCoral : Color.clear, lineWidth: 2)
        )
    }
}

// MARK: - Social Friend Row
struct SocialFriendRow: View {
    let friend: Friend
    let rank: Int
    let sunsetCoral: Color
    let onRemove: () -> Void
    @State private var showingRemoveAlert = false
    
    var body: some View {
        HStack(spacing: 16) {
            // Rank Badge
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        gradient: Gradient(colors: [sunsetCoral, sunsetCoral.opacity(0.7)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 40, height: 40)
                    .shadow(color: sunsetCoral.opacity(0.4), radius: 6, x: 0, y: 3)
                
                Text("\(rank)")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            // Friend Profile
            VStack(alignment: .leading, spacing: 6) {
                Text(friend.friendUsername)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(.primary)
                
                HStack(spacing: 8) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                    
                    Text("VO₂: \(friend.currentVO2Max ?? 0)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // VO2 Display
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(friend.currentVO2Max)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(sunsetCoral)
                
                Text("VO₂ max")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
            }
            
            // Remove Button
            Button(action: { showingRemoveAlert = true }) {
                Image(systemName: "trash")
                    .font(.system(size: 16))
                    .foregroundColor(.red)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
        )
        .alert("Fjern venn", isPresented: $showingRemoveAlert) {
            Button("Avbryt", role: .cancel) { }
            Button("Fjern", role: .destructive) { onRemove() }
        } message: {
            Text("Er du sikker på at du vil fjerne \(friend.friendUsername) som venn?")
        }
    }
}

// MARK: - Add Friend View
struct AddFriendView: View {
    @Binding var searchQuery: String
    @Binding var searchResults: [User]
    let onSendRequest: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: StyleGuide.Spacing.lg) {
                // Search Section
                VStack(spacing: StyleGuide.Spacing.md) {
                    TextField("Søk etter brukernavn eller e-post", text: $searchQuery)
                        .textFieldStyle(CustomTextFieldStyle())
                        .onSubmit {
                            performSearch()
                        }
                    
                    StyleGuide.PrimaryButton(
                        title: "Søk",
                        action: performSearch
                    )
                }
                .padding(StyleGuide.Spacing.lg)
                
                // Search Results
                if isLoading {
                    ProgressView("Søker...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if searchResults.isEmpty && !searchQuery.isEmpty {
                    VStack(spacing: StyleGuide.Spacing.md) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 48))
                            .foregroundColor(AppColors.secondaryText)
                        
                        Text("Ingen brukere funnet")
                            .font(StyleGuide.Typography.title3)
                            .foregroundColor(AppColors.primaryText)
                        
                        Text("Prøv et annet søkeord")
                            .font(StyleGuide.Typography.body)
                            .foregroundColor(AppColors.secondaryText)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(searchResults, id: \.id) { user in
                        UserSearchRow(user: user, onSendRequest: onSendRequest)
                    }
                }
            }
            .navigationTitle("Legg til venn")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Ferdig") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func performSearch() {
        isLoading = true
        // Simulate search
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            searchResults = [
                User(id: UUID(), username: "testuser1", email: "test1@example.com", currentVO2Max: 45, weight: 70, age: 25, gender: "Mann", location: UserLocation(municipality: "Oslo", county: "Oslo")),
                User(id: UUID(), username: "testuser2", email: "test2@example.com", currentVO2Max: 52, weight: 65, age: 30, gender: "Kvinne", location: UserLocation(municipality: "Bergen", county: "Vestland"))
            ]
            isLoading = false
        }
    }
}

// MARK: - User Search Row
struct UserSearchRow: View {
    let user: User
    let onSendRequest: () -> Void
    @State private var requestSent = false
    
    var body: some View {
        HStack(spacing: StyleGuide.Spacing.md) {
            // Profile Image
            Image(systemName: "person.circle.fill")
                .font(.system(size: 40))
                .foregroundColor(AppColors.primary)
            
            // User Info
            VStack(alignment: .leading, spacing: StyleGuide.Spacing.xs) {
                Text(user.username)
                    .font(StyleGuide.Typography.title3)
                    .foregroundColor(AppColors.primaryText)
                    .fontWeight(.medium)
                
                Text(user.location.municipality)
                    .font(StyleGuide.Typography.caption)
                    .foregroundColor(AppColors.secondaryText)
                
                Text("VO₂ max: \(user.currentVO2Max)")
                    .font(StyleGuide.Typography.caption)
                    .foregroundColor(AppColors.primary)
            }
            
            Spacer()
            
            // Send Request Button
            Button(action: {
                onSendRequest()
                requestSent = true
            }) {
                Text(requestSent ? "Sendt" : "Send")
                    .font(StyleGuide.Typography.caption)
                    .foregroundColor(.white)
                    .padding(.horizontal, StyleGuide.Spacing.md)
                    .padding(.vertical, StyleGuide.Spacing.sm)
                    .background(requestSent ? AppColors.green : AppColors.primary)
                    .cornerRadius(StyleGuide.CornerRadius.small)
            }
            .disabled(requestSent)
        }
        .padding(.vertical, StyleGuide.Spacing.sm)
    }
}

// MARK: - Empty State Views
struct EmptyFriendsView: View {
    let sunsetCoral: Color
    
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(sunsetCoral.opacity(0.1))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "person.2.badge.plus")
                    .font(.system(size: 48))
                    .foregroundColor(sunsetCoral)
            }
            
            VStack(spacing: 12) {
                Text("Ingen venner ennå")
                    .font(.title3)
                    .fontWeight(.semibold)
                
                Text("Legg til venner for å se deres VO₂ max og konkurrere på topplisten")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

struct EmptyRegionalView: View {
    let sunsetCoral: Color
    
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(sunsetCoral.opacity(0.1))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "map")
                    .font(.system(size: 48))
                    .foregroundColor(sunsetCoral)
            }
            
            VStack(spacing: 12) {
                Text("Ingen regional data")
                    .font(.title3)
                    .fontWeight(.semibold)
                
                Text("Regional toppliste vil vises når data er tilgjengelig")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

struct EmptyCelebritiesView: View {
    let sunsetCoral: Color
    
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(sunsetCoral.opacity(0.1))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "star.circle")
                    .font(.system(size: 48))
                    .foregroundColor(sunsetCoral)
            }
            
            VStack(spacing: 12) {
                Text("Kjendis-data laster...")
                    .font(.title3)
                    .fontWeight(.semibold)
                
                Text("Toppliste over kjente utøvere og deres VO₂ max verdier")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

struct EmptyGlobalView: View {
    let sunsetCoral: Color
    
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(sunsetCoral.opacity(0.1))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "globe.badge.chevron.backward")
                    .font(.system(size: 48))
                    .foregroundColor(sunsetCoral)
            }
            
            VStack(spacing: 12) {
                Text("Global elite laster...")
                    .font(.title3)
                    .fontWeight(.semibold)
                
                Text("Verdens beste VO₂ max registreringer")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

// MARK: - Supporting Views
struct TrackLoadingView: View {
    let sunsetCoral: Color
    
    var body: some View {
        VStack(spacing: 20) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: sunsetCoral))
                .scaleEffect(1.5)
            
            Text("Laster data...")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct TrackErrorAlertView: View {
    let message: String
    let sunsetCoral: Color
    let onDismiss: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(sunsetCoral)
                .font(.system(size: 16))
            
            Text(message)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.primary)
                .multilineTextAlignment(.leading)
            
            Spacer()
            
            Button(action: onDismiss) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.secondary)
                    .font(.system(size: 16))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(sunsetCoral.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(sunsetCoral.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

// MARK: - Data Models (using CelebrityEntry from Models.swift)

// MARK: - Extensions to LeaderboardService
extension LeaderboardService {
    func loadCelebritiesLeaderboard() async -> [CelebrityEntry] {
        do {
            let snapshot = try await Firestore.firestore()
                .collection("celebrities")
                .order(by: "vo2max", descending: true)
                .limit(to: 20)
                .getDocuments()
            
            let celebrities = snapshot.documents.compactMap { document -> CelebrityEntry? in
                try? document.data(as: CelebrityEntry.self)
            }
            
            return celebrities
        } catch {
            print("Error loading celebrities: \(error)")
            return []
        }
    }
}