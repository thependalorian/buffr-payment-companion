import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var showingAI = false
    @State private var showingWallet = false
    @State private var showingPayments = false
    @State private var showingTax = false
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Home Tab
            HomeView(
                showingAI: $showingAI,
                showingWallet: $showingWallet,
                showingPayments: $showingPayments,
                showingTax: $showingTax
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
            
            // AI Tab
            AIDemoView()
            .tabItem {
                Image(systemName: "brain.head.profile")
                Text("AI")
            }
            .tag(2)
            
            // Payments Tab
            PaymentsDemoView()
            .tabItem {
                Image(systemName: "arrow.left.arrow.right")
                Text("Payments")
            }
            .tag(3)
            
            // More Tab
            MoreDemoView()
            .tabItem {
                Image(systemName: "ellipsis.circle.fill")
                Text("More")
            }
            .tag(4)
        }
        .accentColor(Color(red: 0.0, green: 0.7, blue: 0.85))
    }
}

// MARK: - Home View
struct HomeView: View {
    @Binding var showingAI: Bool
    @Binding var showingWallet: Bool
    @Binding var showingPayments: Bool
    @Binding var showingTax: Bool
    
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
                    
                    // Balance Card
                    BalanceCard()
                        .padding(.horizontal, 20)
                    
                    // Quick Actions
                    QuickActionsGrid(
                        showingAI: $showingAI,
                        showingWallet: $showingWallet,
                        showingPayments: $showingPayments,
                        showingTax: $showingTax
                    )
                    .padding(.horizontal, 20)
                    
                    // Features List
                    FeaturesList()
                        .padding(.horizontal, 20)
                    
                    // Recent Activity
                    RecentActivityCard()
                        .padding(.horizontal, 20)
                }
                .padding(.bottom, 20)
            }
            .navigationTitle("Buffr")
            .navigationBarTitleDisplayMode(.large)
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

// MARK: - Balance Card
struct BalanceCard: View {
    @State private var balance: Double = 2500.0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "creditcard.fill")
                    .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                Text("Total Balance")
                    .font(.system(size: 18, weight: .semibold))
                Spacer()
                Button("Refresh") {
                    // Simulate balance refresh
                    withAnimation(.easeInOut(duration: 0.5)) {
                        balance = Double.random(in: 2000...3000)
                    }
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
            }
            
            Text("N$ \(balance, specifier: "%.2f")")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.primary)
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Quick Actions Grid
struct QuickActionsGrid: View {
    @Binding var showingAI: Bool
    @Binding var showingWallet: Bool
    @Binding var showingPayments: Bool
    @Binding var showingTax: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.system(size: 20, weight: .semibold))
                .padding(.horizontal, 4)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                ActionButton(
                    title: "Send Money",
                    icon: "arrow.up.circle.fill",
                    color: .green
                ) {
                    showingPayments = true
                }
                
                ActionButton(
                    title: "AI Assistant",
                    icon: "brain.head.profile",
                    color: Color(red: 0.0, green: 0.7, blue: 0.85)
                ) {
                    showingAI = true
                }
                
                ActionButton(
                    title: "My Wallet",
                    icon: "creditcard.fill",
                    color: .blue
                ) {
                    showingWallet = true
                }
                
                ActionButton(
                    title: "Tax Calculator",
                    icon: "calculator.fill",
                    color: .purple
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
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(color)
                
                Text(title)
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

// MARK: - Features List
struct FeaturesList: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Features")
                .font(.system(size: 20, weight: .semibold))
                .padding(.horizontal, 4)
            
            VStack(spacing: 8) {
                FeatureRow(icon: "wallet.pass.fill", text: "Digital Wallet - Multi-currency wallet with secure transactions")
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
    @State private var balance: Double = 2500.0
    @State private var showingAddMoney = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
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
                
                // Action Buttons
                VStack(spacing: 16) {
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
        
        // Simulate AI response
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            let responses = [
                "That's a great question! Based on your spending patterns, I'd recommend setting aside 20% of your income for savings.",
                "I can help you with that! Let me analyze your financial data and provide personalized recommendations.",
                "For tax optimization, consider contributing to a retirement fund as it offers tax benefits in Namibia.",
                "Your spending on groceries has increased by 15% this month. Would you like me to suggest some budget-friendly alternatives?",
                "Based on your income and expenses, you're on track to meet your financial goals. Keep up the great work!"
            ]
            
            let response = responses.randomElement() ?? "I'm here to help with your financial questions!"
            messages.append(response)
            isLoading = false
        }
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
        .alert("Payment Confirmation", isPresented: $showingConfirmation) {
            Button("Confirm") {
                // Handle payment
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Send N$ \(amount) to \(recipient)?")
        }
    }
}

struct MoreDemoView: View {
    var body: some View {
        NavigationView {
            List {
                Section("Account") {
                    NavigationLink("Profile Settings") {
                        Text("Profile Settings")
                            .navigationTitle("Profile")
                    }
                    NavigationLink("Security") {
                        Text("Security Settings")
                            .navigationTitle("Security")
                    }
                }
                
                Section("Financial Tools") {
                    NavigationLink("Tax Calculator") {
                        TaxCalculatorDemoView()
                    }
                    NavigationLink("Budget Planner") {
                        Text("Budget Planner")
                            .navigationTitle("Budget")
                    }
                }
                
                Section("Support") {
                    NavigationLink("Help Center") {
                        Text("Help Center")
                            .navigationTitle("Help")
                    }
                    NavigationLink("Contact Us") {
                        Text("Contact Us")
                            .navigationTitle("Contact")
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
