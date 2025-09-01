import SwiftUI
import Firebase
import FirebaseAuth

struct LeaderboardView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    @StateObject private var leaderboardService = LeaderboardService()
    @State private var selectedTab = 0
    @State private var friendsData: [Friend] = []
    @State private var globalLeaderboardData: [LeaderboardEntry] = []
    @State private var regionalLeaderboardData: [LeaderboardEntry] = []
    @State private var localLeaderboardData: [LeaderboardEntry] = []
    @State private var showingAddFriend = false
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Error Alert
                if let errorMessage = errorMessage {
                    LeaderboardErrorAlertView(
                        message: errorMessage,
                        onDismiss: { self.errorMessage = nil }
                    )
                    .padding(.horizontal)
                }
                
                // Tab Picker
                Picker("Leaderboard Type", selection: $selectedTab) {
                    Text("Venner").tag(0)
                    Text("Global").tag(1)
                    Text("Regional").tag(2)
                    Text("Lokalt").tag(3)
                }
                .pickerStyle(.segmented)
                .padding()
                
                // Content based on selected tab
                if isLoading {
                    LoadingView()
                } else {
                    switch selectedTab {
                    case 0:
                        FriendsTabView(
                            friendsData: $friendsData,
                            showingAddFriend: $showingAddFriend
                        )
                    case 1:
                        GlobalLeaderboardTabView(globalData: globalLeaderboardData)
                    case 2:
                        RegionalLeaderboardTabView(regionalData: regionalLeaderboardData)
                    case 3:
                        LocalLeaderboardTabView(localData: localLeaderboardData)
                    default:
                        EmptyView()
                    }
                }
            }
            .navigationTitle("Toppliste")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if selectedTab == 0 {
                        Button("Legg til venn") {
                            showingAddFriend = true
                        }
                    }
                }
            }
            .sheet(isPresented: $showingAddFriend) {
                AddFriendView(
                    authViewModel: authViewModel,
                    leaderboardService: leaderboardService,
                    isPresented: $showingAddFriend
                )
            }
            .onAppear {
                loadData()
            }
            .refreshable {
                await refreshData()
            }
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
        
        // Load global leaderboard
        let global = await leaderboardService.loadGlobalLeaderboard()
        
        // Load regional leaderboard (based on user's county)
        let userCounty = authViewModel.currentUser?.location.county ?? "Oslo"
        let regional = await leaderboardService.loadRegionalLeaderboard(county: userCounty)
        
        // Load local leaderboard (based on user's municipality)
        let userMunicipality = authViewModel.currentUser?.location.municipality ?? "Oslo"
        let local = await leaderboardService.loadLocalLeaderboard(municipality: userMunicipality)
        
        await MainActor.run {
            self.friendsData = friends
            self.globalLeaderboardData = global
            self.regionalLeaderboardData = regional
            self.localLeaderboardData = local
            self.isLoading = false
        }
    }
    
    private func refreshData() async {
        await loadAllData()
    }
}

// MARK: - Friends Tab View - Simplified for Leaderboard
struct FriendsTabView: View {
    @Binding var friendsData: [Friend]
    @Binding var showingAddFriend: Bool
    
    var body: some View {
        VStack(spacing: 16) {
            if friendsData.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "person.2")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    
                    Text("Ingen venner ennå")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Text("Legg til venner for å se deres VO2 max og konkurrere på topplisten")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    Button("Legg til venn") {
                        showingAddFriend = true
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Dine Venner")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    ForEach(Array(friendsData.enumerated()), id: \.element.id) { index, friend in
                        FriendLeaderboardRow(
                            friend: friend,
                            rank: index + 1
                        )
                    }
                }
                .padding()
                .background(Color(.tertiarySystemBackground))
                .cornerRadius(16)
            }
        }
        .padding()
    }
}

// MARK: - Global Leaderboard Tab View
struct GlobalLeaderboardTabView: View {
    let globalData: [LeaderboardEntry]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Global Toppliste")
                .font(.headline)
                .foregroundColor(.secondary)
                .padding(.horizontal)
            
            if globalData.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "globe")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    
                    Text("Ingen data tilgjengelig")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(globalData) { entry in
                            GlobalLeaderboardRow(entry: entry)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
}

// MARK: - Regional Leaderboard Tab View
struct RegionalLeaderboardTabView: View {
    let regionalData: [LeaderboardEntry]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Regional Toppliste")
                .font(.headline)
                .foregroundColor(.secondary)
                .padding(.horizontal)
            
            if regionalData.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "map")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    
                    Text("Ingen data tilgjengelig")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(regionalData) { entry in
                            RegionalLeaderboardRow(entry: entry)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
}

// MARK: - Local Leaderboard Tab View
struct LocalLeaderboardTabView: View {
    let localData: [LeaderboardEntry]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Lokal Toppliste")
                .font(.headline)
                .foregroundColor(.secondary)
                .padding(.horizontal)
            
            if localData.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "house")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    
                    Text("Ingen data tilgjengelig")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(localData) { entry in
                            LocalLeaderboardRow(entry: entry)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
}

// MARK: - Loading View
struct LoadingView: View {
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            
            Text("Laster topplister...")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Error Alert View
struct LeaderboardErrorAlertView: View {
    let message: String
    let onDismiss: () -> Void
    
    var body: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.red)
            
            Text(message)
                .font(.caption)
                .foregroundColor(.primary)
                .multilineTextAlignment(.leading)
            
            Spacer()
            
