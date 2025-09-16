import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image("BuffrLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 120)
                
                Text("Buffr Payment Companion")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                Text("Your AI-Powered Financial Assistant")
                    .font(.title2)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                VStack(spacing: 16) {
                    FeatureRow(icon: "wallet.pass.fill", text: "Digital Wallet - Multi-currency wallet with secure transactions")
                    FeatureRow(icon: "qrcode", text: "QR Payments - Send and receive money instantly")
                    FeatureRow(icon: "brain.head.profile", text: "AI Assistant - Get personalized financial insights")
                    FeatureRow(icon: "banknote", text: "Loans & Savings - Apply for loans and manage savings")
                }
                .padding()
                
                Spacer()
                
                Text("Welcome to the future of digital banking in Southern Africa")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
            }
            .padding()
            .navigationTitle("Buffr")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                .frame(width: 30)
            
            Text(text)
                .font(.body)
                .foregroundColor(.primary)
            
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    ContentView()
}
