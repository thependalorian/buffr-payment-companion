import SwiftUI
import Combine

struct ContentView: View {
    @StateObject private var onboardingService = OnboardingService.shared
    @State private var selectedTab = 0
    @State private var showingAI = false
    @State private var showingWallet = false
    @State private var showingPayments = false
    @State private var showingTax = false
    @State private var showingGroupWallet = false
    
    var body: some View {
        Group {
            if onboardingService.isOnboardingCompleted {
                // Main App
                TabView(selection: $selectedTab) {
                    // Home Tab
                    HomeView(
                        showingAI: $showingAI,
                        showingWallet: $showingWallet,
                        showingPayments: $showingPayments,
                        showingTax: $showingTax,
                        showingGroupWallet: $showingGroupWallet
                    )
                    .tabItem {
                        Image(systemName: "house.fill")
                        Text("Home")
                    }
                    .tag(0)
                    
                    // Wallet Tab
                    WalletDemoView()
                    .tabItem {
                        Image(systemName: "creditcard.fill")
                        Text("Wallet")
                    }
                    .tag(1)
                    
                    // Group Wallet Tab
                    GroupWalletView()
                    .tabItem {
                        Image(systemName: "person.3.fill")
                        Text("Groups")
                    }
                    .tag(2)
                    
                    // AI Tab
                    AIDemoView()
                    .tabItem {
                        Image(systemName: "brain.head.profile")
                        Text("AI")
                    }
                    .tag(3)
                    
                    // Payments Tab
                    PaymentsDemoView()
                    .tabItem {
                        Image(systemName: "arrow.left.arrow.right")
                        Text("Payments")
                    }
                    .tag(4)
                    
                    // More Tab
                    MoreDemoView()
                    .tabItem {
                        Image(systemName: "ellipsis.circle.fill")
                        Text("More")
                    }
                    .tag(5)
                }
                .accentColor(Color(red: 0.0, green: 0.7, blue: 0.85))
            } else {
                // Onboarding Flow
                OnboardingFlowView()
            }
        }
        .onAppear {
            // Check onboarding status
            onboardingService.checkOnboardingStatus()
        }
    }
}

// MARK: - Home View
struct HomeView: View {
    @Binding var showingAI: Bool
    @Binding var showingWallet: Bool
    @Binding var showingPayments: Bool
    @Binding var showingTax: Bool
    @Binding var showingGroupWallet: Bool
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: .buffrSpacingL) {
                    // Welcome Header
                    headerSection
                    
                    // Balance Card
                    BalanceCard()
                        .padding(.horizontal, .buffrSpacingM)
                    
                    // Quick Actions
                    QuickActionsGrid(
                        showingAI: $showingAI,
                        showingWallet: $showingWallet,
                        showingPayments: $showingPayments,
                        showingTax: $showingTax,
                        showingGroupWallet: $showingGroupWallet
                    )
                    .padding(.horizontal, .buffrSpacingM)
                    
                    // Features List
                    FeaturesList()
                        .padding(.horizontal, .buffrSpacingM)
                    
                    // Recent Activity
                    RecentActivityCard()
                        .padding(.horizontal, .buffrSpacingM)
                }
                .padding(.bottom, .buffrSpacingL)
            }
            .background(Color.buffrBackground)
            .navigationTitle("Buffr")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingS) {
            Text(greetingText)
                .font(.buffrTitle2)
                .foregroundColor(.buffrText)
            
            Text("Ready to manage your finances?")
                .font(.buffrBody)
                .foregroundColor(.buffrTextSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, .buffrSpacingM)
        .padding(.top, .buffrSpacingS)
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

// MARK: - Balance Card
struct BalanceCard: View {
    @State private var balance: Double = 2500.0
    
    var body: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            HStack {
                Image(systemName: "creditcard.fill")
                    .foregroundColor(.buffrPrimary)
                    .font(.title2)
                Text("Total Balance")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrTextSecondary)
                Spacer()
                Button("Refresh") {
                    // Simulate balance refresh
                    withAnimation(.easeInOut(duration: 0.5)) {
                        balance = Double.random(in: 2000...3000)
                    }
                }
                .font(.buffrCaption1)
                .foregroundColor(.buffrPrimary)
            }
            
            Text("N$ \(balance, specifier: "%.2f")")
                .font(.buffrLargeTitle)
                .foregroundColor(.buffrText)
            
            HStack {
                Image(systemName: "arrow.up.right")
                    .foregroundColor(.buffrSuccess)
                    .font(.caption)
                Text("+2.5% this month")
                    .font(.buffrCaption1)
                    .foregroundColor(.buffrSuccess)
            }
        }
        .padding(.buffrSpacingL)
        .background(Color.buffrSurface)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
    }
}

