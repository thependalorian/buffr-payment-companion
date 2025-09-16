import SwiftUI
import CoreData

@main
struct BuffrApp: App {
    let persistenceController = PersistenceController.shared
    @StateObject private var authService = AuthenticationService()
    @StateObject private var walletService = WalletService()
    @StateObject private var aiService = AIService()
    @StateObject private var taxService = TaxService()
    @StateObject private var buffrPointsService = BuffrPointsService()
    @StateObject private var fineractService = FineractAPIService()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(authService)
                .environmentObject(walletService)
                .environmentObject(aiService)
                .environmentObject(taxService)
                .environmentObject(buffrPointsService)
                .environmentObject(fineractService)
                .preferredColorScheme(.light) // Force light mode for consistent design
        }
    }
}

// MARK: - Root View with Authentication Flow
struct RootView: View {
    @EnvironmentObject var authService: AuthenticationService
    @State private var showSplash = true
    
    var body: some View {
        ZStack {
            if showSplash {
                SplashScreenView(showSplash: $showSplash)
            } else if authService.isAuthenticated {
                MainTabView()
            } else {
                AuthenticationView()
            }
        }
        .animation(.easeInOut(duration: 0.5), value: authService.isAuthenticated)
        .animation(.easeInOut(duration: 0.5), value: showSplash)
    }
}

// MARK: - Splash Screen
struct SplashScreenView: View {
    @Binding var showSplash: Bool
    @State private var logoScale: CGFloat = 0.5
    @State private var logoOpacity: Double = 0.0
    
    var body: some View {
        ZStack {
            // Buffr Primary Gradient Background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.0, green: 0.71, blue: 0.85), // #00B4D8
                    Color(red: 0.0, green: 0.47, blue: 0.71)  // #0077B6
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Buffr Logo with Animation
                Image("BuffrLogo")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 120, height: 120)
                    .foregroundColor(.white)
                    .scaleEffect(logoScale)
                    .opacity(logoOpacity)
                
                // App Title
                VStack(spacing: 8) {
                    Text("Buffr")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("AI-Powered Financial Companion")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                }
                .opacity(logoOpacity)
            }
        }
        .onAppear {
            // Animate logo entrance
            withAnimation(.easeOut(duration: 1.0)) {
                logoScale = 1.0
                logoOpacity = 1.0
            }
            
            // Hide splash after animation
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    showSplash = false
                }
            }
        }
    }
}

// MARK: - Main Tab View with Comprehensive Features
struct MainTabView: View {
    @EnvironmentObject var buffrPointsService: BuffrPointsService
    @State private var selectedTab = 0
    @State private var showFloatingAction = false
    
    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                // Home Dashboard Tab
                HomeDashboardView()
                    .tabItem {
                        Image(systemName: selectedTab == 0 ? "house.fill" : "house")
                        Text("Home")
                    }
                    .tag(0)
                
                // Wallet & Payments Tab
                WalletView()
                    .tabItem {
                        Image(systemName: selectedTab == 1 ? "creditcard.fill" : "creditcard")
                        Text("Wallet")
                    }
                    .tag(1)
                
                // Transactions Tab
                TransactionHistoryView()
                    .tabItem {
                        Image(systemName: selectedTab == 2 ? "list.bullet.rectangle.fill" : "list.bullet.rectangle")
                        Text("Transactions")
                    }
                    .tag(2)
                
                // AI Companion Tab
                AICompanionView()
                    .tabItem {
                        Image(systemName: selectedTab == 3 ? "brain.head.profile.fill" : "brain.head.profile")
                        Text("AI")
                    }
                    .tag(3)
                
                // Buffr Points & Gamification Tab
                BuffrPointsView()
                    .tabItem {
                        Image(systemName: selectedTab == 4 ? "star.fill" : "star")
                        Text("Points")
                    }
                    .tag(4)
                
