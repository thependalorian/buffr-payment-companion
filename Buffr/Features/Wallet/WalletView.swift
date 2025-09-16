import SwiftUI

struct WalletView: View {
    @StateObject private var viewModel: WalletViewModel
    @State private var showingCreateWallet = false
    
    init(viewModel: WalletViewModel) {
        self._viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                if viewModel.isLoading && viewModel.wallets.isEmpty {
                    ProgressView("Loading wallets...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.wallets.isEmpty {
                    emptyStateView
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            // Wallet balance
                            balanceCard

                            // Multi-currency section
                            multiCurrencySection
                            
                            // Quick actions
                            quickActionsSection
                            
                            // Recent transactions
                            recentTransactionsSection
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 100) // Space for tab bar
                    }
                }
            }
            .navigationTitle("Wallet")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingCreateWallet = true }) {
                        Image(systemName: "plus")
                            .foregroundColor(Color.buffrPrimary)
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: viewModel.refreshData) {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(Color.buffrPrimary)
                    }
                }
            }
            .refreshable {
                viewModel.refreshData()
            }
        }
        .sheet(isPresented: $showingCreateWallet) {
            // CreateWalletView(viewModel: viewModel)
        }
        .sheet(isPresented: $viewModel.showingSendMoney) {
            // SendMoneyView(viewModel: viewModel)
        }
        .sheet(isPresented: $viewModel.showingRequestMoney) {
            // RequestMoneyView(viewModel: viewModel)
        }
        .sheet(isPresented: $viewModel.showingAddFunds) {
            // AddFundsView(viewModel: viewModel)
        }
        .sheet(isPresented: $viewModel.showingTransactionHistory) {
            // TransactionHistoryView(viewModel: viewModel)
        }
        .alert("Error", isPresented: .constant(!viewModel.errorMessage.isEmpty)) {
            Button("OK") {
                viewModel.errorMessage = ""
            }
        } message: {
            Text(viewModel.errorMessage)
        }
    }
    
    // MARK: - Empty State View
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Image(systemName: "wallet.pass")
                .font(.system(size: 80))
                .foregroundColor(.gray)
            
            Text("No Wallets Yet")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text("Create your first wallet to start managing your money with Buffr")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Button(action: { showingCreateWallet = true }) {
                Text("Create Wallet")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.buffrPrimary)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Wallet Balance Section
    private var balanceCard: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            Text("Total Balance")
                .font(.buffrSubheadline)
                .foregroundColor(.buffrTextSecondary)
            
            Text(formatCurrency(viewModel.totalBalance))
                .font(.buffrLargeTitle)
                .foregroundColor(.buffrText)
        }
        .padding(.buffrSpacingL)
        .background(Color.buffrSurface)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
    }

    // MARK: - Multi-Currency Section
    private var multiCurrencySection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            Text("Multi-Currency")
                .font(.buffrHeadline)
                .foregroundColor(.buffrText)

            VStack(spacing: .buffrSpacingS) {
                // This should be populated from the view model
                CurrencyRow(currency: "NAD", amount: "N$ 2,450.00")
                CurrencyRow(currency: "ZAR", amount: "R 1,200.00")
                CurrencyRow(currency: "BWP", amount: "P 800.00")
            }
            .padding(.buffrSpacingM)
            .background(Color.buffrSurface)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
        }
    }
    
    // MARK: - Quick Actions Section
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            Text("Quick Actions")
                .font(.buffrHeadline)
                .foregroundColor(.buffrText)
            
            HStack(spacing: .buffrSpacingM) {
                QuickActionButton(
                    title: "Add Money",
                    icon: "plus.circle.fill",
                    color: .buffrPrimary
                ) {
                    viewModel.showingAddFunds = true
                }
                
                QuickActionButton(
                    title: "Send Money",
                    icon: "arrow.up.right.circle.fill",
                    color: .buffrSecondary
                ) {
                    viewModel.showingSendMoney = true
                }
                
                QuickActionButton(
                    title: "Pay Bills",
                    icon: "doc.text.fill",
                    color: .buffrAccent
                ) {
                    // Bill payment action
                }
                
                QuickActionButton(
                    title: "More",
                    icon: "ellipsis.circle.fill",
                    color: .buffrTextSecondary
                ) {
                    // More actions
                }
            }
        }
    }
    
    // MARK: - Recent Transactions Section
    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            HStack {
                Text("Recent Activity")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                
                Spacer()
                
                Button("View All") {
                    viewModel.showingTransactionHistory = true
                }
                .font(.buffrSubheadline)
                .foregroundColor(.buffrPrimary)
            }
            
            if viewModel.transactions.isEmpty {
                Text("No recent transactions.")
                    .font(.buffrBody)
                    .foregroundColor(.buffrTextSecondary)
                    .padding()
            } else {
                VStack(spacing: .buffrSpacingM) {
                    ForEach(viewModel.transactions.prefix(3)) { transaction in
                        TransactionRowView(transaction: transaction)
                    }
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    private func formatCurrency(_ amount: NSDecimalNumber) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "NAD"
        formatter.currencySymbol = "N$"
        return formatter.string(from: amount) ?? "N$0.00"
    }
}