// MARK: - Quick Actions Grid
struct QuickActionsGrid: View {
    @Binding var showingAI: Bool
    @Binding var showingWallet: Bool
    @Binding var showingPayments: Bool
    @Binding var showingTax: Bool
    @Binding var showingGroupWallet: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            Text("Quick Actions")
                .font(.buffrHeadline)
                .foregroundColor(.buffrText)
                .padding(.horizontal, .buffrSpacingXS)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: .buffrSpacingM) {
                ActionButton(
                    title: "Send Money",
                    icon: "arrow.up.right",
                    color: .buffrPrimary
                ) {
                    showingPayments = true
                }
                
                ActionButton(
                    title: "Group Wallet",
                    icon: "person.3.fill",
                    color: .buffrSecondary
                ) {
                    showingGroupWallet = true
                }
                
                ActionButton(
                    title: "AI Assistant",
                    icon: "brain.head.profile",
                    color: .buffrAccent
                ) {
                    showingAI = true
                }
                
                ActionButton(
                    title: "My Wallet",
                    icon: "creditcard.fill",
                    color: .buffrSuccess
                ) {
                    showingWallet = true
                }
                
                ActionButton(
                    title: "Tax Calculator",
                    icon: "calculator.fill",
                    color: .orange
                ) {
                    showingTax = true
                }
            }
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
            VStack(spacing: .buffrSpacingS) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                Text(title)
                    .font(.buffrCaption1)
                    .foregroundColor(.buffrText)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 80)
            .background(Color.buffrSurface)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
        }
    }
}

// MARK: - Features List
struct FeaturesList: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Features")
                .font(.system(size: 20, weight: .semibold))
                .padding(.horizontal, 4)
            
            VStack(spacing: 8) {
                FeatureRow(icon: "wallet.pass.fill", text: "Digital Wallet - Multi-currency wallet with secure transactions")
                FeatureRow(icon: "person.3.fill", text: "Group Wallet - Split bills and share expenses with friends")
                FeatureRow(icon: "qrcode", text: "QR Payments - Send and receive money instantly")
                FeatureRow(icon: "brain.head.profile", text: "AI Assistant - Get personalized financial insights")
                FeatureRow(icon: "banknote", text: "Loans & Savings - Apply for loans and manage savings")
                FeatureRow(icon: "chart.line.uptrend.xyaxis", text: "Tax Calculator - NAMRA tax calculation and filing")
                FeatureRow(icon: "star.fill", text: "Buffr Points - Gamified financial wellness rewards")
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}


// MARK: - Recent Activity Card
struct RecentActivityCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Activity")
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

