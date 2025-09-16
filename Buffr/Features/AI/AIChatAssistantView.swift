//
//  AIChatAssistantView.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-14.
//  AI Chat Assistant interface for Buffr AI Companion
//

import SwiftUI
import Combine

struct AIChatAssistantView: View {
    @State private var deepSeekService: DeepSeekService
    @State private var messages: [ChatMessage] = []
    @State private var currentMessage = ""
    @State private var showingAPIKeyAlert = false
    @State private var apiKeyInput = ""
    @State private var isFirstLaunch = true
    
    init() {
        // Initialize with empty API key - will be loaded from keychain
        _deepSeekService = State(initialValue: DeepSeekService(apiKey: ""))
        
        // Store the API key if it's not already stored
        if !KeychainHelper.shared.hasAPIKey() {
            let apiKey = "sk-fba9622dfe0d4ef4b9459444fc4df127"
            _ = KeychainHelper.shared.saveAPIKey(apiKey)
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Chat Messages
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            if messages.isEmpty {
                                welcomeMessage
                            }
                            
                            ForEach(messages) { message in
                                ChatBubbleView(message: message)
                                    .id(message.id)
                            }
                            
                            if deepSeekService.isLoading {
                                TypingIndicatorView()
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                    }
                    .onChange(of: messages.count) { _ in
                        if let lastMessage = messages.last {
                            withAnimation(.easeInOut(duration: 0.5)) {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }
                
                Divider()
                
                // Message Input
                messageInputView
            }
            .navigationTitle("Buffr AI Companion")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            loadAPIKey()
            if isFirstLaunch {
                addWelcomeMessage()
                isFirstLaunch = false
            }
        }
        .alert(isPresented: $showingAPIKeyAlert) {
            Alert(
                title: Text("API Key Configuration"),
                message: Text("Enter your DeepSeek API key to enable AI chat functionality."),
                primaryButton: .default(Text("Save")) {
                    saveAPIKey()
                },
                secondaryButton: .cancel(Text("Cancel"))
            )
        }
    }
    
    // MARK: - Welcome Message
    private var welcomeMessage: some View {
        VStack(spacing: 16) {
            Image(systemName: "brain.head.profile")
                .font(.system(size: 60))
                .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
            
            Text("Welcome to Buffr AI Companion!")
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            Text("I'm here to help you with your financial questions, provide budgeting advice, and guide you through the Buffr app.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("I can help you with:")
                    .font(.headline)
                    .padding(.top)
                
                FeatureRow(icon: "dollarsign.circle", text: "Budget planning and savings tips")
                FeatureRow(icon: "chart.line.uptrend.xyaxis", text: "Understanding your spending patterns")
                FeatureRow(icon: "creditcard", text: "Transaction explanations")
                FeatureRow(icon: "graduationcap", text: "Financial education")
                FeatureRow(icon: "questionmark.circle", text: "App navigation help")
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
            .padding(.horizontal)
        }
        .padding(.vertical, 20)
    }
    
    // MARK: - Message Input View
    private var messageInputView: some View {
        HStack(spacing: 12) {
            TextField("Ask me anything about your finances...", text: $currentMessage)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .disabled(deepSeekService.isLoading)
            
            Button(action: sendMessage) {
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 36, height: 36)
                    .background(
                        currentMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || deepSeekService.isLoading
                        ? Color.gray
                        : Color(red: 0.0, green: 0.7, blue: 0.85)
                    )
                    .clipShape(Circle())
            }
            .disabled(currentMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || deepSeekService.isLoading)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
    }
    
    // MARK: - Helper Methods
    
    private func addWelcomeMessage() {
        let welcomeMsg = ChatMessage(
            content: "Hello! I'm your Buffr AI Companion. How can I help you with your finances today?",
            isUser: false
        )
        messages.append(welcomeMsg)
    }
    
    private func sendMessage() {
        let messageText = currentMessage.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !messageText.isEmpty else { return }
        
        // Add user message
        let userMessage = ChatMessage(content: messageText, isUser: true)
        messages.append(userMessage)
        currentMessage = ""
        
        // Send to AI
        deepSeekService.sendMessage(messageText, conversationHistory: messages)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        let errorMessage = ChatMessage(
                            content: "I'm sorry, I encountered an error: \(error.localizedDescription). Please try again.",
                            isUser: false
                        )
                        messages.append(errorMessage)
                    }
                },
                receiveValue: { response in
                    let aiMessage = ChatMessage(content: response, isUser: false)
                    messages.append(aiMessage)
                }
            )
            .store(in: &cancellables)
    }
    
    private func loadAPIKey() {
        if let apiKey = KeychainHelper.shared.getAPIKey(), !apiKey.isEmpty {
            self.apiKeyInput = apiKey
            self.deepSeekService = DeepSeekService(apiKey: apiKey)
        } else {
            self.showingAPIKeyAlert = true
        }
    }

    private func saveAPIKey() {
        if KeychainHelper.shared.saveAPIKey(apiKeyInput) {
            self.deepSeekService = DeepSeekService(apiKey: apiKeyInput)
        }
    }
    
    @State private var cancellables = Set<AnyCancellable>()
}

// MARK: - Chat Bubble View
struct ChatBubbleView: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.isUser {
                Spacer(minLength: 50)
                VStack(alignment: .trailing, spacing: 4) {
                    Text(message.content)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color(red: 0.0, green: 0.7, blue: 0.85))
                        .foregroundColor(.white)
                        .clipShape(ChatBubbleShape(isUser: true))
                    
                    Text(formatTime(message.timestamp))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 16))
                            .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                            .padding(.top, 4)
                        
                        Text(message.content)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color(.systemGray5))
                            .foregroundColor(.primary)
                            .clipShape(ChatBubbleShape(isUser: false))
                    }
                    
                    Text(formatTime(message.timestamp))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .padding(.leading, 24)
                }
                Spacer(minLength: 50)
            }
        }
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Chat Bubble Shape
struct ChatBubbleShape: Shape {
    let isUser: Bool
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: isUser ? [.topLeft, .topRight, .bottomLeft] : [.topLeft, .topRight, .bottomRight],
            cornerRadii: CGSize(width: 18, height: 18)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Typing Indicator
struct TypingIndicatorView: View {
    @State private var animationOffset: CGFloat = 0
    
    var body: some View {
        HStack {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 16))
                    .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                    .padding(.top, 4)
                
                HStack(spacing: 4) {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(Color(.systemGray3))
                            .frame(width: 8, height: 8)
                            .offset(y: animationOffset)
                            .animation(
                                Animation.easeInOut(duration: 0.6)
                                    .repeatForever()
                                    .delay(Double(index) * 0.2),
                                value: animationOffset
                            )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(.systemGray5))
                .clipShape(ChatBubbleShape(isUser: false))
            }
            Spacer(minLength: 50)
        }
        .onAppear {
            animationOffset = -4
        }
    }
}

// MARK: - Feature Row
struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                .frame(width: 20)
            
            Text(text)
                .font(.subheadline)
                .foregroundColor(.primary)
            
            Spacer()
        }
    }
}

// MARK: - Preview
struct AIChatAssistantView_Previews: PreviewProvider {
    static var previews: some View {
        AIChatAssistantView()
    }
}
