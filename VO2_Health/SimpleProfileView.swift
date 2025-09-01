import SwiftUI

struct SimpleProfileView: View {
    @ObservedObject var authViewModel: SimpleAuthViewModel
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Profile Header
                VStack(spacing: 16) {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    Text(authViewModel.username.isEmpty ? "Bruker" : authViewModel.username)
                        .font(.title)
                        .bold()
                    
                    Text("VO2 Max: \(String(format: "%.1f", authViewModel.currentVO2Max))")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .padding()
                
                // Stats
                VStack(spacing: 16) {
                    HStack {
                        VStack {
                            Text("\(authViewModel.workoutHistory.count)")
                                .font(.title2)
                                .bold()
                            Text("Tester")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        
                        Divider()
                        
                        VStack {
                            Text("\(String(format: "%.1f", authViewModel.currentVO2Max))")
                                .font(.title2)
                                .bold()
                            Text("VO2 Max")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Sign Out Button
                Button("Logg ut") {
                    authViewModel.signOut()
                }
                .buttonStyle(.borderedProminent)
                .foregroundColor(.red)
                .padding()
            }
            .navigationTitle("Profil")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    SimpleProfileView(authViewModel: SimpleAuthViewModel())
}
