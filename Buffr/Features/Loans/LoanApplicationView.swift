import SwiftUI

/// LoanApplicationView handles the loan application process
struct LoanApplicationView: View {
    @StateObject private var viewModel = LoanApplicationViewModel()
    @State private var currentStep = 0
    @Environment(\.dismiss) private var dismiss
    
    private let steps = [
        "Loan Details",
        "Personal Information",
        "Financial Information",
        "Review & Submit"
    ]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Progress Indicator
                ProgressView(value: Double(currentStep + 1), total: Double(steps.count))
                    .progressViewStyle(LinearProgressViewStyle())
                    .padding()
                
                // Step Title
                Text(steps[currentStep])
                    .font(.title2)
                    .fontWeight(.semibold)
                    .padding()
                
                // Step Content
                TabView(selection: $currentStep) {
                    LoanDetailsStep(viewModel: viewModel)
                        .tag(0)
                    
                    PersonalInfoStep(viewModel: viewModel)
                        .tag(1)
                    
                    FinancialInfoStep(viewModel: viewModel)
                        .tag(2)
                    
                    ReviewStep(viewModel: viewModel)
                        .tag(3)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                
                // Navigation Buttons
                HStack {
                    if currentStep > 0 {
                        Button("Previous") {
                            withAnimation {
                                currentStep -= 1
                            }
                        }
                        .buttonStyle(SecondaryButtonStyle())
                    }
                    
                    Spacer()
                    
                    if currentStep < steps.count - 1 {
                        Button("Next") {
                            if validateCurrentStep() {
                                withAnimation {
                                    currentStep += 1
                                }
                            }
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(!canProceedToNextStep())
                    } else {
                        Button("Submit Application") {
                            submitApplication()
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(!viewModel.isFormValid)
                    }
                }
                .padding()
            }
            .navigationTitle("Apply for Loan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .alert("Error", isPresented: $viewModel.showAlert) {
                Button("OK") { }
            } message: {
                Text(viewModel.alertMessage ?? "")
            }
            .alert("Success", isPresented: $viewModel.showSuccessAlert) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Your loan application has been submitted successfully!")
            }
        }
    }
    
    private func validateCurrentStep() -> Bool {
        switch currentStep {
        case 0:
            return viewModel.isLoanDetailsValid
        case 1:
            return viewModel.isPersonalInfoValid
        case 2:
            return viewModel.isFinancialInfoValid
        default:
            return true
        }
    }
    
    private func canProceedToNextStep() -> Bool {
        return validateCurrentStep()
    }
    
    private func submitApplication() {
        viewModel.submitApplication()
    }
}

