import SwiftUI

struct MainTabView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(authViewModel: authViewModel, selectedTab: $selectedTab)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Hjem")
                }
                .tag(0)
            
            TrackView(authViewModel: authViewModel)
                .tabItem {
                    Image(systemName: "timer")
                    Text("Test")
                }
                .tag(1)
            
            LeaderboardView(authViewModel: authViewModel)
                .tabItem {
                    Image(systemName: "trophy.fill")
                    Text("Toppliste")
                }
                .tag(2)
            
            TrainingProgramsView(authViewModel: authViewModel)
                .tabItem {
                    Image(systemName: "dumbbell.fill")
                    Text("Trening")
                }
                .tag(3)
            
            ProfileView(authViewModel: authViewModel)
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("Profil")
                }
                .tag(4)
        }
        .accentColor(AppColors.primary)
    }
}

#Preview {
    MainTabView(authViewModel: SimpleAuthViewModel())
}