            Button("✕") {
                onDismiss()
            }
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.red.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.red.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Row Views for Leaderboard Entries
struct FriendLeaderboardRow: View {
    let friend: Friend
    let rank: Int
    
    var body: some View {
        HStack(spacing: 16) {
            // Rank
            ZStack {
                Circle()
                    .fill(rankColor)
                    .frame(width: 32, height: 32)
                
                Text("\(rank)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            // User Info
            VStack(alignment: .leading, spacing: 4) {
                Text(friend.friendUsername)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text("Venn")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // VO2 Max
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(friend.currentVO2Max ?? 50)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text("VO₂ max")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    private var rankColor: Color {
        switch rank {
        case 1: return .yellow
        case 2: return .gray
        case 3: return .orange
        default: return .blue
        }
    }
}

struct GlobalLeaderboardRow: View {
    let entry: LeaderboardEntry
    
    var body: some View {
        HStack(spacing: 16) {
            // Rank
            ZStack {
                Circle()
                    .fill(rankColor)
                    .frame(width: 32, height: 32)
                
                Text("\(entry.rank)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            // User Info
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.name)
                    .font(.headline)
                    .foregroundColor(entry.isCurrentUser ? .blue : .primary)
                
                Text(entry.location?.municipality ?? "Ukjent")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // VO2 Max
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(entry.vo2max)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text("VO₂ max")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(entry.isCurrentUser ? Color.blue.opacity(0.1) : Color(.secondarySystemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(entry.isCurrentUser ? Color.blue : Color.clear, lineWidth: 2)
        )
    }
    
    private var rankColor: Color {
        switch entry.rank {
        case 1: return .yellow
        case 2: return .gray
        case 3: return .orange
        default: return .blue
        }
    }
}

struct RegionalLeaderboardRow: View {
    let entry: LeaderboardEntry
    
    var body: some View {
        HStack(spacing: 16) {
            // Rank
            ZStack {
                Circle()
                    .fill(rankColor)
                    .frame(width: 32, height: 32)
                
                Text("\(entry.rank)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            // User Info
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.name)
                    .font(.headline)
                    .foregroundColor(entry.isCurrentUser ? .blue : .primary)
                
                Text("\(entry.location?.municipality ?? "Ukjent"), \(entry.location?.county ?? "Ukjent")")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // VO2 Max
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(entry.vo2max)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text("VO₂ max")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(entry.isCurrentUser ? Color.blue.opacity(0.1) : Color(.secondarySystemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(entry.isCurrentUser ? Color.blue : Color.clear, lineWidth: 2)
        )
    }
    
    private var rankColor: Color {
        switch entry.rank {
        case 1: return .yellow
        case 2: return .gray
        case 3: return .orange
        default: return .blue
        }
    }
}

struct LocalLeaderboardRow: View {
    let entry: LeaderboardEntry
    
    var body: some View {
        HStack(spacing: 16) {
            // Rank
            ZStack {
                Circle()
                    .fill(rankColor)
                    .frame(width: 32, height: 32)
                
                Text("\(entry.rank)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            // User Info
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.name)
                    .font(.headline)
                    .foregroundColor(entry.isCurrentUser ? .blue : .primary)
                
                Text(entry.location?.municipality ?? "Ukjent")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // VO2 Max
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(entry.vo2max)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text("VO₂ max")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(entry.isCurrentUser ? Color.blue.opacity(0.1) : Color(.secondarySystemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(entry.isCurrentUser ? Color.blue : Color.clear, lineWidth: 2)
        )
    }
    
    private var rankColor: Color {
        switch entry.rank {
        case 1: return .yellow
        case 2: return .gray
        case 3: return .orange
        default: return .blue
        }
    }
}

// PendingFriendRequestRow removed - now handled in SocialView

// MARK: - Add Friend View - Simplified for Leaderboard
struct AddFriendView: View {
    let authViewModel: SimpleAuthViewModel
    let leaderboardService: LeaderboardService
    @Binding var isPresented: Bool
    
    @State private var friendEmail = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var successMessage: String?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 16) {
                    Image(systemName: "person.badge.plus")
                        .font(.system(size: 64))
                        .foregroundColor(.blue)
                    
                    Text("Legg til venn")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("Skriv inn e-postadressen til personen du vil legge til som venn")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                
                // Form
                VStack(spacing: 16) {
                    TextField("E-postadresse", text: $friendEmail)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    
                    if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                    
                    if let successMessage = successMessage {
                        Text(successMessage)
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
                
                // Action Button
                Button(action: addFriend) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("Send venneforespørsel")
                            .fontWeight(.semibold)
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(friendEmail.isEmpty || isLoading)
                .frame(maxWidth: .infinity)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Legg til venn")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Lukk") {
                        isPresented = false
                    }
                }
            }
        }
    }
    
    private func addFriend() {
        guard !friendEmail.isEmpty else { return }
        
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        Task {
            guard let userId = Auth.auth().currentUser?.uid else {
                await MainActor.run {
                    errorMessage = "Du må være innlogget"
                    isLoading = false
                }
                return
            }
            
            let success = await leaderboardService.addFriend(userId: userId, friendEmail: friendEmail)
            
            await MainActor.run {
                if success {
                    successMessage = "Venneforespørsel sendt!"
                    friendEmail = ""
                    // Close after 2 seconds
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        isPresented = false
                    }
                } else {
                    errorMessage = "Kunne ikke sende venneforespørsel. Sjekk at e-postadressen er riktig."
                }
                isLoading = false
            }
        }
    }
}
