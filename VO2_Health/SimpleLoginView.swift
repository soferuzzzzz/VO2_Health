import SwiftUI
import Firebase

struct SimpleLoginView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var username = ""
    @State private var isSignUp = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Header
                VStack {
                    Text("VO2 Health")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                    
                    Text(isSignUp ? "Opprett konto" : "Logg inn")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 50)
                
                // Form
                VStack(spacing: 15) {
                    if isSignUp {
                        TextField("Brukernavn", text: $username)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .autocapitalization(.none)
                    }
                    
                    TextField("E-post", text: $email)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    
                    SecureField("Passord", text: $password)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                .padding(.horizontal, 30)
                
                // Action Button
                Button(action: {
                    Task {
                        if isSignUp {
                            await authViewModel.simpleSignUp(email: email, password: password, username: username)
                        } else {
                            await authViewModel.simpleSignIn(email: email, password: password)
                        }
                    }
                }) {
                    HStack {
                        if authViewModel.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(0.8)
                        }
                        
                        Text(isSignUp ? "Opprett konto" : "Logg inn")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                .disabled(authViewModel.isLoading || email.isEmpty || password.isEmpty || (isSignUp && username.isEmpty))
                .padding(.horizontal, 30)
                
                // Toggle Sign Up/In
                Button(action: {
                    isSignUp.toggle()
                    authViewModel.errorMessage = nil
                }) {
                    Text(isSignUp ? "Har du allerede en konto? Logg inn" : "Ny bruker? Opprett konto")
                        .foregroundColor(.blue)
                }
                
                // Error Message
                if let errorMessage = authViewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                }
                
                Spacer()
            }
            .navigationBarHidden(true)
        }
        .onChange(of: authViewModel.isAuthenticated) { isAuthenticated in
            if isAuthenticated {
                print("🎉 User is now authenticated!")
            }
        }
    }
}

#Preview {
    SimpleLoginView(authViewModel: SimpleAuthViewModel())
}
