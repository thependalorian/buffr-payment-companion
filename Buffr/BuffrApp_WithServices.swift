import SwiftUI
import CoreData

@main
struct BuffrApp: App {
    let persistenceController = PersistenceController.shared
    
    // Service instances - these will be available once files are added to Xcode project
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
    @State private var titleOpacity: Double = 0.0
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.0, green: 0.7, blue: 0.85),
                    Color(red: 0.0, green: 0.5, blue: 0.7)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Buffr Logo
                Image(systemName: "banknote.circle.fill")
                    .font(.system(size: 120))
                    .foregroundColor(.white)
                    .scaleEffect(logoScale)
                    .opacity(logoOpacity)
                
                // App Title
                VStack(spacing: 8) {
                    Text("Buffr")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("Payment Companion")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                }
                .opacity(titleOpacity)
            }
        }
        .onAppear {
            // Animate logo
            withAnimation(.easeOut(duration: 0.8)) {
                logoScale = 1.0
                logoOpacity = 1.0
            }
            
            // Animate title
            withAnimation(.easeOut(duration: 0.6).delay(0.3)) {
                titleOpacity = 1.0
            }
            
            // Hide splash screen after delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    showSplash = false
                }
            }
        }
    }
}

// MARK: - Authentication View
struct AuthenticationView: View {
    @EnvironmentObject var authService: AuthenticationService
    @State private var username = ""
    @State private var password = ""
    @State private var showingSignUp = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                // Header
                VStack(spacing: 16) {
                    Image(systemName: "banknote.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                    
                    Text("Welcome to Buffr")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text("Your Financial Companion")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .padding(.top, 40)
                
                Spacer()
                
                // Login Form
                VStack(spacing: 20) {
                    // Username Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Username")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.primary)
                        
                        TextField("Enter your username", text: $username)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                    }
                    
                    // Password Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Password")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.primary)
                        
                        SecureField("Enter your password", text: $password)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    
                    // Login Button
                    Button(action: {
                        authService.login(username: username, password: password)
                    }) {
                        HStack {
                            if authService.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.8)
                            }
                            Text("Sign In")
                                .font(.system(size: 18, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color(red: 0.0, green: 0.7, blue: 0.85))
                        .cornerRadius(12)
                    }
                    .disabled(authService.isLoading || username.isEmpty || password.isEmpty)
                    
                    // Demo Login Button
                    Button("Demo Login") {
                        authService.login(username: "demo", password: "demo")
                    }
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                }
                .padding(.horizontal, 30)
                
                Spacer()
                
                // Sign Up Link
                HStack {
                    Text("Don't have an account?")
                        .foregroundColor(.secondary)
                    
                    Button("Sign Up") {
                        showingSignUp = true
                    }
                    .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                    .font(.system(size: 16, weight: .medium))
                }
                .padding(.bottom, 30)
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showingSignUp) {
            SignUpView()
        }
    }
}

// MARK: - Sign Up View
struct SignUpView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Create Account")
                    .font(.system(size: 28, weight: .bold))
                    .padding(.top, 20)
                
                VStack(spacing: 16) {
                    TextField("Username", text: $username)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    TextField("Email", text: $email)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    
                    SecureField("Password", text: $password)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    SecureField("Confirm Password", text: $confirmPassword)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                .padding(.horizontal, 30)
                
                Button("Create Account") {
                    // Handle sign up
                    presentationMode.wrappedValue.dismiss()
                }
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color(red: 0.0, green: 0.7, blue: 0.85))
                .cornerRadius(12)
                .padding(.horizontal, 30)
                
                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Cancel") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    @EnvironmentObject var buffrPointsService: BuffrPointsService
    @State private var selectedTab = 0
    @State private var showingFloatingAction = false
    
    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                // Home Tab
                HomeDashboardView()
                    .tabItem {
                        Image(systemName: "house.fill")
                        Text("Home")
                    }
                    .tag(0)
                
                // Wallet Tab
                WalletView()
                    .tabItem {
                        Image(systemName: "creditcard.fill")
                        Text("Wallet")
                    }
                    .tag(1)
                
                // Transactions Tab
                TransactionHistoryView()
                    .tabItem {
                        Image(systemName: "list.bullet")
                        Text("Transactions")
                    }
                    .tag(2)
                
                // AI Tab
                AIChatAssistantView()
                    .tabItem {
                        Image(systemName: "brain.head.profile")
                        Text("AI")
                    }
                    .tag(3)
                
                // Points Tab
                BuffrPointsView()
                    .tabItem {
                        Image(systemName: "star.fill")
                        Text("Points")
                    }
                    .tag(4)
                
                // More Tab
                SettingsView()
                    .tabItem {
                        Image(systemName: "ellipsis.circle.fill")
                        Text("More")
                    }
                    .tag(5)
            }
            .accentColor(Color(red: 0.0, green: 0.7, blue: 0.85))
            
            // Floating Action Button
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button(action: {
                        showingFloatingAction = true
                    }) {
                        Image(systemName: "plus")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 56, height: 56)
                            .background(Color(red: 0.0, green: 0.7, blue: 0.85))
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 100) // Above tab bar
                }
            }
        }
        .sheet(isPresented: $showingFloatingAction) {
            FloatingActionSheet()
        }
    }
}