// MARK: - Quick Action Button
struct QuickActionButton: View {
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
            .padding(.buffrSpacingM)
            .background(Color.buffrSurface)
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Transaction Row View
struct TransactionRowView: View {
    let transaction: Transaction
    
    var body: some View {
        HStack(spacing: 16) {
            // Transaction icon
            Image(systemName: transactionIcon)
                .font(.system(size: 24))
                .foregroundColor(transactionColor)
                .frame(width: 40, height: 40)
                .background(transactionColor.opacity(0.1))
                .cornerRadius(20)
            
            // Transaction details
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.description ?? "Transaction")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                Text(transaction.recipient ?? "")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(formatDate(transaction.createdAt))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Amount
            VStack(alignment: .trailing, spacing: 4) {
                Text(formatAmount(transaction.amount))
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(transactionColor)
                
                Text(transaction.status ?? "Pending")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
    
    private var transactionIcon: String {
        switch TransactionType(rawValue: transaction.type ?? "") {
        case .send:
            return "arrow.up.circle.fill"
        case .receive:
            return "arrow.down.circle.fill"
        case .deposit:
            return "plus.circle.fill"
        case .withdrawal:
            return "minus.circle.fill"
        case .payment:
            return "creditcard.fill"
        case .request:
            return "hand.raised.fill"
        default:
            return "circle.fill"
        }
    }
    
    private var transactionColor: Color {
        switch TransactionType(rawValue: transaction.type ?? "") {
        case .send, .withdrawal, .payment:
            return .red
        case .receive, .deposit:
            return .green
        case .request:
            return .orange
        default:
            return .gray
        }
    }
    
    private func formatAmount(_ amount: NSDecimalNumber) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "NAD"
        formatter.currencySymbol = "N$"
        return formatter.string(from: amount) ?? "N$0.00"
    }
    
    private func formatDate(_ date: Date?) -> String {
        guard let date = date else { return "" }
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Preview
struct WalletView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        let fineractService = FineractService(
            apiClient: FineractAPIClient(apiClient: APIClient(networkService: NetworkService())),
            context: context
        )
        let biometricService = BiometricService(keychainService: KeychainService())
        let tokenManager = TokenManager(
            keychainService: KeychainService(),
            networkService: NetworkService(),
            apiClient: APIClient(networkService: NetworkService())
        )
        
        let viewModel = WalletViewModel(
            fineractService: fineractService,
            context: context,
            biometricService: biometricService,
            tokenManager: tokenManager
        )
        
        WalletView(viewModel: viewModel)
    }
}

struct CurrencyRow: View {
    let currency: String
    let amount: String

    var body: some View {
        HStack {
            Text(currency)
                .font(.buffrBody)
                .foregroundColor(.buffrText)
            Spacer()
            Text(amount)
                .font(.buffrBody)
                .foregroundColor(.buffrText)
        }
    }
}