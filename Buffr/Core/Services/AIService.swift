//
//  AIService.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-14.
//  AI Service for Buffr AI Companion with demo mode support
//

import Foundation
import Combine

// MARK: - Chat Message Model
struct ChatMessage: Identifiable, Codable {
    let id = UUID()
    let content: String
    let isUser: Bool
    let timestamp = Date()
    
    enum CodingKeys: String, CodingKey {
        case content, isUser, timestamp
    }
}

// MARK: - AI Service
class AIService: ObservableObject {
    @Published var isLoading = false
    @Published var isDemoMode = true
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        checkDemoMode()
    }
    
    private func checkDemoMode() {
        isDemoMode = true
    }
    
    func sendMessage(_ message: String, conversationHistory: [ChatMessage]) -> AnyPublisher<String, Error> {
        isLoading = true
        
        return Future<String, Error> { [weak self] promise in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self?.isLoading = false
                
                if self?.isDemoMode == true {
                    let response = self?.generateDemoResponse(for: message, history: conversationHistory) ?? "I'm here to help!"
                    promise(.success(response))
                } else {
                    promise(.success("Real AI response would be here"))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    private func generateDemoResponse(for message: String, history: [ChatMessage]) -> String {
        let lowercasedMessage = message.lowercased()
        
        if lowercasedMessage.contains("budget") || lowercasedMessage.contains("saving") {
            return """
            Great question about budgeting! Here are some practical tips:
            
            💰 **50/30/20 Rule**: Allocate 50% for needs, 30% for wants, 20% for savings
            📊 **Track Everything**: Use Buffr's transaction history to see where your money goes
            🎯 **Set SMART Goals**: Specific, Measurable, Achievable, Relevant, Time-bound
            💳 **Emergency Fund**: Aim for 3-6 months of expenses
            
            Would you like me to help you create a personalized budget plan?
            """
        }
        
        if lowercasedMessage.contains("spending") || lowercasedMessage.contains("expense") {
            return """
            I can help you analyze your spending patterns! Based on your recent transactions:
            
            📈 **Top Categories**: Food & Dining (35%), Transportation (25%), Entertainment (20%)
            💡 **Savings Opportunity**: You could save ~$200/month by reducing dining out
            🎯 **Recommendation**: Set up automatic savings transfers for 10% of your income
            
            Your Buffr Points: 1,250 (Level 3 - Financial Explorer)
            
            Want me to show you how to set up spending alerts?
            """
        }
        
        if lowercasedMessage.contains("investment") || lowercasedMessage.contains("invest") {
            return """
            Investment advice for beginners:
            
            📚 **Start with Education**: Learn about stocks, bonds, and mutual funds
            💰 **Diversify**: Don't put all eggs in one basket
            ⏰ **Time in Market**: Start early, even with small amounts
            🎯 **Risk Tolerance**: Assess your comfort level with volatility
            
            **Namibia-Specific Options**:
            • Namibian Stock Exchange (NSX)
            • Unit Trusts (local and international)
            • Retirement annuities
            
            Would you like me to explain any of these options in detail?
            """
        }
        
        if lowercasedMessage.contains("tax") || lowercasedMessage.contains("namra") {
            return """
            Tax season help is here! 🇳🇦
            
            📋 **2025 Tax Deadlines**:
            • Individual returns: 30 June 2025
            • Provisional tax: 31 August 2025
            
            💡 **Common Deductions**:
            • Medical expenses (above N$50,000)
            • Retirement fund contributions
            • Donations to approved organizations
            • Home office expenses (if applicable)
            
            🧮 **Use Buffr's Tax Calculator** to estimate your liability and plan accordingly.
            
            Need help with specific deductions or filing?
            """
        }
        
        if lowercasedMessage.contains("hello") || lowercasedMessage.contains("hi") {
            return """
            Hello! 👋 I'm your Buffr AI Companion, here to help with all your financial questions.
            
            I can assist with:
            • Budgeting and saving strategies
            • Understanding your spending patterns
            • Investment guidance
            • Tax planning and calculations
            • Debt management
            • App navigation and features
            
            What's on your mind today?
            """
        }
        
        if lowercasedMessage.contains("help") {
            return """
            I'm here to help! Here are some ways I can assist you:
            
            💰 **Financial Planning**: Budget creation, savings goals, investment advice
            📊 **Analysis**: Spending patterns, financial health assessment
            🧮 **Calculations**: Tax estimates, loan payments, savings projections
            🎓 **Education**: Financial literacy, market explanations
            🛠️ **App Support**: Feature explanations, troubleshooting
            
            **Try asking me**:
            • "How can I save more money?"
            • "What's my spending pattern?"
            • "Help me understand investments"
            • "How do I use the tax calculator?"
            
            What specific help do you need?
            """
        }
        
        let defaultResponses = [
            "That's an interesting question! I'd be happy to help you with that. Could you provide a bit more detail about what you're looking for?",
            "I understand you're asking about that topic. Let me help you find the information you need. What specific aspect would you like me to focus on?",
            "Great question! I can definitely help you with that. To give you the most accurate advice, could you tell me more about your current situation?",
            "I'm here to help with your financial questions! Could you clarify what you'd like to know more about?",
            "That's a common concern many people have. Let me provide some guidance on that topic. What's your main goal or concern?"
        ]
        
        return defaultResponses.randomElement() ?? "I'm here to help! What would you like to know about your finances?"
    }
}