// MARK: - Demo Views
struct WalletDemoView: View {
    @StateObject private var biometricService = BiometricPaymentService.shared
    @State private var balance: Double = 2500.0
    @State private var showingAddMoney = false
    @State private var showingBiometricConfirmation = false
    @State private var isWalletUnlocked = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                if isWalletUnlocked {
                    // Balance Display
                    VStack(spacing: 16) {
                        Text("Wallet Balance")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("N$ \(balance, specifier: "%.2f")")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                    }
                    .padding(30)
                    .background(Color(.systemBackground))
                    .cornerRadius(20)
                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                } else {
                    // Locked Wallet Display
                    VStack(spacing: 16) {
                        Image(systemName: "lock.shield.fill")
                            .font(.system(size: 48))
                            .foregroundColor(.gray)
                        
                        Text("Wallet Locked")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("Use \(biometricService.biometricDisplayName) to access your wallet")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(30)
                    .background(Color(.systemBackground))
                    .cornerRadius(20)
                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                }
                
                // Action Buttons
                VStack(spacing: 16) {
                    if isWalletUnlocked {
                        Button("Add Money") {
                            showingAddMoney = true
                        }
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color(red: 0.0, green: 0.7, blue: 0.85))
                        .cornerRadius(12)
                        
                        Button("Withdraw") {
                            // Demo withdrawal
                            withAnimation(.easeInOut(duration: 0.5)) {
                                balance -= 100
                            }
                        }
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(red: 0.0, green: 0.7, blue: 0.85), lineWidth: 2)
                        )
                    } else {
                        Button("Unlock Wallet") {
                            if biometricService.canUseBiometric {
                                showingBiometricConfirmation = true
                            } else {
                                isWalletUnlocked = true
                            }
                        }
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color(red: 0.0, green: 0.7, blue: 0.85))
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 20)
                
                Spacer()
            }
            .padding(20)
            .navigationTitle("Wallet")
        }
        .sheet(isPresented: $showingAddMoney) {
            AddMoneyView(balance: $balance)
        }
        .fullScreenCover(isPresented: $showingBiometricConfirmation) {
            WalletAccessConfirmationView(
                onSuccess: {
                    isWalletUnlocked = true
                },
                onFailure: { error in
                    // Handle biometric failure
                    print("Wallet access failed: \(error.localizedDescription)")
                }
            )
        }
    }
}

struct AddMoneyView: View {
    @Binding var balance: Double
    @Environment(\.presentationMode) var presentationMode
    @State private var amount = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Text("Add Money to Wallet")
                    .font(.title2)
                    .fontWeight(.bold)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Amount (NAD)")
                        .font(.headline)
                    
                    TextField("Enter amount", text: $amount)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.decimalPad)
                }
                
                Button("Add N$ \(amount.isEmpty ? "0" : amount)") {
                    if let amountValue = Double(amount) {
                        balance += amountValue
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color(red: 0.0, green: 0.7, blue: 0.85))
                .cornerRadius(12)
                .disabled(amount.isEmpty)
                
                Spacer()
            }
            .padding(30)
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Cancel") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
}

struct AIDemoView: View {
    @State private var messages: [String] = ["Hello! I'm your Buffr AI Assistant. How can I help you with your finances today?"]
    @State private var currentMessage = ""
    @State private var isLoading = false
    @State private var deepSeekService: DeepSeekService
    @State private var cancellables = Set<AnyCancellable>()
    
    init() {
        // Initialize with the API key from the PRP
        let apiKey = "sk-fba9622dfe0d4ef4b9459444fc4df127"
        _deepSeekService = State(initialValue: DeepSeekService(apiKey: apiKey))
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Messages
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(messages.indices, id: \.self) { index in
                            HStack {
                                if index % 2 == 0 {
                                    // AI Message
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Buffr AI")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                        Text(messages[index])
                                            .padding(12)
                                            .background(Color(.systemGray6))
                                            .cornerRadius(12)
                                    }
                                    Spacer()
                                } else {
                                    // User Message
                                    Spacer()
                                    Text(messages[index])
                                        .padding(12)
                                        .background(Color(red: 0.0, green: 0.7, blue: 0.85))
                                        .foregroundColor(.white)
                                        .cornerRadius(12)
                                }
                            }
                        }
                        
                        if isLoading {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Buffr AI")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text("Typing...")
                                        .padding(12)
                                        .background(Color(.systemGray6))
                                        .cornerRadius(12)
                                }
                                Spacer()
                            }
                        }
                    }
                    .padding()
                }
                
                // Input
                HStack {
                    TextField("Ask me anything...", text: $currentMessage)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    Button("Send") {
                        sendMessage()
                    }
                    .disabled(currentMessage.isEmpty || isLoading)
                }
                .padding()
            }
            .navigationTitle("AI Assistant")
        }
    }
    
    private func sendMessage() {
        let userMessage = currentMessage
        messages.append(userMessage)
        currentMessage = ""
        isLoading = true
        
        // Use real DeepSeek API
        deepSeekService.sendMessage(userMessage)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [self] completion in
                    isLoading = false
                    if case .failure(let error) = completion {
                        // Fallback to a helpful message if API fails
                        let fallbackMessage = "I apologize, but I'm having trouble connecting right now. Please try again in a moment. In the meantime, I can help you with general financial advice for Namibia, including budgeting, savings, and tax optimization strategies."
                        messages.append(fallbackMessage)
                        print("DeepSeek API Error: \(error)")
                    }
                },
                receiveValue: { [self] response in
                    messages.append(response)
                }
            )
            .store(in: &cancellables)
    }
}