/// Loan Details Step
struct LoanDetailsStep: View {
    @ObservedObject var viewModel: LoanApplicationViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Loan Amount
                VStack(alignment: .leading, spacing: 8) {
                    Text("Loan Amount")
                        .font(.headline)
                    
                    HStack {
                        Text("N$")
                            .foregroundColor(.secondary)
                        
                        TextField("Enter amount", text: $viewModel.loanAmount)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    
                    if !viewModel.loanAmountError.isEmpty {
                        Text(viewModel.loanAmountError)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                // Loan Term
                VStack(alignment: .leading, spacing: 8) {
                    Text("Loan Term")
                        .font(.headline)
                    
                    Picker("Term", selection: $viewModel.selectedTerm) {
                        ForEach(viewModel.availableTerms, id: \.self) { term in
                            Text("\(term) months").tag(term)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                
                // Loan Purpose
                VStack(alignment: .leading, spacing: 8) {
                    Text("Loan Purpose")
                        .font(.headline)
                    
                    TextField("What will you use this loan for?", text: $viewModel.loanPurpose, axis: .vertical)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .lineLimit(3...6)
                    
                    if !viewModel.loanPurposeError.isEmpty {
                        Text(viewModel.loanPurposeError)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                // Loan Calculation Preview
                if viewModel.isLoanDetailsValid {
                    LoanCalculationPreview(
                        amount: viewModel.loanAmountDouble,
                        term: viewModel.selectedTerm,
                        interestRate: viewModel.estimatedInterestRate
                    )
                }
            }
            .padding()
        }
    }
}

/// Personal Information Step
struct PersonalInfoStep: View {
    @ObservedObject var viewModel: LoanApplicationViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Full Name
                VStack(alignment: .leading, spacing: 8) {
                    Text("Full Name")
                        .font(.headline)
                    
                    TextField("Enter your full name", text: $viewModel.fullName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    if !viewModel.fullNameError.isEmpty {
                        Text(viewModel.fullNameError)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                // ID Number
                VStack(alignment: .leading, spacing: 8) {
                    Text("ID Number")
                        .font(.headline)
                    
                    TextField("Enter your ID number", text: $viewModel.idNumber)
                        .keyboardType(.numberPad)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    if !viewModel.idNumberError.isEmpty {
                        Text(viewModel.idNumberError)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                // Phone Number
                VStack(alignment: .leading, spacing: 8) {
                    Text("Phone Number")
                        .font(.headline)
                    
                    TextField("Enter your phone number", text: $viewModel.phoneNumber)
                        .keyboardType(.phonePad)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    if !viewModel.phoneNumberError.isEmpty {
                        Text(viewModel.phoneNumberError)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                // Email
                VStack(alignment: .leading, spacing: 8) {
                    Text("Email Address")
                        .font(.headline)
                    
                    TextField("Enter your email", text: $viewModel.email)
                        .keyboardType(.emailAddress)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    if !viewModel.emailError.isEmpty {
                        Text(viewModel.emailError)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                // Employment Status
                VStack(alignment: .leading, spacing: 8) {
                    Text("Employment Status")
                        .font(.headline)
                    
                    Picker("Employment Status", selection: $viewModel.employmentStatus) {
                        ForEach(EmploymentStatus.allCases, id: \.self) { status in
                            Text(status.displayName).tag(status)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                // Employment Duration
                if viewModel.employmentStatus == .employed || viewModel.employmentStatus == .selfEmployed {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Employment Duration")
                            .font(.headline)
                        
                        Picker("Duration", selection: $viewModel.employmentDuration) {
                            ForEach(viewModel.employmentDurations, id: \.self) { duration in
                                Text("\(duration) months").tag(duration)
                            }
                        }
                        .pickerStyle(SegmentedPickerStyle())
                    }
                }
            }
            .padding()
        }
    }
}

/// Financial Information Step
struct FinancialInfoStep: View {
    @ObservedObject var viewModel: LoanApplicationViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Monthly Income
                VStack(alignment: .leading, spacing: 8) {
                    Text("Monthly Income")
                        .font(.headline)
                    
                    HStack {
                        Text("N$")
                            .foregroundColor(.secondary)
                        
                        TextField("Enter monthly income", text: $viewModel.monthlyIncome)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    
                    if !viewModel.monthlyIncomeError.isEmpty {
                        Text(viewModel.monthlyIncomeError)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                // Monthly Expenses
                VStack(alignment: .leading, spacing: 8) {
                    Text("Monthly Expenses")
                        .font(.headline)
                    
                    HStack {
                        Text("N$")
                            .foregroundColor(.secondary)
                        
                        TextField("Enter monthly expenses", text: $viewModel.monthlyExpenses)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    
                    if !viewModel.monthlyExpensesError.isEmpty {
                        Text(viewModel.monthlyExpensesError)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                // Monthly Debt Payments
                VStack(alignment: .leading, spacing: 8) {
                    Text("Monthly Debt Payments")
                        .font(.headline)
                    
                    HStack {
                        Text("N$")
                            .foregroundColor(.secondary)
                        
                        TextField("Enter monthly debt payments", text: $viewModel.monthlyDebt)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    
                    if !viewModel.monthlyDebtError.isEmpty {
                        Text(viewModel.monthlyDebtError)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                // Financial Summary
                if viewModel.isFinancialInfoValid {
                    FinancialSummaryView(
                        income: viewModel.monthlyIncomeDouble,
                        expenses: viewModel.monthlyExpensesDouble,
                        debt: viewModel.monthlyDebtDouble,
                        loanAmount: viewModel.loanAmountDouble,
                        monthlyPayment: viewModel.estimatedMonthlyPayment
                    )
                }
            }
            .padding()
        }
    }
}

/// Review Step
struct ReviewStep: View {
    @ObservedObject var viewModel: LoanApplicationViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Loan Summary
                VStack(alignment: .leading, spacing: 12) {
                    Text("Loan Summary")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    ReviewRow(title: "Loan Amount", value: "N$\(viewModel.loanAmountDouble.formatted())")
                    ReviewRow(title: "Loan Term", value: "\(viewModel.selectedTerm) months")
                    ReviewRow(title: "Interest Rate", value: "\(viewModel.estimatedInterestRate, specifier: "%.1f")%")
                    ReviewRow(title: "Monthly Payment", value: "N$\(viewModel.estimatedMonthlyPayment.formatted())")
                    ReviewRow(title: "Total Amount", value: "N$\(viewModel.totalLoanAmount.formatted())")
                }
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                // Personal Information
                VStack(alignment: .leading, spacing: 12) {
                    Text("Personal Information")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    ReviewRow(title: "Full Name", value: viewModel.fullName)
                    ReviewRow(title: "ID Number", value: viewModel.idNumber)
                    ReviewRow(title: "Phone", value: viewModel.phoneNumber)
                    ReviewRow(title: "Email", value: viewModel.email)
                    ReviewRow(title: "Employment", value: viewModel.employmentStatus.displayName)
                }
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                // Financial Information
                VStack(alignment: .leading, spacing: 12) {
                    Text("Financial Information")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    ReviewRow(title: "Monthly Income", value: "N$\(viewModel.monthlyIncomeDouble.formatted())")
                    ReviewRow(title: "Monthly Expenses", value: "N$\(viewModel.monthlyExpensesDouble.formatted())")
                    ReviewRow(title: "Monthly Debt", value: "N$\(viewModel.monthlyDebtDouble.formatted())")
                    ReviewRow(title: "Debt-to-Income Ratio", value: "\(viewModel.debtToIncomeRatio, specifier: "%.1f")%")
                }
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                // Terms and Conditions
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: viewModel.acceptTerms ? "checkmark.square.fill" : "square")
                            .foregroundColor(viewModel.acceptTerms ? .blue : .gray)
                            .onTapGesture {
                                viewModel.acceptTerms.toggle()
                            }
                        
                        Text("I agree to the terms and conditions")
                            .font(.body)
                    }
                    
                    if !viewModel.acceptTerms {
                        Text("You must accept the terms and conditions to proceed")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                .padding()
            }
            .padding()
        }
    }
}

/// Review row component
struct ReviewRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .fontWeight(.medium)
        }
    }
}

/// Loan calculation preview
struct LoanCalculationPreview: View {
    let amount: Double
    let term: Int
    let interestRate: Double
    
    private var monthlyPayment: Double {
        let monthlyRate = interestRate / 100 / 12
        let numberOfPayments = Double(term)
        
        if monthlyRate > 0 {
            return amount * (monthlyRate * pow(1 + monthlyRate, numberOfPayments)) / (pow(1 + monthlyRate, numberOfPayments) - 1)
        } else {
            return amount / numberOfPayments
        }
    }
    
    private var totalAmount: Double {
        return monthlyPayment * Double(term)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Loan Preview")
                .font(.headline)
            
            HStack {
                VStack(alignment: .leading) {
                    Text("Monthly Payment")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("N$\(monthlyPayment.formatted())")
                        .font(.title3)
                        .fontWeight(.semibold)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("Total Amount")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("N$\(totalAmount.formatted())")
                        .font(.title3)
                        .fontWeight(.semibold)
                }
            }
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

/// Financial summary view
struct FinancialSummaryView: View {
    let income: Double
    let expenses: Double
    let debt: Double
    let loanAmount: Double
    let monthlyPayment: Double
    
    private var disposableIncome: Double {
        return income - expenses - debt
    }
    
    private var remainingAfterLoan: Double {
        return disposableIncome - monthlyPayment
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Financial Summary")
                .font(.headline)
            
            HStack {
                VStack(alignment: .leading) {
                    Text("Disposable Income")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("N$\(disposableIncome.formatted())")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(disposableIncome > 0 ? .green : .red)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("After Loan Payment")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("N$\(remainingAfterLoan.formatted())")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(remainingAfterLoan > 0 ? .green : .red)
                }
            }
            
            if remainingAfterLoan < 0 {
                Text("⚠️ Your monthly expenses will exceed your income after this loan payment")
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(.top, 4)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

/// Button Styles
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(.white)
            .padding()
            .background(Color.blue)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(.blue)
            .padding()
            .background(Color.blue.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
    }
}

#Preview {
    LoanApplicationView()
}
