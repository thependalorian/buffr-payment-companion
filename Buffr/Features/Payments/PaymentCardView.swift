//
//  PaymentCardView.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import SwiftUI

// MARK: - Payment Card View
struct PaymentCardView: View {
    let cardType: CardType
    let cardNumber: String
    let holderName: String
    let expiryDate: String
    let isDefault: Bool
    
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
                    .tracking(2)
                
                HStack {
                    Text(holderName.uppercased())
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
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isDefault ? Color.white : Color.clear, lineWidth: 2)
        )
    }
    
    private var cardTypeIcon: some View {
        Image(systemName: cardType == .mastercard ? "creditcard.fill" : "creditcard")
            .font(.title)
            .foregroundColor(.white)
    }
    
    private var cardGradient: LinearGradient {
        switch cardType {
        case .mastercard:
            return LinearGradient(
                colors: [Color.buffrPrimary, Color.buffrSecondary],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .visa:
            return LinearGradient(
                colors: [Color(red: 0.0, green: 0.2, blue: 0.6), Color(red: 0.0, green: 0.4, blue: 0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
    
    private var maskedCardNumber: String {
        let lastFour = String(cardNumber.suffix(4))
        return "•••• •••• •••• \(lastFour)"
    }
}

// MARK: - Card Type Enum
enum CardType: String, CaseIterable {
    case mastercard = "mastercard"
    case visa = "visa"
    
    var displayName: String {
        switch self {
        case .mastercard:
            return "MasterCard"
        case .visa:
            return "Visa"
        }
    }
}

// MARK: - Card List View
struct PaymentCardListView: View {
    @State private var cards: [PaymentCard] = [
        PaymentCard(
            id: "1",
            type: .mastercard,
            number: "1234567890123456",
            holderName: "John Doe",
            expiryDate: "12/25",
            isDefault: true
        ),
        PaymentCard(
            id: "2",
            type: .visa,
            number: "9876543210987654",
            holderName: "John Doe",
            expiryDate: "08/26",
            isDefault: false
        )
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            HStack {
                Text("Payment Cards")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                
                Spacer()
                
                Button("Add Card") {
                    // Add card action
                }
                .font(.buffrCaption1)
                .foregroundColor(.buffrPrimary)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: .buffrSpacingM) {
                    ForEach(cards) { card in
                        PaymentCardView(
                            cardType: card.type,
                            cardNumber: card.number,
                            holderName: card.holderName,
                            expiryDate: card.expiryDate,
                            isDefault: card.isDefault
                        )
                        .frame(width: 280)
                    }
                }
                .padding(.horizontal, .buffrSpacingM)
            }
        }
    }
}

// MARK: - Payment Card Model
struct PaymentCard: Identifiable {
    let id: String
    let type: CardType
    let number: String
    let holderName: String
    let expiryDate: String
    let isDefault: Bool
}

// MARK: - Preview
struct PaymentCardView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            PaymentCardView(
                cardType: .mastercard,
                cardNumber: "1234567890123456",
                holderName: "John Doe",
                expiryDate: "12/25",
                isDefault: true
            )
            
            PaymentCardView(
                cardType: .visa,
                cardNumber: "9876543210987654",
                holderName: "Jane Smith",
                expiryDate: "08/26",
                isDefault: false
            )
        }
        .padding()
        .background(Color.buffrBackground)
    }
}