                // More/Settings Tab
                MoreView()
                    .tabItem {
                        Image(systemName: selectedTab == 5 ? "ellipsis.circle.fill" : "ellipsis.circle")
                        Text("More")
                    }
                    .tag(5)
            }
            .accentColor(Color(red: 0.0, green: 0.71, blue: 0.85)) // Buffr Primary Color
            
            // Floating Action Button
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    
                    Button(action: {
                        showFloatingAction = true
                    }) {
                        Image(systemName: "plus")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 56, height: 56)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 0.0, green: 0.71, blue: 0.85),
                                        Color(red: 0.0, green: 0.47, blue: 0.71)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 100) // Above tab bar
                }
            }
        }
        .sheet(isPresented: $showFloatingAction) {
            FloatingActionSheet(selectedTab: $selectedTab, isPresented: $showFloatingAction)
        }
    }
}

// MARK: - Floating Action Sheet
struct FloatingActionSheet: View {
    @Binding var selectedTab: Int
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Text("Quick Actions")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text("Choose what you'd like to do")
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                }
                .padding(.top, 20)
                
                // Quick Action Buttons
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                    QuickActionCard(
                        icon: "paperplane.fill",
                        title: "Send Money",
                        subtitle: "Transfer to contacts",
                        color: Color(red: 0.0, green: 0.71, blue: 0.85)
                    ) {
                        selectedTab = 1 // Wallet tab
                        isPresented = false
                    }
                    
                    QuickActionCard(
                        icon: "qrcode.viewfinder",
                        title: "Scan QR",
                        subtitle: "Pay with QR code",
                        color: Color.orange
                    ) {
                        // Navigate to QR scanner
                        isPresented = false
                    }
                    
                    QuickActionCard(
                        icon: "doc.text.fill",
                        title: "Pay Bills",
                        subtitle: "Utility bills",
                        color: Color(red: 0.0, green: 0.78, blue: 0.32)
                    ) {
                        // Navigate to bill payment
                        isPresented = false
                    }
                    
                    QuickActionCard(
                        icon: "chart.bar.fill",
                        title: "Tax Calculator",
                        subtitle: "NAMRA tax tools",
                        color: Color.purple
                    ) {
                        // Navigate to tax calculator
                        isPresented = false
                    }
                }
                .padding(.horizontal, 20)
                
                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        isPresented = false
                    }
                    .foregroundColor(Color(red: 0.0, green: 0.71, blue: 0.85))
                }
            }
        }
    }
}

// MARK: - Quick Action Card
struct QuickActionCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 32, weight: .medium))
                    .foregroundColor(color)
                
                VStack(spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 120)
            .background(Color(.systemGray6))
            .cornerRadius(16)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Home Dashboard View
