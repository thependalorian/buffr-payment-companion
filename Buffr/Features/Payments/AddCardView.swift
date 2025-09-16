import SwiftUI

struct AddCardView: View {
    @State private var cardNumber = ""
    @State private var holderName = ""
    @State private var expiryDate = ""
    @State private var cvv = ""

    var body: some View {
        ScrollView {
            VStack(spacing: .buffrSpacingL) {
                PaymentCardView(cardType: .mastercard, cardNumber: cardNumber, holderName: holderName, expiryDate: expiryDate)

                VStack(spacing: .buffrSpacingM) {
                    TextField("Card Number", text: $cardNumber)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    TextField("Card Holder Name", text: $holderName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    HStack {
                        TextField("Expiry Date (MM/YY)", text: $expiryDate)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                        TextField("CVV", text: $cvv)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                }

                Button(action: {
                    // Add card action
                }) {
                    Text("Add Card")
                        .font(.buffrHeadline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.buffrPrimary)
                        .cornerRadius(12)
                }
            }
            .padding()
        }
        .navigationTitle("Add Card")
        .background(Color.buffrBackground)
    }
}

struct PaymentCardView: View {
    let cardType: CardType
    let cardNumber: String
    let holderName: String
    let expiryDate: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingL) {
            HStack {
                Spacer()
                cardTypeIcon
            }
            
            Spacer()
            
            VStack(alignment: .leading, spacing: .buffrSpacingS) {
                Text(maskedCardNumber)
                    .font(.buffrTitle3)
                    .foregroundColor(.white)
                
                HStack {
                    Text(holderName)
                        .font(.buffrSubheadline)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text(expiryDate)
                        .font(.buffrSubheadline)
                        .foregroundColor(.white)
                }
            }
        }
        .padding(.buffrSpacingL)
        .frame(height: 200)
        .background(cardGradient)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
    
    private var cardTypeIcon: some View {
        Image(systemName: cardType == .mastercard ? "creditcard.fill" : "creditcard")
            .font(.title)
            .foregroundColor(.white)
    }
    
    private var cardGradient: LinearGradient {
        LinearGradient(
            colors: [Color.buffrPrimary, Color.buffrSecondary],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    private var maskedCardNumber: String {
        let lastFour = String(cardNumber.suffix(4))
        return "•••• •••• •••• \(lastFour)"
    }
}

enum CardType {
    case mastercard
    case visa
}

#Preview {
    AddCardView()
}
