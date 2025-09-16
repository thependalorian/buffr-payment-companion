import SwiftUI

/// AICompanionView provides an AI-powered chat interface for financial assistance
struct AICompanionView: View {
    @StateObject private var viewModel = AICompanionViewModel()
    @State private var messageText = ""
    @State private var showingInsights = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Chat Messages
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.messages) { message in
                                ChatMessageView(message: message)
                                    .id(message.id)
                            }
                            
                            if viewModel.isLoading {
                                TypingIndicatorView()
                            }
                        }
                        .padding()
                    }
                    .onChange(of: viewModel.messages.count) { _ in
                        if let lastMessage = viewModel.messages.last {
                            withAnimation(.easeInOut(duration: 0.5)) {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }
                
                // Input Area
                VStack(spacing: 12) {
                    // Quick Actions
                    if viewModel.messages.isEmpty {
                        QuickActionsView { action in
                            messageText = action
                            sendMessage()
                        }
                    }
                    
                    // Message Input
                    HStack(spacing: 12) {
                        TextField("Ask me anything about your finances...", text: $messageText)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .onSubmit {
                                sendMessage()
                            }
                        
                        Button(action: sendMessage) {
                            Image(systemName: "paperplane.fill")
                                .foregroundColor(.white)
                                .frame(width: 36, height: 36)
                                .background(messageText.isEmpty ? Color.gray : Color.blue)
                                .clipShape(Circle())
                        }
                        .disabled(messageText.isEmpty || viewModel.isLoading)
                    }
                    .padding()
                }
                .background(Color(.systemBackground))
            }
            .navigationTitle("AI Companion")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Insights") {
                        showingInsights = true
                    }
                }
            }
            .sheet(isPresented: $showingInsights) {
                AIInsightsView()
            }
            .onAppear {
                viewModel.loadChatHistory()
            }
        }
    }
    
    private func sendMessage() {
        guard !messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        let message = messageText
        messageText = ""
        
        viewModel.sendMessage(message)
    }
}

/// Chat message view component
struct ChatMessageView: View {
    let message: AICompanionMessage
    
    var body: some View {
        HStack {
            if message.isFromUser {
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(message.content)
                        .padding(12)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    Text(formatTime(message.timestamp))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity * 0.8, alignment: .trailing)
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "brain.head.profile")
                            .foregroundColor(.blue)
                            .frame(width: 20, height: 20)
                        
                        Text(message.content)
                            .padding(12)
                            .background(Color(.systemGray5))
                            .foregroundColor(.primary)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    
                    Text(formatTime(message.timestamp))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .padding(.leading, 28)
                }
                .frame(maxWidth: .infinity * 0.8, alignment: .leading)
                
                Spacer()
            }
        }
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

/// Typing indicator view
struct TypingIndicatorView: View {
    @State private var animationOffset: CGFloat = 0
    
    var body: some View {
        HStack {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "brain.head.profile")
                    .foregroundColor(.blue)
                    .frame(width: 20, height: 20)
                
                HStack(spacing: 4) {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(Color.gray)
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
                .padding(12)
                .background(Color(.systemGray5))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            
            Spacer()
        }
        .onAppear {
            animationOffset = -4
        }
    }
}

/// Quick actions for new users
struct QuickActionsView: View {
    let onActionSelected: (String) -> Void
    
    private let quickActions = [
        "How can I improve my credit score?",
        "What's the best way to save money?",
        "Help me create a budget",
        "Explain my recent transactions",
        "What are my spending patterns?"
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Questions")
                .font(.headline)
                .foregroundColor(.primary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 8) {
                ForEach(quickActions, id: \.self) { action in
                    Button(action: {
                        onActionSelected(action)
                    }) {
                        Text(action)
                            .font(.caption)
                            .foregroundColor(.blue)
                            .padding(8)
                            .frame(maxWidth: .infinity)
                            .background(Color.blue.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
        }
        .padding()
    }
}

/// AI Insights view
struct AIInsightsView: View {
    @StateObject private var viewModel = AIInsightsViewModel()
    
    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.insights) { insight in
                    AIInsightCard(insight: insight) {
                        viewModel.markAsRead(insight)
                    } onDismiss: {
                        viewModel.dismiss(insight)
                    }
                }
            }
            .navigationTitle("AI Insights")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        // Dismiss sheet
                    }
                }
            }
            .onAppear {
                viewModel.loadInsights()
            }
        }
    }
}

