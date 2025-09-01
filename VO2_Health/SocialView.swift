import SwiftUI
import Firebase
import FirebaseAuth

struct SocialView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    @StateObject private var friendService = FriendService()
    @State private var selectedTab = 0
    @State private var friends: [Friend] = []
    @State private var friendRequests: [Friend] = []
    @State private var searchQuery = ""
    @State private var searchResults: [User] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showingAddFriend = false
    @State private var showingSearch = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Error Alert
                if let errorMessage = errorMessage {
                    SocialErrorAlertView(
                        message: errorMessage,
                        onDismiss: { self.errorMessage = nil }
                    )
                    .padding(.horizontal)
                }
                
                // Tab Picker
                Picker("", selection: $selectedTab) {
                    Text("Vennene mine").tag(0)
                    Text("Forespørsler").tag(1)
                    Text("Søk").tag(2)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                
                // Content based on selected tab
                TabView(selection: $selectedTab) {
                    // Friends Tab
                    SocialFriendsTabView(
                        friends: friends,
                        onRemoveFriend: removeFriend,
                        isLoading: isLoading
                    )
                    .tag(0)
                    
                    // Friend Requests Tab
                    FriendRequestsTabView(
                        requests: friendRequests,
                        onAccept: acceptFriendRequest,
                        onDecline: declineFriendRequest,
                        isLoading: isLoading
                    )
                    .tag(1)
                    
                    // Search Tab
                    SearchTabView(
                        searchQuery: $searchQuery,
                        searchResults: searchResults,
                        onSendRequest: sendFriendRequest,
                        onSearch: performSearch,
                        isLoading: isLoading
                    )
                    .tag(2)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            }
            .navigationTitle("Sosialt")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddFriend = true }) {
                        Image(systemName: "person.badge.plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddFriend) {
                SocialAddFriendView(
                    friendService: friendService,
                    onRequestSent: { loadData() }
                )
            }
            .onAppear {
                loadData()
            }
        }
    }
    
    // MARK: - Data Loading
    private func loadData() {
        Task {
            await MainActor.run { isLoading = true }
            
            do {
                async let friendsTask = friendService.getFriends()
                async let requestsTask = friendService.getFriendRequests()
                
                let (friendsResult, requestsResult) = try await (friendsTask, requestsTask)
                
                await MainActor.run {
                    self.friends = friendsResult
                    self.friendRequests = requestsResult
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    // MARK: - Friend Actions
    private func removeFriend(userId: String) {
        Task {
            do {
                try await friendService.removeFriend(userId: userId)
                await MainActor.run {
                    friends.removeAll { $0.friendId == userId }
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    private func acceptFriendRequest(from userId: String) {
        Task {
            do {
                try await friendService.acceptFriendRequest(from: userId)
                await MainActor.run {
                    // Move from requests to friends
                    if let request = friendRequests.first(where: { $0.friendId == userId }) {
                        friendRequests.removeAll { $0.friendId == userId }
                        friends.append(Friend(
                            userId: request.userId,
                            friendId: request.friendId,
                            friendUsername: request.friendUsername,
                            friendEmail: request.friendEmail,
                            status: .accepted,
                            requestedAt: request.requestedAt,
                            acceptedAt: Date(),
                            currentVO2Max: request.currentVO2Max
                        ))
                    }
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    private func declineFriendRequest(from userId: String) {
        Task {
            do {
                try await friendService.declineFriendRequest(from: userId)
                await MainActor.run {
                    friendRequests.removeAll { $0.friendId == userId }
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    private func sendFriendRequest(to user: User) {
        Task {
            do {
                try await friendService.sendFriendRequest(
                    to: user.id.uuidString,
                    username: user.username,
                    email: user.email
                )
                await MainActor.run {
                    self.errorMessage = "Venneforespørsel sendt til \(user.username)!"
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    private func performSearch() {
        guard !searchQuery.isEmpty else { return }
        
        Task {
            await MainActor.run { isLoading = true }
            
            do {
                let results = try await friendService.searchUsers(query: searchQuery)
                await MainActor.run {
                    self.searchResults = results
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
}

// MARK: - Social Friends Tab View
struct SocialFriendsTabView: View {
    let friends: [Friend]
    let onRemoveFriend: (String) -> Void
    let isLoading: Bool
    
    var body: some View {
        Group {
            if isLoading {
                ProgressView("Laster venner...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if friends.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "person.2.slash")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    
                    Text("Ingen venner ennå")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Text("Søk etter brukere og send venneforespørsler for å komme i gang")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(friends) { friend in
                    FriendRowView(
                        friend: friend,
                        onRemove: { onRemoveFriend(friend.friendId) }
                    )
                }
            }
        }
    }
}

// MARK: - Friend Requests Tab View
struct FriendRequestsTabView: View {
    let requests: [Friend]
    let onAccept: (String) -> Void
    let onDecline: (String) -> Void
    let isLoading: Bool
    
    var body: some View {
        Group {
            if isLoading {
                ProgressView("Laster forespørsler...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if requests.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "envelope.slash")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    
                    Text("Ingen ventende forespørsler")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Text("Når noen sender deg en venneforespørsel, vil den vises her")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(requests) { request in
                    FriendRequestRowView(
                        request: request,
                        onAccept: { onAccept(request.friendId) },
                        onDecline: { onDecline(request.friendId) }
                    )
                }
            }
        }
    }
}

// MARK: - Search Tab View
struct SearchTabView: View {
    @Binding var searchQuery: String
    let searchResults: [User]
    let onSendRequest: (User) -> Void
    let onSearch: () -> Void
    let isLoading: Bool
    
    var body: some View {
        VStack(spacing: 16) {
            // Search Bar
            HStack {
                TextField("Søk etter brukernavn...", text: $searchQuery)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                Button("Søk") {
                    onSearch()
                }
                .buttonStyle(.borderedProminent)
                .disabled(searchQuery.isEmpty)
            }
            .padding(.horizontal)
            
            // Search Results
            Group {
                if isLoading {
                    ProgressView("Søker...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if searchResults.isEmpty && !searchQuery.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary)
                        
                        Text("Ingen brukere funnet")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Text("Prøv et annet brukernavn")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if searchResults.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "person.2")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary)
                        
                        Text("Søk etter brukere")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Text("Skriv et brukernavn for å finne nye venner")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(searchResults) { user in
                        UserSearchRowView(
                            user: user,
                            onSendRequest: { onSendRequest(user) }
                        )
                    }
                }
            }
        }
    }
}

// MARK: - Row Views
struct FriendRowView: View {
    let friend: Friend
    let onRemove: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            // Avatar
            Circle()
                .fill(Color.blue.opacity(0.2))
                .frame(width: 50, height: 50)
                .overlay(
                    Text(String(friend.friendUsername.prefix(1)).uppercased())
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                )
            
            // User Info
            VStack(alignment: .leading, spacing: 4) {
                Text(friend.friendUsername)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                if let vo2Max = friend.currentVO2Max {
                    Text("VO₂ max: \(vo2Max)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                if let acceptedAt = friend.acceptedAt {
                    Text("Venn siden \(acceptedAt.formatted(date: .abbreviated, time: .omitted))")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // Remove Button
            Button(action: onRemove) {
                Image(systemName: "person.badge.minus")
                    .foregroundColor(.red)
            }
        }
        .padding(.vertical, 8)
    }
}

struct FriendRequestRowView: View {
    let request: Friend
    let onAccept: () -> Void
    let onDecline: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            // Avatar
            Circle()
                .fill(Color.orange.opacity(0.2))
                .frame(width: 50, height: 50)
                .overlay(
                    Text(String(request.friendUsername.prefix(1)).uppercased())
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                )
            
            // User Info
            VStack(alignment: .leading, spacing: 4) {
                Text(request.friendUsername)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text("Ønsker å bli venn")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("Sendt \(request.requestedAt.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Action Buttons
            HStack(spacing: 8) {
                Button("Godta") {
                    onAccept()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
                
                Button("Avslå") {
                    onDecline()
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
        .padding(.vertical, 8)
    }
}

struct UserSearchRowView: View {
    let user: User
    let onSendRequest: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            // Avatar
            Circle()
                .fill(Color.green.opacity(0.2))
                .frame(width: 50, height: 50)
                .overlay(
                    Text(String(user.username.prefix(1)).uppercased())
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                )
            
            // User Info
            VStack(alignment: .leading, spacing: 4) {
                Text(user.username)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text("VO₂ max: \(Int(user.currentVO2Max))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Send Request Button
            Button("Send forespørsel") {
                onSendRequest()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Social Add Friend View
struct SocialAddFriendView: View {
    @ObservedObject var friendService: FriendService
    let onRequestSent: () -> Void
    
    @State private var searchQuery = ""
    @State private var searchResults: [User] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                // Search Bar
                HStack {
                    TextField("Søk etter brukernavn...", text: $searchQuery)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    Button("Søk") {
                        performSearch()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(searchQuery.isEmpty)
                }
                .padding(.horizontal)
                
                // Error Alert
                if let errorMessage = errorMessage {
                    SocialErrorAlertView(
                        message: errorMessage,
                        onDismiss: { self.errorMessage = nil }
                    )
                    .padding(.horizontal)
                }
                
                // Search Results
                Group {
                    if isLoading {
                        ProgressView("Søker...")
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if searchResults.isEmpty && !searchQuery.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 48))
                                .foregroundColor(.secondary)
                            
                            Text("Ingen brukere funnet")
                                .font(.headline)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if searchResults.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "person.2")
                                .font(.system(size: 48))
                                .foregroundColor(.secondary)
                            
                            Text("Søk etter brukere")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            Text("Skriv et brukernavn for å finne nye venner")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        List(searchResults) { user in
                            UserSearchRowView(
                                user: user,
                                onSendRequest: { sendRequest(to: user) }
                            )
                        }
                    }
                }
            }
            .navigationTitle("Legg til venn")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Lukk") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func performSearch() {
        guard !searchQuery.isEmpty else { return }
        
        Task {
            await MainActor.run { isLoading = true }
            
            do {
                let results = try await friendService.searchUsers(query: searchQuery)
                await MainActor.run {
                    self.searchResults = results
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    private func sendRequest(to user: User) {
        Task {
            do {
                try await friendService.sendFriendRequest(
                    to: user.id.uuidString,
                    username: user.username,
                    email: user.email
                )
                await MainActor.run {
                    self.errorMessage = "Venneforespørsel sendt til \(user.username)!"
                    onRequestSent()
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
}

// MARK: - Error Alert View
struct SocialErrorAlertView: View {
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
