import SwiftUI

// MARK: - Adumo Test View
struct AdumoTestView: View {
    @StateObject private var adumoService = AdumoIntegrationService()
    @State private var selectedTestCard: AdumoTestCard?
    @State private var testAmount: String = "10.00"
    @State private var merchantReference: String = ""
    @State private var showingPaymentResult = false
    @State private var paymentResult: AdumoVirtualPaymentResponse?
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: .buffrSpacingL) {
                    headerSection
                    connectionSection
                    testConfigurationSection
                    testCardsSection
                    paymentTestSection
                    if showingPaymentResult {
                        paymentResultSection
                    }
                }
                .padding(.buffrSpacingL)
            }
            .navigationTitle("Adumo Integration Test")
            .background(Color.buffrBackground)
        }
        .onAppear {
            generateMerchantReference()
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: .buffrSpacingM) {
            Image(systemName: "creditcard.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.buffrPrimary)
            
            Text("Adumo Payment Integration")
                .font(.buffrTitle2)
                .fontWeight(.bold)
                .foregroundColor(.buffrTextPrimary)
            
            Text("Test Adumo Online Virtual Payment Solution")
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
                    .fill(adumoService.isConnected ? Color.buffrSuccess : Color.buffrError)
                    .frame(width: 12, height: 12)
                
                Text(adumoService.isConnected ? "Connected to Adumo" : "Not Connected")
                    .font(.buffrBody)
                    .foregroundColor(.buffrTextPrimary)
                
                Spacer()
                
                if adumoService.isLoading {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
            
            if let errorMessage = adumoService.errorMessage {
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
    
    // MARK: - Test Configuration Section
    
    private var testConfigurationSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            Text("Test Configuration")
                .font(.buffrHeadline)
                .fontWeight(.semibold)
                .foregroundColor(.buffrTextPrimary)
            
            VStack(spacing: .buffrSpacingM) {
                HStack {
                    Text("Amount (NAD)")
                        .font(.buffrBody)
                        .foregroundColor(.buffrTextPrimary)
                        .frame(width: 120, alignment: .leading)
                    
                    TextField("0.00", text: $testAmount)
                        .textFieldStyle(BuffrTextFieldStyle())
                        .keyboardType(.decimalPad)
                }
                
                HStack {
                    Text("Reference")
                        .font(.buffrBody)
                        .foregroundColor(.buffrTextPrimary)
                        .frame(width: 120, alignment: .leading)
                    
                    TextField("Merchant Reference", text: $merchantReference)
                        .textFieldStyle(BuffrTextFieldStyle())
                }
            }
        }
        .padding(.buffrSpacingL)
        .background(Color.buffrCardBackground)
        .cornerRadius(.buffrCornerRadiusL)
    }
    
    // MARK: - Test Cards Section
    
    private var testCardsSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            Text("Test Cards")
                .font(.buffrHeadline)
                .fontWeight(.semibold)
                .foregroundColor(.buffrTextPrimary)
            
            Text("Select a test card to simulate payment processing")
                .font(.buffrCaption)
                .foregroundColor(.buffrTextSecondary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: .buffrSpacingM) {
                ForEach(AdumoTestCard.testCards) { card in
                    TestCardView(
                        card: card,
                        isSelected: selectedTestCard?.id == card.id
                    ) {
                        selectedTestCard = card
                    }
                }
            }
        }
        .padding(.buffrSpacingL)
        .background(Color.buffrCardBackground)
        .cornerRadius(.buffrCornerRadiusL)
    }
    
    // MARK: - Payment Test Section
    
    private var paymentTestSection: some View {
        VStack(spacing: .buffrSpacingM) {
            Button(action: processTestPayment) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .scaleEffect(0.8)
                            .foregroundColor(.white)
                    } else {
                        Image(systemName: "creditcard")
                    }
                    
                    Text("Process Test Payment")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.buffrSpacingM)
                .background(
                    selectedTestCard != nil && !testAmount.isEmpty && !merchantReference.isEmpty
                    ? Color.buffrPrimary
                    : Color.buffrTextSecondary
                )
                .foregroundColor(.white)
                .cornerRadius(.buffrCornerRadiusM)
            }
            .disabled(selectedTestCard == nil || testAmount.isEmpty || merchantReference.isEmpty || isLoading)
            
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
    
    // MARK: - Payment Result Section
    
    private var paymentResultSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            Text("Payment Result")
                .font(.buffrHeadline)
                .fontWeight(.semibold)
                .foregroundColor(.buffrTextPrimary)
            
            if let result = paymentResult {
                VStack(spacing: .buffrSpacingS) {
                    HStack {
                        Text("Status:")
                            .font(.buffrBody)
                            .foregroundColor(.buffrTextSecondary)
                        
                        Spacer()
                        
                        Text(result.status)
                            .font(.buffrBody)
                            .fontWeight(.semibold)
                            .foregroundColor(result.isSuccessful ? .buffrSuccess : .buffrError)
                    }
                    
                    HStack {
                        Text("Result Code:")
                            .font(.buffrBody)
                            .foregroundColor(.buffrTextSecondary)
                        
                        Spacer()
                        
                        Text("\(result.result)")
                            .font(.buffrBody)
                            .fontWeight(.semibold)
                            .foregroundColor(.buffrTextPrimary)
                    }
                    
                    HStack {
                        Text("Transaction ID:")
                            .font(.buffrBody)
                            .foregroundColor(.buffrTextSecondary)
                        
                        Spacer()
                        
                        Text(result.transactionIndex)
                            .font(.buffrCaption)
                            .foregroundColor(.buffrTextPrimary)
                    }
                    
                    HStack {
                        Text("Amount:")
                            .font(.buffrBody)
                            .foregroundColor(.buffrTextSecondary)
                        
                        Spacer()
                        
                        Text("NAD \(String(format: "%.2f", result.amount))")
                            .font(.buffrBody)
                            .fontWeight(.semibold)
                            .foregroundColor(.buffrTextPrimary)
                    }
                    
                    if let errorMessage = result.errorMessage {
                        HStack {
                            Text("Error:")
                                .font(.buffrBody)
                                .foregroundColor(.buffrTextSecondary)
                            
                            Spacer()
                            
                            Text(errorMessage)
                                .font(.buffrCaption)
                                .foregroundColor(.buffrError)
                        }
                    }
                }
            }
        }
        .padding(.buffrSpacingL)
        .background(Color.buffrCardBackground)
        .cornerRadius(.buffrCornerRadiusL)
    }
    
    // MARK: - Helper Methods
    
    private func generateMerchantReference() {
        let timestamp = Int(Date().timeIntervalSince1970)
        merchantReference = "BUFFR_TEST_\(timestamp)"
    }
    
    private func processTestPayment() {
        guard let testCard = selectedTestCard,
              let amount = Double(testAmount) else {
            errorMessage = "Please select a test card and enter a valid amount"
            return
        }
        
        isLoading = true
        errorMessage = nil
        showingPaymentResult = false
        
        Task {
            do {
                let paymentRequest = adumoService.createVirtualPaymentRequest(
                    amount: amount,
                    merchantReference: merchantReference,
                    applicationID: testCard.applicationID,
                    successURL: "https://buffr.app/success",
                    failedURL: "https://buffr.app/failed",
                    additionalData: [
                        "testCard": testCard.cardNumber,
                        "expectedResult": testCard.expectedResult
                    ]
                )
                
                let result = try await adumoService.processVirtualPayment(paymentRequest)
                
                await MainActor.run {
                    self.paymentResult = result
                    self.showingPaymentResult = true
                    self.isLoading = false
                }
                
            } catch {
                await MainActor.run {
                    self.errorMessage = "Payment failed: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
}

// MARK: - Test Card View

struct TestCardView: View {
    let card: AdumoTestCard
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: .buffrSpacingS) {
                HStack {
                    Image(systemName: cardIcon)
                        .foregroundColor(cardColor)
                    
                    Text(card.cardType)
                        .font(.buffrCaption)
                        .fontWeight(.semibold)
                        .foregroundColor(.buffrTextPrimary)
                    
                    Spacer()
                    
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.buffrSuccess)
                    }
                }
                
                Text(card.description)
                    .font(.buffrCaption2)
                    .foregroundColor(.buffrTextSecondary)
                    .multilineTextAlignment(.leading)
                
                Text(card.expectedResult)
                    .font(.buffrCaption2)
                    .fontWeight(.semibold)
                    .foregroundColor(expectedResultColor)
            }
            .padding(.buffrSpacingS)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                isSelected
                ? Color.buffrPrimary.opacity(0.1)
                : Color.buffrCardBackground
            )
            .overlay(
                RoundedRectangle(cornerRadius: .buffrCornerRadiusS)
                    .stroke(
                        isSelected ? Color.buffrPrimary : Color.buffrBorder,
                        lineWidth: isSelected ? 2 : 1
                    )
            )
            .cornerRadius(.buffrCornerRadiusS)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var cardIcon: String {
        switch card.cardType.lowercased() {
        case "visa":
            return "creditcard"
        case "mastercard":
            return "creditcard"
        case "amex":
            return "creditcard"
        case "diners":
            return "creditcard"
        case "maestro":
            return "creditcard"
        default:
            return "creditcard"
        }
    }
    
    private var cardColor: Color {
        switch card.cardType.lowercased() {
        case "visa":
            return .blue
        case "mastercard":
            return .red
        case "amex":
            return .green
        case "diners":
            return .orange
        case "maestro":
            return .purple
        default:
            return .buffrTextSecondary
        }
    }
    
    private var expectedResultColor: Color {
        switch card.expectedResult.lowercased() {
        case "successful":
            return .buffrSuccess
        case "failed", "declined":
            return .buffrError
        default:
            return .buffrTextSecondary
        }
    }
}

// MARK: - Buffr Text Field Style

struct BuffrTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(.buffrSpacingS)
            .background(Color.buffrInputBackground)
            .cornerRadius(.buffrCornerRadiusS)
            .overlay(
                RoundedRectangle(cornerRadius: .buffrCornerRadiusS)
                    .stroke(Color.buffrBorder, lineWidth: 1)
            )
    }
}

#Preview {
    AdumoTestView()
}
