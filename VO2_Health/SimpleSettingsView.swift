import SwiftUI

struct SimpleSettingsView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    
    var body: some View {
        NavigationView {
            List {
                Section("Bruker") {
                    HStack {
                        Text("Brukernavn")
                        Spacer()
                        Text(authViewModel.username.isEmpty ? "Ikke satt" : authViewModel.username)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("VO2 Max")
                        Spacer()
                        Text("\(String(format: "%.1f", authViewModel.currentVO2Max))")
                            .foregroundColor(.secondary)
                    }
                }
                
                Section("Konto") {
                    Button("Logg ut") {
                        authViewModel.signOut()
                    }
                    .foregroundColor(.red)
                }
                
                Section("Om") {
                    HStack {
                        Text("Versjon")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Utviklet av")
                        Spacer()
                        Text("VO2 Health Team")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Innstillinger")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    SimpleSettingsView(authViewModel: SimpleAuthViewModel())
}
