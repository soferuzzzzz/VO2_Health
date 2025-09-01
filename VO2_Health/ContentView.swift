import SwiftUI
import Firebase

struct ContentView: View {
    @StateObject private var simpleAuth = SimpleAuthViewModel()
    
    var body: some View {
        Group {
            if simpleAuth.isAuthenticated {
                MainTabView(authViewModel: simpleAuth)
            } else {
                SimpleLoginView(authViewModel: simpleAuth)
            }
        }
        .onAppear {
            // Check if user is already signed in using the authViewModel
            if simpleAuth.isAuthenticated {
                print("✅ User is already authenticated")
            }
        }
    }
}

#Preview {
    ContentView()
}

