//
//  AICompanionService.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import Foundation
import AVFoundation
import Speech
import Combine

// MARK: - Chat Message Model
struct ChatMessage: Identifiable, Codable {
    let id = UUID()
    let content: String
    let isFromUser: Bool
    let timestamp: Date
    let messageType: MessageType
    
    enum MessageType: String, Codable {
        case text
        case voice
        case quickAction
        case system
    }
}

// MARK: - AI Companion Service
class AICompanionService: NSObject, ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var isTyping = false
    @Published var isListening = false
    
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    
    // Services
    private let dynamicTaxService: DynamicTaxService
    private let fineractService: FineractAPIService
    
    private var cancellables = Set<AnyCancellable>()
    
    override init() {
        // Initialize services
        self.fineractService = FineractAPIService()
        self.dynamicTaxService = DynamicTaxService(
            apiClient: APIClient(),
            fineractService: fineractService
        )
        
        super.init()
        setupSpeechRecognition()
    }
    
    // MARK: - Public Methods
    func initializeAI() {
        addWelcomeMessage()
    }
    
    func sendMessage(_ text: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        // Add user message
        let userMessage = ChatMessage(
            content: text,
            isFromUser: true,
            timestamp: Date(),
            messageType: .text
        )
        messages.append(userMessage)
        
        // Process message and generate response
        processMessage(text)
    }
    
    func sendQuickMessage(_ text: String) {
        sendMessage(text)
    }
    
    func startVoiceInput() {
        guard !isListening else { return }
        
        // Request speech recognition authorization
        SFSpeechRecognizer.requestAuthorization { [weak self] authStatus in
            DispatchQueue.main.async {
                switch authStatus {
                case .authorized:
                    self?.startRecording()
                case .denied, .restricted, .notDetermined:
                    self?.addSystemMessage("Speech recognition not available. Please check your permissions.")
                @unknown default:
                    break
                }
            }
        }
    }
    
    func stopVoiceInput() {
        guard isListening else { return }
        
        audioEngine.stop()
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        
        isListening = false
    }
    
    // MARK: - Tax Calculation Methods
    
    func calculateTax(income: Decimal, year: Int, isBusiness: Bool, sezQualified: Bool = false) {
        isTyping = true
        
        dynamicTaxService.calculateTax(
            year: year,
            income: income,
            isBusiness: isBusiness,
            sezQualified: sezQualified
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { [weak self] completion in
                self?.isTyping = false
                if case .failure(let error) = completion {
                    self?.addSystemMessage("Tax calculation failed: \(error.localizedDescription)")
                }
            },
            receiveValue: { [weak self] result in
                self?.handleTaxCalculationResult(result, year: year, income: income)
            }
        )
        .store(in: &cancellables)
    }
    
    private func handleTaxCalculationResult(_ result: TaxCalculationResult, year: Int, income: Decimal) {
        let taxType = result.breakdown.taxBrackets.isEmpty ? "business" : "individual"
        let formattedIncome = NumberFormatter.currency.string(from: NSDecimalNumber(decimal: income)) ?? "N$\(income)"
        let formattedTax = NumberFormatter.currency.string(from: NSDecimalNumber(decimal: result.taxOwed)) ?? "N$\(result.taxOwed)"
        
        let response = """
        Tax Calculation for \(year):
        
        Income: \(formattedIncome)
        Tax Type: \(taxType.capitalized)
        Tax Owed: \(formattedTax)
        Effective Rate: \(String(format: "%.2f", result.effectiveRate))%
        
        Breakdown:
        • Gross Income: \(formattedIncome)
        • Deductions: N$\(result.breakdown.deductions)
        • Taxable Income: N$\(result.breakdown.taxableIncome)
        
        This calculation uses the current tax rates for \(year). Tax rates are updated annually and integrated with our Fineract banking system for accuracy.
        """
        
        let aiMessage = ChatMessage(
            content: response,
            isFromUser: false,
            timestamp: Date(),
            messageType: .text
        )
        messages.append(aiMessage)
    }
    
    // MARK: - Private Methods
    private func addWelcomeMessage() {
        let welcomeMessage = ChatMessage(
            content: "Welcome to Buffr AI Assistant! I'm here to help you with your financial needs. You can ask me about your account, transactions, or get financial advice.",
            isFromUser: false,
            timestamp: Date(),
            messageType: .system
        )
        messages.append(welcomeMessage)
    }
    
    private func addSystemMessage(_ content: String) {
        let systemMessage = ChatMessage(
            content: content,
            isFromUser: false,
            timestamp: Date(),
            messageType: .system
        )
        messages.append(systemMessage)
    }
    
    private func processMessage(_ text: String) {
        isTyping = true
        
        // Simulate AI processing delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.generateResponse(for: text)
            self?.isTyping = false
        }
    }
    
    private func generateResponse(for input: String) {
        let response = generateAIResponse(for: input)
        
        let aiMessage = ChatMessage(
            content: response,
            isFromUser: false,
            timestamp: Date(),
            messageType: .text
        )
        messages.append(aiMessage)
    }
    
    private func generateAIResponse(for input: String) -> String {
        let lowercaseInput = input.lowercased()
        
        // Balance inquiries
        if lowercaseInput.contains("balance") || lowercaseInput.contains("account") {
            return "Your current account balance is N$2,450.00. You have 3 active wallets with a total balance of N$2,450.00 across all currencies. Would you like me to show you a breakdown by wallet?"
        }
        
        // Transaction history
        if lowercaseInput.contains("transaction") || lowercaseInput.contains("history") {
            return "I can help you view your transaction history. You have 15 transactions this month, with your most recent being a payment of N$150.00 to Pick n Pay yesterday. Would you like to see more details?"
        }
        
        // Send money
        if lowercaseInput.contains("send") && lowercaseInput.contains("money") {
            return "I can help you send money! You can send money to other Buffr users, bank accounts, or use QR codes. What type of transfer would you like to make?"
        }
        
        // Tax calculation
        if lowercaseInput.contains("tax") || lowercaseInput.contains("calculate") {
            // Try to extract income and year from the input
            let incomePattern = #"(\d+(?:,\d{3})*(?:\.\d{2})?)"#
            let yearPattern = #"(20\d{2})"#
            
            let incomeMatch = input.range(of: incomePattern, options: .regularExpression)
            let yearMatch = input.range(of: yearPattern, options: .regularExpression)
            
            if let incomeRange = incomeMatch, let yearRange = yearMatch {
                let incomeString = String(input[incomeRange]).replacingOccurrences(of: ",", with: "")
                let yearString = String(input[yearRange])
                
                if let income = Decimal(string: incomeString), let year = Int(yearString) {
                    // Determine if it's business or individual
                    let isBusiness = lowercaseInput.contains("business") || lowercaseInput.contains("company") || lowercaseInput.contains("corporate")
                    let isSEZ = lowercaseInput.contains("sez") || lowercaseInput.contains("special economic zone")
                    
                    // Perform actual tax calculation
                    calculateTax(income: income, year: year, isBusiness: isBusiness, sezQualified: isSEZ)
                    return "Calculating your tax for \(year) with income of N$\(incomeString)..."
                }
            }
            
            return "I can help you calculate your tax obligations using the current Namibia tax rates. Please provide your annual income amount and the tax year (e.g., 'Calculate tax for N$100,000 in 2025'). Are you calculating for individual income tax or business tax?"
        }
        
        // Savings advice
        if lowercaseInput.contains("save") || lowercaseInput.contains("savings") {
            return "Great question about savings! Based on your spending patterns, I recommend setting aside 20% of your income. You could save N$490 monthly if you follow the 50/30/20 rule. Would you like me to help you set up a savings goal?"
        }
        
        // Investment advice removed for liability reasons
        if lowercaseInput.contains("invest") || lowercaseInput.contains("investment") {
            return "I can help you with savings strategies and financial planning, but I don't provide specific investment advice. For investment guidance, please consult with a qualified financial advisor. Would you like help with savings goals instead?"
        }
        
        // Budget planning
        if lowercaseInput.contains("budget") || lowercaseInput.contains("planning") {
            return "I can help you create a budget! Based on your income and expenses, here's a suggested breakdown: 50% for needs (N$1,225), 30% for wants (N$735), and 20% for savings (N$490). Would you like me to help you set up a detailed budget?"
        }
        
        // Loan information
        if lowercaseInput.contains("loan") || lowercaseInput.contains("borrow") {
            return "I can help you with loan information! Buffr offers personal loans with competitive rates starting from 12% APR. You may qualify for up to N$50,000 based on your account history. Would you like to check your loan eligibility?"
        }
        
        // General financial advice
        if lowercaseInput.contains("advice") || lowercaseInput.contains("help") {
            return "I'm here to help with all your financial needs! I can assist with account management, transactions, tax calculations, savings planning, and loan applications. What specific area would you like help with?"
        }
        
        // Default response
        return "I understand you're asking about '\(input)'. I'm here to help with your financial needs including account management, transactions, tax calculations, savings, investments, and loans. Could you be more specific about what you'd like assistance with?"
    }
    
    // MARK: - Speech Recognition Setup
    private func setupSpeechRecognition() {
        speechRecognizer?.delegate = self
    }
    
    private func startRecording() {
        // Cancel any previous recognition task
        if let recognitionTask = recognitionTask {
            recognitionTask.cancel()
            self.recognitionTask = nil
        }
        
        // Create audio session
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            addSystemMessage("Audio session setup failed: \(error.localizedDescription)")
            return
        }
        
        // Create recognition request
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else {
            addSystemMessage("Unable to create recognition request")
            return
        }
        
        recognitionRequest.shouldReportPartialResults = true
        
        // Create recognition task
        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            DispatchQueue.main.async {
                if let result = result {
                    let spokenText = result.bestTranscription.formattedString
                    if result.isFinal {
                        self?.sendMessage(spokenText)
                        self?.stopVoiceInput()
                    }
                }
                
                if let error = error {
                    self?.addSystemMessage("Speech recognition error: \(error.localizedDescription)")
                    self?.stopVoiceInput()
                }
            }
        }
        
        // Configure audio engine
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            self.recognitionRequest?.append(buffer)
        }
        
        // Start audio engine
        audioEngine.prepare()
        do {
            try audioEngine.start()
            isListening = true
        } catch {
            addSystemMessage("Audio engine start failed: \(error.localizedDescription)")
        }
    }
}

// MARK: - SFSpeechRecognizerDelegate
extension AICompanionService: SFSpeechRecognizerDelegate {
    func speechRecognizer(_ speechRecognizer: SFSpeechRecognizer, availabilityDidChange available: Bool) {
        DispatchQueue.main.async {
            if !available {
                self.addSystemMessage("Speech recognition is not available")
            }
        }
    }
}
