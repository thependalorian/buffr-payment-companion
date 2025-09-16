import SwiftUI

// MARK: - RealPay Test View
struct RealPayTestView: View {
    @StateObject private var realPayService = RealPayIntegrationService()
    @State private var selectedLoanType: RealPayLoanType = .personal
    @State private var loanAmount: String = "5000.00"
    @State private var loanTerm: String = "12"
    @State private var interestRate: String = "15.0"
    @State private var customerInfo = RealPayTestCustomerInfo()
    @State private var showingLoanResult = false
    @State private var loanResult: RealPayLoan?
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showingCustomerForm = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: .buffrSpacingL) {
                    headerSection
                    connectionSection
                    loanConfigurationSection
                    customerInfoSection
                    loanTestSection
                    if showingLoanResult {
                        loanResultSection
                    }
                }
                .padding(.buffrSpacingL)
            }
            .navigationTitle("RealPay Loan Test")
            .background(Color.buffrBackground)
        }
        .onAppear {
            setupTestData()
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: .buffrSpacingM) {
            Image(systemName: "banknote.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.buffrPrimary)
            
            Text("RealPay Loan Integration")
                .font(.buffrTitle2)
                .fontWeight(.bold)
                .foregroundColor(.buffrTextPrimary)
            
            Text("Test RealPay loan processing and mandate management")
                .font(.buffrBody)
                .foregroundColor(.buffrTextSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.buffrSpacingL)
        .background(Color.buffrCardBackground)
        .cornerRadius(.buffrCornerRadiusL)
    }
    
    // MARK: - Connection Section
    
    private var connectionSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            Text("Connection Status")
                .font(.buffrHeadline)
                .fontWeight(.semibold)
                .foregroundColor(.buffrTextPrimary)
            
            HStack {
                Circle()
                    .fill(realPayService.isConnected ? Color.buffrSuccess : Color.buffrError)
                    .frame(width: 12, height: 12)
                
                Text(realPayService.isConnected ? "Connected to RealPay" : "Not Connected")
                    .font(.buffrBody)
                    .foregroundColor(.buffrTextPrimary)
                
                Spacer()
                
                if realPayService.isLoading {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
            
            if let errorMessage = realPayService.errorMessage {
                Text(errorMessage)
                    .font(.buffrCaption)
                    .foregroundColor(.buffrError)
                    .padding(.buffrSpacingS)
                    .background(Color.buffrError.opacity(0.1))
                    .cornerRadius(.buffrCornerRadiusS)
            }
        }
        .padding(.buffrSpacingL)
        .background(Color.buffrCardBackground)
        .cornerRadius(.buffrCornerRadiusL)
    }
    
    // MARK: - Loan Configuration Section
    
    private var loanConfigurationSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            Text("Loan Configuration")
                .font(.buffrHeadline)
                .fontWeight(.semibold)
                .foregroundColor(.buffrTextPrimary)
            
            VStack(spacing: .buffrSpacingM) {
                // Loan Type Selection
                VStack(alignment: .leading, spacing: .buffrSpacingS) {
                    Text("Loan Type")
                        .font(.buffrBody)
                        .foregroundColor(.buffrTextPrimary)
                    
                    Picker("Loan Type", selection: $selectedLoanType) {
                        ForEach(RealPayLoanType.allCases, id: \.self) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                
                // Loan Amount
                HStack {
                    Text("Amount (NAD)")
                        .font(.buffrBody)
                        .foregroundColor(.buffrTextPrimary)
                        .frame(width: 120, alignment: .leading)
                    
                    TextField("0.00", text: $loanAmount)
                        .textFieldStyle(BuffrTextFieldStyle())
                        .keyboardType(.decimalPad)
                }
                
                // Loan Term
                HStack {
                    Text("Term (Months)")
                        .font(.buffrBody)
                        .foregroundColor(.buffrTextPrimary)
                        .frame(width: 120, alignment: .leading)
                    
                    TextField("12", text: $loanTerm)
                        .textFieldStyle(BuffrTextFieldStyle())
                        .keyboardType(.numberPad)
                }
                
                // Interest Rate
                HStack {
                    Text("Interest Rate (%)")
                        .font(.buffrBody)
                        .foregroundColor(.buffrTextPrimary)
                        .frame(width: 120, alignment: .leading)
                    
                    TextField("15.0", text: $interestRate)
                        .textFieldStyle(BuffrTextFieldStyle())
                        .keyboardType(.decimalPad)
                }
            }
        }
        .padding(.buffrSpacingL)
        .background(Color.buffrCardBackground)
        .cornerRadius(.buffrCornerRadiusL)
    }
    
    // MARK: - Customer Info Section
    
    private var customerInfoSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            HStack {
                Text("Customer Information")
                    .font(.buffrHeadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.buffrTextPrimary)
                
                Spacer()
                
                Button("Edit") {
                    showingCustomerForm = true
                }
                .font(.buffrCaption)
                .foregroundColor(.buffrPrimary)
            }
            
            VStack(spacing: .buffrSpacingS) {
                HStack {
                    Text("Name:")
                        .font(.buffrBody)
                        .foregroundColor(.buffrTextSecondary)
                    
                    Spacer()
                    
                    Text("\(customerInfo.firstName) \(customerInfo.lastName)")
                        .font(.buffrBody)
                        .foregroundColor(.buffrTextPrimary)
                }
                
                HStack {
                    Text("ID Number:")
                        .font(.buffrBody)
                        .foregroundColor(.buffrTextSecondary)
                    
                    Spacer()
                    
                    Text(customerInfo.idNumber)
                        .font(.buffrBody)
                        .foregroundColor(.buffrTextPrimary)
                }
                
                HStack {
                    Text("Phone:")
                        .font(.buffrBody)
                        .foregroundColor(.buffrTextSecondary)
                    
                    Spacer()
                    
                    Text(customerInfo.phoneNumber)
                        .font(.buffrBody)
                        .foregroundColor(.buffrTextPrimary)
                }
                
                HStack {
                    Text("Monthly Income:")
                        .font(.buffrBody)
                        .foregroundColor(.buffrTextSecondary)
                    
                    Spacer()
                    
                    Text("NAD \(String(format: "%.2f", customerInfo.monthlyIncome))")
                        .font(.buffrBody)
                        .foregroundColor(.buffrTextPrimary)
                }
            }
        }
        .padding(.buffrSpacingL)
        .background(Color.buffrCardBackground)
        .cornerRadius(.buffrCornerRadiusL)
    }
    
    // MARK: - Loan Test Section
    
    private var loanTestSection: some View {
        VStack(spacing: .buffrSpacingM) {
            // Financial Literacy Section
            VStack(alignment: .leading, spacing: .buffrSpacingS) {
                Text("💡 Financial Literacy Tips")
                    .font(.buffrHeadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.buffrTextPrimary)
                
                VStack(alignment: .leading, spacing: .buffrSpacingXS) {
                    Text("• Only borrow what you can afford to repay")
                    Text("• Consider your monthly budget before applying")
                    Text("• Compare interest rates and terms")
                    Text("• Read all terms and conditions carefully")
                }
                .font(.buffrCaption)
                .foregroundColor(.buffrTextSecondary)
            }
            .padding(.buffrSpacingM)
            .background(Color.buffrAccent.opacity(0.1))
            .cornerRadius(.buffrCornerRadiusM)
            
            Button(action: processLoanApplication) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .scaleEffect(0.8)
                            .foregroundColor(.white)
                    } else {
                        Image(systemName: "banknote")
                    }
                    
                    Text("Process Loan Application")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.buffrSpacingM)
                .background(
                    isValidLoanRequest()
                    ? Color.buffrPrimary
                    : Color.buffrTextSecondary
                )
                .foregroundColor(.white)
                .cornerRadius(.buffrCornerRadiusM)
            }
            .disabled(!isValidLoanRequest() || isLoading)
            
            // Priority Support Notice
            HStack {
                Image(systemName: "headphones")
                    .foregroundColor(.buffrSuccess)
                Text("All users receive priority support - no waiting!")
                    .font(.buffrCaption)
                    .foregroundColor(.buffrTextSecondary)
            }
            .padding(.buffrSpacingS)
            .background(Color.buffrSuccess.opacity(0.1))
            .cornerRadius(.buffrCornerRadiusS)
            
            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .font(.buffrCaption)
                    .foregroundColor(.buffrError)
                    .padding(.buffrSpacingS)
                    .background(Color.buffrError.opacity(0.1))
                    .cornerRadius(.buffrCornerRadiusS)
            }
        }
        .padding(.buffrSpacingL)
        .background(Color.buffrCardBackground)
        .cornerRadius(.buffrCornerRadiusL)
    }
    
    // MARK: - Loan Result Section
    
    private var loanResultSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            Text("Loan Application Result")
                .font(.buffrHeadline)
                .fontWeight(.semibold)
                .foregroundColor(.buffrTextPrimary)
            
            if let loan = loanResult {
                VStack(spacing: .buffrSpacingS) {
                    HStack {
                        Text("Loan ID:")
                            .font(.buffrBody)
                            .foregroundColor(.buffrTextSecondary)
                        
                        Spacer()
                        
                        Text(loan.id)
                            .font(.buffrCaption)
                            .foregroundColor(.buffrTextPrimary)
                    }
                    
                    HStack {
                        Text("Status:")
                            .font(.buffrBody)
                            .foregroundColor(.buffrTextSecondary)
                        
                        Spacer()
                        
                        Text(loan.status.displayName)
                            .font(.buffrBody)
                            .fontWeight(.semibold)
                            .foregroundColor(loan.status.color)
                    }
                    
                    HStack {
                        Text("Amount:")
                            .font(.buffrBody)
                            .foregroundColor(.buffrTextSecondary)
                        
                        Spacer()
                        
                        Text("NAD \(String(format: "%.2f", loan.amount))")
                            .font(.buffrBody)
                            .fontWeight(.semibold)
                            .foregroundColor(.buffrTextPrimary)
                    }
                    
                    HStack {
                        Text("Term:")
                            .font(.buffrBody)
                            .foregroundColor(.buffrTextSecondary)
                        
                        Spacer()
                        
                        Text("\(loan.term) months")
                            .font(.buffrBody)
                            .foregroundColor(.buffrTextPrimary)
                    }
                    
                    HStack {
                        Text("Interest Rate:")
                            .font(.buffrBody)
                            .foregroundColor(.buffrTextSecondary)
                        
                        Spacer()
                        
                        Text("\(String(format: "%.1f", loan.interestRate))%")
                            .font(.buffrBody)
                            .foregroundColor(.buffrTextPrimary)
                    }
                    
                    HStack {
                        Text("Maturity Date:")
                            .font(.buffrBody)
                            .foregroundColor(.buffrTextSecondary)
                        
                        Spacer()
                        
                        Text(loan.maturityDate, style: .date)
                            .font(.buffrBody)
                            .foregroundColor(.buffrTextPrimary)
                    }
                }
            }
        }
        .padding(.buffrSpacingL)
        .background(Color.buffrCardBackground)
        .cornerRadius(.buffrCornerRadiusL)
    }
    
    // MARK: - Helper Methods
    
    private func setupTestData() {
        customerInfo = RealPayTestCustomerInfo(
            firstName: "John",
            lastName: "Doe",
            idNumber: "1234567890123",
            phoneNumber: "+264811234567",
            email: "john.doe@example.com",
            monthlyIncome: 15000.0,
            employer: "Test Company",
            position: "Software Developer"
        )
    }
    
    private func isValidLoanRequest() -> Bool {
        guard let amount = Double(loanAmount),
              let term = Int(loanTerm),
              let rate = Double(interestRate),
              amount > 0,
              term > 0,
              rate > 0,
              !customerInfo.firstName.isEmpty,
              !customerInfo.lastName.isEmpty,
              !customerInfo.idNumber.isEmpty else {
            return false
        }
        return true
    }
    
    private func processLoanApplication() {
        guard let amount = Double(loanAmount),
              let term = Int(loanTerm),
              let rate = Double(interestRate) else {
            errorMessage = "Please enter valid loan details"
            return
        }
        
        isLoading = true
        errorMessage = nil
        showingLoanResult = false
        
        Task {
            do {
                let loanRequest = RealPayLoanRequest(
                    customerId: UUID().uuidString,
                    amount: amount,
                    term: term,
                    interestRate: rate,
                    merchantNumber: "TEST_MERCHANT_001",
                    purpose: selectedLoanType.description,
                    customerInfo: RealPayCustomerInfo(
                        firstName: customerInfo.firstName,
                        lastName: customerInfo.lastName,
                        idNumber: customerInfo.idNumber,
                        phoneNumber: customerInfo.phoneNumber,
                        email: customerInfo.email,
                        address: RealPayAddress(
                            street: "123 Test Street",
                            city: "Windhoek",
                            postalCode: "10001",
                            country: "Namibia"
                        ),
                        employment: RealPayEmployment(
                            employer: customerInfo.employer,
                            position: customerInfo.position,
                            monthlyIncome: customerInfo.monthlyIncome,
                            employmentType: "Full-time",
                            startDate: Date().addingTimeInterval(-365 * 24 * 60 * 60) // 1 year ago
                        )
                    ),
                    collateral: nil,
                    repaymentSchedule: RealPayRepaymentSchedule(
                        frequency: .monthly,
                        startDate: Date().addingTimeInterval(30 * 24 * 60 * 60), // 30 days from now
                        endDate: Date().addingTimeInterval(TimeInterval(term * 30 * 24 * 60 * 60)),
                        instalmentAmount: amount / Double(term)
                    )
                )
                
                let result = try await realPayService.createLoan(loanRequest)
                
                await MainActor.run {
                    self.loanResult = result
                    self.showingLoanResult = true
                    self.isLoading = false
                }
                
            } catch {
                await MainActor.run {
                    self.errorMessage = "Loan application failed: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
}

// MARK: - Supporting Models

enum RealPayLoanType: String, CaseIterable {
    case personal = "personal"
    case business = "business"
    case emergency = "emergency"
    case education = "education"
    case vehicle = "vehicle"
    
    var displayName: String {
        switch self {
        case .personal:
            return "Personal"
        case .business:
            return "Business"
        case .emergency:
            return "Emergency"
        case .education:
            return "Education"
        case .vehicle:
            return "Vehicle"
        }
    }
    
    var description: String {
        switch self {
        case .personal:
            return "Personal loan for general expenses"
        case .business:
            return "Business loan for working capital"
        case .emergency:
            return "Emergency loan for urgent expenses"
        case .education:
            return "Education loan for tuition and fees"
        case .vehicle:
            return "Vehicle loan for car purchase"
        }
    }
}

struct RealPayTestCustomerInfo {
    var firstName: String = ""
    var lastName: String = ""
    var idNumber: String = ""
    var phoneNumber: String = ""
    var email: String = ""
    var monthlyIncome: Double = 0.0
    var employer: String = ""
    var position: String = ""
}

#Preview {
    RealPayTestView()
}