struct PaymentsDemoView: View {
    @State private var amount = ""
    @State private var recipient = ""
    @State private var showingConfirmation = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Text("Send Money")
                    .font(.title2)
                    .fontWeight(.bold)
                
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Recipient")
                            .font(.headline)
                        TextField("Enter recipient name or phone", text: $recipient)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Amount (NAD)")
                            .font(.headline)
                        TextField("Enter amount", text: $amount)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.decimalPad)
                    }
                }
                
                Button("Send N$ \(amount.isEmpty ? "0" : amount)") {
                    showingConfirmation = true
                }
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color(red: 0.0, green: 0.7, blue: 0.85))
                .cornerRadius(12)
                .disabled(amount.isEmpty || recipient.isEmpty)
                
                Spacer()
            }
            .padding(30)
            .navigationTitle("Payments")
        }
        .alert(isPresented: $showingConfirmation) {
            Alert(
                title: Text("Payment Confirmation"),
                message: Text("Send N$ \(amount) to \(recipient)?"),
                primaryButton: .default(Text("Confirm")) {
                    // Handle payment
                },
                secondaryButton: .cancel(Text("Cancel"))
            )
        }
    }
}

struct MoreDemoView: View {
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Account")) {
                    NavigationLink(destination: Text("Profile Settings").navigationTitle("Profile")) {
                        Text("Profile Settings")
                    }
                    NavigationLink(destination: BiometricSettingsView()) {
                        Text("Biometric Security")
                    }
                    NavigationLink(destination: Text("Security Settings").navigationTitle("Security")) {
                        Text("Security")
                    }
                }
                
                Section(header: Text("Financial Tools")) {
                    NavigationLink(destination: TaxCalculatorDemoView()) {
                        Text("Tax Calculator")
                    }
                    NavigationLink(destination: Text("Budget Planner").navigationTitle("Budget")) {
                        Text("Budget Planner")
                    }
                }
                
                Section(header: Text("Support")) {
                    NavigationLink(destination: Text("Help Center").navigationTitle("Help")) {
                        Text("Help Center")
                    }
                    NavigationLink(destination: Text("Contact Us").navigationTitle("Contact")) {
                        Text("Contact Us")
                    }
                }
            }
            .navigationTitle("More")
        }
    }
}

struct TaxCalculatorDemoView: View {
    @State private var income = ""
    @State private var calculatedTax = 0.0
    @State private var showingResult = false
    
    var body: some View {
        VStack(spacing: 30) {
            Text("Tax Calculator")
                .font(.title2)
                .fontWeight(.bold)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Annual Income (NAD)")
                    .font(.headline)
                TextField("Enter your annual income", text: $income)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .keyboardType(.decimalPad)
            }
            
            Button("Calculate Tax") {
                if let incomeValue = Double(income) {
                    // Simple tax calculation for demo
                    calculatedTax = incomeValue * 0.25 // 25% tax rate
                    showingResult = true
                }
            }
            .font(.system(size: 18, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Color(red: 0.0, green: 0.7, blue: 0.85))
            .cornerRadius(12)
            .disabled(income.isEmpty)
            
            if showingResult {
                VStack(spacing: 16) {
                    Text("Tax Calculation Result")
                        .font(.headline)
                    
                    Text("Estimated Tax: N$ \(calculatedTax, specifier: "%.2f")")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                }
                .padding(20)
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
            }
            
            Spacer()
        }
        .padding(30)
        .navigationTitle("Tax Calculator")
    }
}

#Preview {
    ContentView()
}