// MARK: - Home Dashboard
struct HomeDashboardView: View {
    @EnvironmentObject var authService: AuthenticationService
    @EnvironmentObject var buffrPointsService: BuffrPointsService
    @EnvironmentObject var walletService: WalletService
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Welcome Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text(greetingText)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.primary)
                        
                        Text("Ready to manage your finances?")
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    
                    // Buffr Points Card
                    BuffrPointsCard()
                        .padding(.horizontal, 20)
                    
                    // Balance Card
                    BalanceCard()
                        .padding(.horizontal, 20)
                    
                    // Quick Actions
                    QuickActionsGrid()
                        .padding(.horizontal, 20)
                    
                    // AI Insights Card
                    AIInsightsCard()
                        .padding(.horizontal, 20)
                    
                    // Recent Transactions
                    RecentTransactionsCard()
                        .padding(.horizontal, 20)
                }
                .padding(.bottom, 20)
            }
            .navigationBarHidden(true)
        }
    }
    
    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        case 17..<22: return "Good Evening"
        default: return "Good Night"
        }
    }
}

// MARK: - Supporting Views
struct BuffrPointsCard: View {
    @EnvironmentObject var buffrPointsService: BuffrPointsService
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                Text("Buffr Points")
                    .font(.system(size: 18, weight: .semibold))
                Spacer()
                Text("Level \(buffrPointsService.currentLevel)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
            }
            
            HStack {
                Text("\(buffrPointsService.currentPoints)")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                
                Spacer()
                
                Button("Earn More") {
                    // Handle earn more points
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

struct BalanceCard: View {
    @EnvironmentObject var walletService: WalletService
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "creditcard.fill")
                    .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                Text("Total Balance")
                    .font(.system(size: 18, weight: .semibold))
                Spacer()
            }
            
            Text("N$ \(walletService.totalBalance, specifier: "%.2f")")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.primary)
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

struct QuickActionsGrid: View {
    let actions = [
        ("Send Money", "arrow.up.circle.fill", Color.green),
        ("Scan QR", "qrcode.viewfinder", Color.blue),
        ("Pay Bills", "doc.text.fill", Color.orange),
        ("Tax Calculator", "calculator.fill", Color.purple)
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.system(size: 20, weight: .semibold))
                .padding(.horizontal, 4)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                ForEach(actions, id: \.0) { action in
                    Button(action: {
                        // Handle action
                    }) {
                        VStack(spacing: 8) {
                            Image(systemName: action.1)
                                .font(.system(size: 24))
                                .foregroundColor(action.2)
                            
                            Text(action.0)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.primary)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 80)
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    }
                }
            }
        }
    }
}

struct AIInsightsCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                Text("AI Insights")
                    .font(.system(size: 18, weight: .semibold))
                Spacer()
            }
            
            Text("You've saved 15% more this month compared to last month. Great job!")
                .font(.system(size: 16))
                .foregroundColor(.secondary)
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

struct RecentTransactionsCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Transactions")
                    .font(.system(size: 18, weight: .semibold))
                Spacer()
                Button("View All") {
                    // Handle view all
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
            }
            
            VStack(spacing: 8) {
                TransactionRow(amount: -150.00, description: "Grocery Store", time: "2 hours ago")
                TransactionRow(amount: 2500.00, description: "Salary", time: "1 day ago")
                TransactionRow(amount: -25.00, description: "Coffee Shop", time: "2 days ago")
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

struct TransactionRow: View {
    let amount: Double
    let description: String
    let time: String
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(description)
                    .font(.system(size: 16, weight: .medium))
                Text(time)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(amount < 0 ? "-N$ \(abs(amount), specifier: "%.2f")" : "+N$ \(amount, specifier: "%.2f")")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(amount < 0 ? .red : .green)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Floating Action Sheet
struct FloatingActionSheet: View {
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Quick Actions")
                    .font(.system(size: 24, weight: .bold))
                    .padding(.top, 20)
                
                VStack(spacing: 16) {
                    ActionButton(title: "Send Money", icon: "arrow.up.circle.fill", color: .green) {
                        presentationMode.wrappedValue.dismiss()
                    }
                    
                    ActionButton(title: "Scan QR Code", icon: "qrcode.viewfinder", color: .blue) {
                        presentationMode.wrappedValue.dismiss()
                    }
                    
                    ActionButton(title: "Pay Bills", icon: "doc.text.fill", color: .orange) {
                        presentationMode.wrappedValue.dismiss()
                    }
                    
                    ActionButton(title: "Tax Calculator", icon: "calculator.fill", color: .purple) {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                .padding(.horizontal, 30)
                
                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Cancel") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
}

struct ActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(color)
                    .frame(width: 30)
                
                Text(title)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 16))
                    .foregroundColor(.secondary)
            }
            .padding(20)
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
    }
}

// MARK: - Placeholder Views
struct WalletView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("Wallet")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text("Wallet features coming soon...")
                    .foregroundColor(.secondary)
            }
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
                Text("Transaction history coming soon...")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Transactions")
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
                Text("Points system coming soon...")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Points")
        }
    }
}

struct SettingsView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("Settings")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text("Settings coming soon...")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("More")
        }
    }
}
