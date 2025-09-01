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
            VStack(spacing: StyleGuide.Spacing.lg) {
                // Header
                VStack(spacing: StyleGuide.Spacing.sm) {
                    Text("VO2 Health")
                        .font(StyleGuide.Typography.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.primary)
                    
                    Text(isSignUp ? "Opprett konto" : "Logg inn")
                        .font(StyleGuide.Typography.title2)
                        .foregroundColor(AppColors.secondaryText)
                }
                .padding(.top, StyleGuide.Spacing.xxxl)
                
                // Form
                VStack(spacing: StyleGuide.Spacing.md) {
                    if isSignUp {
                        TextField("Brukernavn", text: $username)
                            .textFieldStyle(CustomTextFieldStyle())
                            .autocapitalization(.none)
                    }
                    
                    TextField("E-post", text: $email)
                        .textFieldStyle(CustomTextFieldStyle())
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    
                    SecureField("Passord", text: $password)
                        .textFieldStyle(CustomTextFieldStyle())
                }
                .padding(.horizontal, StyleGuide.Spacing.xl)
                
                // Action Button
                StyleGuide.PrimaryButton(
                    title: isSignUp ? "Opprett konto" : "Logg inn",
                    action: {
                        Task {
                            if isSignUp {
                                await authViewModel.simpleSignUp(email: email, password: password, username: username)
                            } else {
                                await authViewModel.simpleSignIn(email: email, password: password)
                            }
                        }
                    },
                    isLoading: authViewModel.isLoading
                )
                .disabled(email.isEmpty || password.isEmpty || (isSignUp && username.isEmpty))
                .padding(.horizontal, StyleGuide.Spacing.xl)
                
                // Toggle Sign Up/In
                Button(action: {
                    isSignUp.toggle()
                    authViewModel.errorMessage = nil
                }) {
                    Text(isSignUp ? "Har du allerede en konto? Logg inn" : "Ny bruker? Opprett konto")
                        .font(StyleGuide.Typography.body)
                        .foregroundColor(AppColors.primary)
                }
                
                // Error Message
                if let errorMessage = authViewModel.errorMessage {
                    Text(errorMessage)
                        .font(StyleGuide.Typography.body)
                        .foregroundColor(AppColors.error)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, StyleGuide.Spacing.xl)
                }
                
                Spacer()
            }
            .navigationBarHidden(true)
            .background(AppColors.background)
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