struct HomeDashboardView: View {
    @EnvironmentObject var walletService: WalletService
    @EnvironmentObject var buffrPointsService: BuffrPointsService
    @EnvironmentObject var aiService: AIService
    @State private var currentBalance: Double = 2450.00
    @State private var buffrPoints: Int = 1250
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header Section with Greeting
                    VStack(spacing: 16) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(greetingText)
                                    .font(.title2)
                                    .foregroundColor(.secondary)
                                Text("Welcome back!")
                                    .font(.largeTitle)
                                    .fontWeight(.bold)
                            }
                            Spacer()
                            Button(action: {
                                print("Notifications tapped")
                            }) {
                                Image(systemName: "bell")
                                    .font(.title2)
                                    .foregroundColor(.primary)
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // Buffr Points Card
                    BuffrPointsCard(points: buffrPoints)
                        .padding(.horizontal)
                    
                    // Balance Card with Gradient
                    VStack(spacing: 16) {
                        Text("Total Balance")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.9))
                        Text("N$\(String(format: "%.2f", currentBalance))")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(.white)
                        
                        HStack(spacing: 20) {
                            Button("Send Money") {
                                print("Send Money tapped")
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            
                            Button("Receive") {
                                print("Receive tapped")
                            }
                            .buttonStyle(SecondaryButtonStyle())
                        }
                    }
                    .padding()
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red: 0.0, green: 0.71, blue: 0.85),
                                Color(red: 0.0, green: 0.47, blue: 0.71)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(20)
                    .padding(.horizontal)
                    
                    // Quick Actions Grid
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Quick Actions")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 16) {
                            QuickActionButton(icon: "qrcode", title: "Scan QR", action: {
                                print("Scan QR tapped")
                            })
                            QuickActionButton(icon: "creditcard", title: "Pay Bills", action: {
                                print("Pay Bills tapped")
                            })
                            QuickActionButton(icon: "chart.bar", title: "Analytics", action: {
                                print("Analytics tapped")
                            })
                            QuickActionButton(icon: "doc.text", title: "Tax Tools", action: {
                                print("Tax Tools tapped")
                            })
                        }
                        .padding(.horizontal)
                    }
                    
                    // AI Insights Card
                    AIInsightsCard()
                        .padding(.horizontal)
                    
                    // Recent Transactions
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Recent Transactions")
                                .font(.headline)
                            Spacer()
                            Button("See All") {
                                print("See All tapped")
                            }
                            .font(.subheadline)
                            .foregroundColor(Color(red: 0.0, green: 0.71, blue: 0.85))
                        }
                        .padding(.horizontal)
                        
                        VStack(spacing: 12) {
                            TransactionRow(icon: "arrow.up.right", title: "Sent to Alice", amount: "-N$50.00", time: "2 hours ago", color: .red)
                            TransactionRow(icon: "arrow.down.left", title: "Received from Bob", amount: "+N$25.00", time: "1 day ago", color: .green)
                            TransactionRow(icon: "creditcard", title: "Bill Payment", amount: "-N$120.00", time: "2 days ago", color: .orange)
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.large)
            .background(Color(.systemGray6))
        }
    }
    
    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning!"
        case 12..<17: return "Good afternoon!"
        case 17..<22: return "Good evening!"
        default: return "Good night!"
        }
    }
}

// MARK: - Buffr Points Card
struct BuffrPointsCard: View {
    let points: Int
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text("Buffr Points")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text("\(points)")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(Color(red: 0.0, green: 0.71, blue: 0.85))
                
                Text("Earn more by using Buffr!")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: {
                print("View rewards tapped")
            }) {
                Text("Rewards")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red: 1.0, green: 0.85, blue: 0.0), // Gold
                                Color(red: 1.0, green: 0.65, blue: 0.0)  // Dark Gold
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(12)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

// MARK: - AI Insights Card
struct AIInsightsCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .font(.title2)
                    .foregroundColor(Color(red: 0.61, green: 0.16, blue: 0.69)) // Purple
                
                Text("AI Insights")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            Text("You've saved N$150 this month by following AI recommendations!")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Button(action: {
                print("View insights tapped")
            }) {
                Text("View Full Report")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(red: 0.0, green: 0.71, blue: 0.85))
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Transaction Row
struct TransactionRow: View {
    let icon: String
    let title: String
    let amount: String
    let time: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.1))
                .cornerRadius(20)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(time)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(amount)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(amount.hasPrefix("+") ? .green : .primary)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

// MARK: - Quick Action Button
struct QuickActionButton: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(Color(red: 0.0, green: 0.71, blue: 0.85))
                Text(title)
                    .font(.caption)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 80)
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Button Styles
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(Color.white.opacity(0.2))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white, lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(Color.clear)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white, lineWidth: 2)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Placeholder Views (These will be replaced with actual implementations)
struct WalletView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("Wallet")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Your wallet and cards will appear here")
                    .font(.title2)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Wallet")
        }
    }
}

struct TransactionHistoryView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("Transaction History")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Your transaction history will appear here")
                    .font(.title2)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Transactions")
        }
    }
}

struct AICompanionView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("AI Companion")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Your AI financial assistant will appear here")
                    .font(.title2)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                Spacer()
            }
            .padding()
            .navigationTitle("AI Assistant")
        }
    }
}

struct BuffrPointsView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("Buffr Points")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Your gamification and rewards will appear here")
                    .font(.title2)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Points")
        }
    }
}

struct MoreView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("More")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Settings and additional features will appear here")
                    .font(.title2)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                Spacer()
            }
            .padding()
            .navigationTitle("More")
        }
    }
}