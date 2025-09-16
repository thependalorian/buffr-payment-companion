/**
 * Loan Calculator View - SwiftUI Component
 * Integrates with Buffr AI Systems and Loan Calculator Service
 * Implements responsible lending with Namibian compliance
 */

import SwiftUI
import Combine

struct LoanCalculatorView: View {
    @StateObject private var aiService = BuffrAISystemsService(deepSeekAPIKey: "sk-fba9622dfe0d4ef4b9459444fc4df127")
    @State private var loanAmount: Double = 5000
    @State private var loanTerm: Int = 3
    @State private var monthlySalary: Double = 15000
    @State private var existingDebts: Double = 0
    @State private var calculation: LoanCalculation?
    @State private var assessment: AffordabilityAssessment?
    @State private var errorMessage: String?
    @State private var isLoading = false
    @State private var showingAIAssistant = false
    
    private let minLoanAmount: Double = 500
    private let maxLoanAmount: Double = 10000
    private let minSalary: Double = 3000
    private let maxSalary: Double = 50000
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerSection
                    
                    // Input Controls
                    inputControlsSection
                    
                    // Results
                    if let calculation = calculation, let assessment = assessment {
                        resultsSection(calculation: calculation, assessment: assessment)
                    }
                    
                    // Error Message
                    if let errorMessage = errorMessage {
                        errorSection(message: errorMessage)
                    }
                }
                .padding()
            }
            .navigationTitle("Loan Calculator")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("AI Assistant") {
                        showingAIAssistant = true
                    }
                    .foregroundColor(.blue)
                }
            }
            .sheet(isPresented: $showingAIAssistant) {
                AIChatView(aiService: aiService)
            }
            .onAppear {
                calculateLoan()
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "calculator")
                .font(.system(size: 48))
                .foregroundColor(.blue)
            
            Text("Buffr Loan Calculator")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Transparent pricing with responsible lending compliance")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Input Controls Section
    private var inputControlsSection: some View {
        VStack(spacing: 20) {
            // Monthly Salary
            salaryInputSection
            
            // Existing Debts
            debtsInputSection
            
            // Loan Amount
            loanAmountSection
            
            // Loan Term
            loanTermSection
        }
    }
    
    private var salaryInputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Monthly Salary")
                    .font(.headline)
                Spacer()
                Text(LoanCalculatorService.formatCurrency(monthlySalary))
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
            }
            
            Slider(value: $monthlySalary, in: minSalary...maxSalary, step: 500)
                .accentColor(.blue)
                .onChange(of: monthlySalary) { _ in
                    calculateLoan()
                }
            
            HStack {
                Text(LoanCalculatorService.formatCurrency(minSalary))
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text(LoanCalculatorService.formatCurrency(maxSalary))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    private var debtsInputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Existing Monthly Debts")
                    .font(.headline)
                Spacer()
                Text(LoanCalculatorService.formatCurrency(existingDebts))
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.orange)
            }
            
            Slider(value: $existingDebts, in: 0...10000, step: 100)
                .accentColor(.orange)
                .onChange(of: existingDebts) { _ in
                    calculateLoan()
                }
            
            HStack {
                Text("N$0")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text("N$10,000")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    private var loanAmountSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Loan Amount")
                    .font(.headline)
                Spacer()
                Text(LoanCalculatorService.formatCurrency(loanAmount))
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
            }
            
            Slider(value: $loanAmount, in: minLoanAmount...maxLoanAmount, step: 100)
                .accentColor(.green)
                .onChange(of: loanAmount) { _ in
                    calculateLoan()
                }
            
            HStack {
                Text(LoanCalculatorService.formatCurrency(minLoanAmount))
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text(LoanCalculatorService.formatCurrency(maxLoanAmount))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Quick Amount Buttons
            HStack(spacing: 12) {
                ForEach([2000, 5000, 8000], id: \.self) { amount in
                    Button(LoanCalculatorService.formatCurrency(Double(amount))) {
                        loanAmount = Double(amount)
                        calculateLoan()
                    }
                    .font(.caption)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(loanAmount == Double(amount) ? Color.blue : Color(.systemGray5))
                    .foregroundColor(loanAmount == Double(amount) ? .white : .primary)
                    .cornerRadius(8)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    private var loanTermSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Repayment Period")
                    .font(.headline)
                Spacer()
                Text("\(loanTerm) Month\(loanTerm > 1 ? "s" : "")")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.purple)
            }
            
            Slider(value: Binding(
                get: { Double(loanTerm) },
                set: { loanTerm = Int($0) }
            ), in: 1...5, step: 1)
            .accentColor(.purple)
            .onChange(of: loanTerm) { _ in
                calculateLoan()
            }
            
            HStack {
                Text("1 Month")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text("5 Months")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    // MARK: - Results Section
    private func resultsSection(calculation: LoanCalculation, assessment: AffordabilityAssessment) -> some View {
        VStack(spacing: 16) {
            // Key Metrics
            keyMetricsSection(calculation: calculation)
            
            // Compliance Status
            complianceSection(calculation: calculation)
            
            // Affordability Assessment
            affordabilitySection(assessment: assessment)
            
            // Cost Breakdown
            costBreakdownSection(calculation: calculation)
            
            // Action Buttons
            actionButtonsSection(assessment: assessment)
        }
    }
    
    private func keyMetricsSection(calculation: LoanCalculation) -> some View {
        VStack(spacing: 16) {
            Text("Loan Summary")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 20) {
                VStack {
                    Text(LoanCalculatorService.formatCurrency(calculation.monthlyPayment))
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                    Text("Monthly Payment")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                
                VStack {
                    Text(LoanCalculatorService.formatCurrency(calculation.totalPayable))
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                    Text("Total Cost")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    private func complianceSection(calculation: LoanCalculation) -> some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: complianceIcon(for: calculation.complianceStatus))
                    .foregroundColor(complianceColor(for: calculation.complianceStatus))
                Text("Compliance Status")
                    .font(.headline)
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(calculation.complianceMessage)
                    .font(.subheadline)
                    .foregroundColor(complianceColor(for: calculation.complianceStatus))
                
                HStack {
                    Text("Affordability Score:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(Int(calculation.affordabilityScore))/100")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
            }
        }
        .padding()
        .background(complianceBackgroundColor(for: calculation.complianceStatus))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(complianceColor(for: calculation.complianceStatus), lineWidth: 1)
        )
    }
    
    private func affordabilitySection(assessment: AffordabilityAssessment) -> some View {
        VStack(spacing: 12) {
            Text("Affordability Assessment")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 8) {
                HStack {
                    Text("Maximum Loan Amount:")
                        .font(.subheadline)
                    Spacer()
                    Text(LoanCalculatorService.formatCurrency(assessment.maxLoanAmount))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
                
                HStack {
                    Text("Recommended Amount:")
                        .font(.subheadline)
                    Spacer()
                    Text(LoanCalculatorService.formatCurrency(assessment.recommendedLoanAmount))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }
                
                HStack {
                    Text("Risk Level:")
                        .font(.subheadline)
                    Spacer()
                    Text(assessment.riskLevel.rawValue.uppercased())
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(riskLevelColor(for: assessment.riskLevel))
                }
            }
            
            if !assessment.warnings.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Warnings")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.orange)
                    
                    ForEach(assessment.warnings, id: \.self) { warning in
                        Text("• \(warning)")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            if !assessment.recommendations.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Recommendations")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                    
                    ForEach(assessment.recommendations, id: \.self) { recommendation in
                        Text("• \(recommendation)")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    private func costBreakdownSection(calculation: LoanCalculation) -> some View {
        VStack(spacing: 12) {
            Text("Cost Breakdown")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 8) {
                HStack {
                    Text("Loan Amount")
                        .font(.subheadline)
                    Spacer()
                    Text(LoanCalculatorService.formatCurrency(calculation.loanAmount))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
                
                HStack {
                    VStack(alignment: .leading) {
                        Text("Buffr Fee (15%)")
                            .font(.subheadline)
                        Text("Once-off fee")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Text(LoanCalculatorService.formatCurrency(calculation.buffrFeeAmount))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
                
                HStack {
                    VStack(alignment: .leading) {
                        Text("Regulatory & Processing")
                            .font(.subheadline)
                        Text("NAMFISA levy, stamp duty, processing")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Text(LoanCalculatorService.formatCurrency(calculation.userTotalFees))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.orange)
                }
                
                Divider()
                
                HStack {
                    Text("Total Payable")
                        .font(.headline)
                        .fontWeight(.bold)
                    Spacer()
                    Text(LoanCalculatorService.formatCurrency(calculation.totalPayable))
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    private func actionButtonsSection(assessment: AffordabilityAssessment) -> some View {
        VStack(spacing: 12) {
            Button(action: {
                // Apply for loan action
            }) {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                    Text(assessment.isEligible ? "Apply for Loan" : "Not Eligible")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(assessment.isEligible ? Color.blue : Color.gray)
                .cornerRadius(12)
            }
            .disabled(!assessment.isEligible)
            
            Button(action: {
                showingAIAssistant = true
            }) {
                HStack {
                    Image(systemName: "message.circle.fill")
                    Text("Chat with AI Assistant")
                }
                .font(.headline)
                .foregroundColor(.blue)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
            }
        }
    }
    
    // MARK: - Error Section
    private func errorSection(message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.title)
                .foregroundColor(.red)
            
            Text("Calculation Error")
                .font(.headline)
                .foregroundColor(.red)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(Color.red.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.red, lineWidth: 1)
        )
    }
    
    // MARK: - Helper Methods
    private func calculateLoan() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let loanCalculation = try LoanCalculatorService.calculateLoanDetails(
                    loanAmount: loanAmount,
                    termMonths: loanTerm,
                    monthlySalary: monthlySalary
                )
                
                let affordabilityAssessment = LoanCalculatorService.assessAffordability(
                    loanAmount: loanAmount,
                    monthlySalary: monthlySalary,
                    existingDebts: existingDebts
                )
                
                await MainActor.run {
                    self.calculation = loanCalculation
                    self.assessment = affordabilityAssessment
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    private func complianceIcon(for status: ComplianceStatus) -> String {
        switch status {
        case .compliant: return "checkmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .nonCompliant: return "xmark.circle.fill"
        }
    }
    
    private func complianceColor(for status: ComplianceStatus) -> Color {
        switch status {
        case .compliant: return .green
        case .warning: return .orange
        case .nonCompliant: return .red
        }
    }
    
    private func complianceBackgroundColor(for status: ComplianceStatus) -> Color {
        switch status {
        case .compliant: return Color.green.opacity(0.1)
        case .warning: return Color.orange.opacity(0.1)
        case .nonCompliant: return Color.red.opacity(0.1)
        }
    }
    
    private func riskLevelColor(for riskLevel: RiskLevel) -> Color {
        switch riskLevel {
        case .low: return .green
        case .medium: return .orange
        case .high: return .red
        }
    }
}

// MARK: - AI Chat View
struct AIChatView: View {
    @ObservedObject var aiService: BuffrAISystemsService
    @State private var messageText = ""
    @State private var messages: [ChatMessage] = []
    @State private var isLoading = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                // Messages
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(messages) { message in
                            ChatMessageView(message: message)
                        }
                        
                        if isLoading {
                            HStack {
                                ProgressView()
                                    .scaleEffect(0.8)
                                Text("AI is thinking...")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                        }
                    }
                    .padding()
                }
                
                // Input
                HStack {
                    TextField("Ask about your loan...", text: $messageText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .onSubmit {
                            sendMessage()
                        }
                    
                    Button("Send") {
                        sendMessage()
                    }
                    .disabled(messageText.isEmpty || isLoading)
                }
                .padding()
            }
            .navigationTitle("AI Assistant")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            addWelcomeMessage()
        }
    }
    
    private func sendMessage() {
        guard !messageText.isEmpty else { return }
        
        let userMessage = ChatMessage(
            id: UUID().uuidString,
            content: messageText,
            isUser: true,
            timestamp: Date()
        )
        
        messages.append(userMessage)
        let currentMessage = messageText
        messageText = ""
        isLoading = true
        
        Task {
            do {
                let response = try await aiService.chatWithAI(
                    userMessage: currentMessage,
                    userId: "demo_user"
                )
                
                let aiMessage = ChatMessage(
                    id: UUID().uuidString,
                    content: response,
                    isUser: false,
                    timestamp: Date()
                )
                
                await MainActor.run {
                    messages.append(aiMessage)
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    let errorMessage = ChatMessage(
                        id: UUID().uuidString,
                        content: "Sorry, I encountered an error. Please try again.",
                        isUser: false,
                        timestamp: Date()
                    )
                    messages.append(errorMessage)
                    isLoading = false
                }
            }
        }
    }
    
    private func addWelcomeMessage() {
        let welcomeMessage = ChatMessage(
            id: UUID().uuidString,
            content: "Hello! I'm your Buffr AI assistant. I can help you understand your loan calculations, provide financial advice, and answer questions about responsible lending. How can I assist you today?",
            isUser: false,
            timestamp: Date()
        )
        messages.append(welcomeMessage)
    }
}

// MARK: - Chat Message Models
struct ChatMessage: Identifiable {
    let id: String
    let content: String
    let isUser: Bool
    let timestamp: Date
}

struct ChatMessageView: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.isUser {
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text(message.content)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(16)
                    
                    Text(message.timestamp, style: .time)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text(message.content)
                        .padding()
                        .background(Color(.systemGray5))
                        .foregroundColor(.primary)
                        .cornerRadius(16)
                    
                    Text(message.timestamp, style: .time)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
        }
    }
}

// MARK: - Preview
struct LoanCalculatorView_Previews: PreviewProvider {
    static var previews: some View {
        LoanCalculatorView()
    }
}
