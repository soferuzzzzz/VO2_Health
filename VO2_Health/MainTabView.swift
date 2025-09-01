import SwiftUI

struct MainTabView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    
    var body: some View {
        TabView {
            HomeView(authViewModel: authViewModel)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Hjem")
                }
            
            TrackView(authViewModel: authViewModel)
                .tabItem {
                    Image(systemName: "timer")
                    Text("Test")
                }
            
            LeaderboardView(authViewModel: authViewModel)
                .tabItem {
                    Image(systemName: "trophy.fill")
                    Text("Toppliste")
                }
            
            SocialView(authViewModel: authViewModel)
                .tabItem {
                    Image(systemName: "person.2.fill")
                    Text("Sosialt")
                }
            
            ProfileView(authViewModel: authViewModel)
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("Profil")
                }
            
            SimpleSettingsView(authViewModel: authViewModel)
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("Innstillinger")
                }
        }
        .accentColor(.blue)
    }
}

#Preview {
    MainTabView(authViewModel: SimpleAuthViewModel())
}