/// AI Insight card component
struct AIInsightCard: View {
    let insight: AIInsights
    let onRead: () -> Void
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: insight.type.icon)
                    .foregroundColor(.blue)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(insight.title)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(insight.category.displayName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(Int(insight.confidence * 100))%")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Circle()
                        .fill(insight.priority.color)
                        .frame(width: 8, height: 8)
                }
            }
            
            Text(insight.description)
                .font(.body)
                .foregroundColor(.primary)
            
            if !insight.actionItems.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Action Items")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    
                    ForEach(insight.actionItems.prefix(3)) { item in
                        HStack {
                            Image(systemName: "checkmark.circle")
                                .foregroundColor(.green)
                                .frame(width: 16)
                            
                            Text(item.title)
                                .font(.caption)
                                .foregroundColor(.primary)
                            
                            Spacer()
                        }
                    }
                }
            }
            
            HStack {
                Button("Mark as Read") {
                    onRead()
                }
                .font(.caption)
                .foregroundColor(.blue)
                
                Spacer()
                
                Button("Dismiss") {
                    onDismiss()
                }
                .font(.caption)
                .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

/// AI Companion ViewModel
class AICompanionViewModel: ObservableObject {
    @Published var messages: [AICompanionMessage] = []
    @Published var isLoading = false
    @Published var error: Error?
    
    private let aiService: AIService
    
    init() {
        // Initialize with service locator
        self.aiService = ServiceLocator.shared.aiService
    }
    
    func loadChatHistory() {
        aiService.fetchChatHistory()
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.error = error
                    }
                },
                receiveValue: { [weak self] messages in
                    self?.messages = messages
                }
            )
            .store(in: &cancellables)
    }
    
    func sendMessage(_ content: String) {
        let userMessage = AICompanionMessage(
            id: UUID(),
            userId: UUID(), // Current user ID
            content: content,
            type: .text,
            timestamp: Date(),
            isFromUser: true,
            attachments: nil,
            suggestions: nil
        )
        
        messages.append(userMessage)
        isLoading = true
        
        aiService.sendMessage(content)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.error = error
                    }
                },
                receiveValue: { [weak self] response in
                    self?.messages.append(response)
                }
            )
            .store(in: &cancellables)
    }
    
    private var cancellables = Set<AnyCancellable>()
}

/// AI Insights ViewModel
class AIInsightsViewModel: ObservableObject {
    @Published var insights: [AIInsights] = []
    @Published var isLoading = false
    @Published var error: Error?
    
    private let aiService: AIService
    
    init() {
        self.aiService = ServiceLocator.shared.aiService
    }
    
    func loadInsights() {
        isLoading = true
        
        aiService.fetchInsights()
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.error = error
                    }
                },
                receiveValue: { [weak self] insights in
                    self?.insights = insights
                }
            )
            .store(in: &cancellables)
    }
    
    func markAsRead(_ insight: AIInsights) {
        aiService.markInsightAsRead(insightId: insight.id)
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { [weak self] updatedInsight in
                    if let index = self?.insights.firstIndex(where: { $0.id == insight.id }) {
                        self?.insights[index] = updatedInsight
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    func dismiss(_ insight: AIInsights) {
        aiService.dismissInsight(insightId: insight.id)
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { [weak self] updatedInsight in
                    if let index = self?.insights.firstIndex(where: { $0.id == insight.id }) {
                        self?.insights[index] = updatedInsight
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    private var cancellables = Set<AnyCancellable>()
}

#Preview {
    AICompanionView()
}