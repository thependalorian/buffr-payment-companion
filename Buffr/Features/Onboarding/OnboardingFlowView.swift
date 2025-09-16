//
//  OnboardingFlowView.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Complete onboarding flow with name, phone, OTP, profile photo, and welcome screen
//

import SwiftUI
import PhotosUI

struct OnboardingFlowView: View {
    @StateObject private var onboardingService = OnboardingService.shared
    @State private var currentStep = 0
    @State private var showingImagePicker = false
    @State private var showingCamera = false
    @State private var selectedImage: UIImage?
    @State private var isCompleted = false
    
    // Form data
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var phoneNumber = ""
    @State private var otpCode = ""
    @State private var profileImage: UIImage?
    
    // UI state
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var showingError = false
    @State private var otpTimer = 60
    @State private var canResendOTP = false
    
    private let totalSteps = 5
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.0, green: 0.71, blue: 0.85), // #00B4D8
                    Color(red: 0.0, green: 0.47, blue: 0.71)  // #0077B6
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Progress indicator
                progressIndicator
                
                // Content
                TabView(selection: $currentStep) {
                    // Step 1: Name Input
                    nameInputView
                        .tag(0)
                    
                    // Step 2: Phone Number
                    phoneNumberView
                        .tag(1)
                    
                    // Step 3: OTP Verification
                    otpVerificationView
                        .tag(2)
                    
                    // Step 4: Profile Photo
                    profilePhotoView
                        .tag(3)
                    
                    // Step 5: Welcome Screen
                    welcomeScreenView
                        .tag(4)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentStep)
            }
        }
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker(selectedImage: $selectedImage, sourceType: .photoLibrary)
        }
        .sheet(isPresented: $showingCamera) {
            ImagePicker(selectedImage: $selectedImage, sourceType: .camera)
        }
        .alert("Error", isPresented: $showingError) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
        .onChange(of: selectedImage) { image in
            if let image = image {
                profileImage = image
                // Auto-advance to next step after image selection
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    withAnimation {
                        currentStep = 4
                    }
                }
            }
        }
        .onAppear {
            startOTPTimer()
        }
    }
    
    // MARK: - Progress Indicator
    
    private var progressIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalSteps, id: \.self) { step in
                Circle()
                    .fill(step <= currentStep ? Color.white : Color.white.opacity(0.3))
                    .frame(width: 8, height: 8)
                    .animation(.easeInOut, value: currentStep)
            }
        }
        .padding(.top, 20)
        .padding(.bottom, 30)
    }
    
    // MARK: - Step 1: Name Input
    
    private var nameInputView: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Header
            VStack(spacing: 16) {
                Text("Welcome to Buffr")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("Let's get you started with your financial journey")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
            }
            
            // Form
            VStack(spacing: 20) {
                // First Name
                VStack(alignment: .leading, spacing: 8) {
                    Text("First Name")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    
                    TextField("Enter your first name", text: $firstName)
                        .textFieldStyle(OnboardingTextFieldStyle())
                        .autocapitalization(.words)
                        .disableAutocorrection(true)
                }
                
                // Last Name
                VStack(alignment: .leading, spacing: 8) {
                    Text("Last Name")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    
                    TextField("Enter your last name", text: $lastName)
                        .textFieldStyle(OnboardingTextFieldStyle())
                        .autocapitalization(.words)
                        .disableAutocorrection(true)
                }
            }
            
            Spacer()
            
            // Continue Button
            Button(action: {
                if !firstName.isEmpty && !lastName.isEmpty {
                    withAnimation {
                        currentStep = 1
                    }
                }
            }) {
                Text("Continue")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(red: 0.0, green: 0.71, blue: 0.85))
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            }
            .disabled(firstName.isEmpty || lastName.isEmpty)
            .padding(.horizontal, 32)
            .padding(.bottom, 50)
        }
    }
    
    // MARK: - Step 2: Phone Number
    
    private var phoneNumberView: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Header
            VStack(spacing: 16) {
                Text("Phone Number")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("We'll send you a verification code to confirm your number")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
            }
            
            // Form
            VStack(spacing: 20) {
                // Phone Number
                VStack(alignment: .leading, spacing: 8) {
                    Text("Phone Number")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    
                    HStack {
                        Text("+264")
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.7))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(8)
                        
                        TextField("Enter your phone number", text: $phoneNumber)
                            .textFieldStyle(OnboardingTextFieldStyle())
                            .keyboardType(.phonePad)
                    }
                }
            }
            
            Spacer()
            
            // Send OTP Button
            Button(action: sendOTP) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: Color(red: 0.0, green: 0.71, blue: 0.85)))
                            .scaleEffect(0.8)
                    } else {
                        Text("Send Verification Code")
                            .font(.system(size: 16, weight: .semibold))
                    }
                }
                .foregroundColor(Color(red: 0.0, green: 0.71, blue: 0.85))
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            }
            .disabled(phoneNumber.isEmpty || isLoading)
            .padding(.horizontal, 32)
            .padding(.bottom, 50)
        }
    }
    
    // MARK: - Step 3: OTP Verification
    
    private var otpVerificationView: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Header
            VStack(spacing: 16) {
                Text("Verification Code")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("Enter the 6-digit code sent to +264\(phoneNumber)")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
            }
            
            // OTP Input
            VStack(spacing: 20) {
                OTPInputView(otpCode: $otpCode)
                
                // Resend OTP
                HStack {
                    if canResendOTP {
                        Button("Resend Code") {
                            sendOTP()
                        }
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                    } else {
                        Text("Resend code in \(otpTimer)s")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
            }
            
            Spacer()
            
            // Verify Button
            Button(action: verifyOTP) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: Color(red: 0.0, green: 0.71, blue: 0.85)))
                            .scaleEffect(0.8)
                    } else {
                        Text("Verify Code")
                            .font(.system(size: 16, weight: .semibold))
                    }
                }
                .foregroundColor(Color(red: 0.0, green: 0.71, blue: 0.85))
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            }
            .disabled(otpCode.count != 6 || isLoading)
            .padding(.horizontal, 32)
            .padding(.bottom, 50)
        }
    }
    
    // MARK: - Step 4: Profile Photo
    
    private var profilePhotoView: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Header
            VStack(spacing: 16) {
                Text("Profile Photo")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("Add a photo to personalize your Buffr experience")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
            }
            
            // Photo Selection
            VStack(spacing: 30) {
                // Profile Image Preview
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 150, height: 150)
                    
                    if let profileImage = profileImage {
                        Image(uiImage: profileImage)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 150, height: 150)
                            .clipShape(Circle())
                    } else {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                
                // Photo Options
                HStack(spacing: 20) {
                    Button(action: { showingCamera = true }) {
                        VStack(spacing: 8) {
                            Image(systemName: "camera.fill")
                                .font(.title2)
                            Text("Camera")
                                .font(.caption)
                        }
                        .foregroundColor(.white)
                        .frame(width: 80, height: 80)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(12)
                    }
                    
                    Button(action: { showingImagePicker = true }) {
                        VStack(spacing: 8) {
                            Image(systemName: "photo.fill")
                                .font(.title2)
                            Text("Gallery")
                                .font(.caption)
                        }
                        .foregroundColor(.white)
                        .frame(width: 80, height: 80)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(12)
                    }
                }
            }
            
            Spacer()
            
            // Skip Button
            Button(action: {
                withAnimation {
                    currentStep = 4
                }
            }) {
                Text("Skip for now")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding(.bottom, 50)
        }
    }
    
    // MARK: - Step 5: Welcome Screen
    
    private var welcomeScreenView: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Header
            VStack(spacing: 16) {
                Text("Congratulations!")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("You've successfully created your profile & unlocked your virtual buffr account.")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }
            
            // Buffr Card
            VStack(spacing: 20) {
                // Card
                BuffrCardView(
                    cardNumber: "4756 .... .... 9018",
                    cardholderName: "\(firstName) \(lastName)",
                    profileImage: profileImage
                )
                
                // Profile Info
                HStack(spacing: 16) {
                    // Profile Image
                    if let profileImage = profileImage {
                        Image(uiImage: profileImage)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 60, height: 60)
                            .clipShape(Circle())
                    } else {
                        Circle()
                            .fill(Color.white.opacity(0.3))
                            .frame(width: 60, height: 60)
                            .overlay(
                                Image(systemName: "person.fill")
                                    .font(.title2)
                                    .foregroundColor(.white)
                            )
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(firstName) \(lastName)")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Text("\(firstName.lowercased()).\(lastName.lowercased())@bfr")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
            }
            
            Spacer()
            
            // Finish Button
            Button(action: completeOnboarding) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Text("Finish")
                            .font(.system(size: 16, weight: .semibold))
                    }
                }
                .foregroundColor(Color(red: 0.0, green: 0.71, blue: 0.85))
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            }
            .disabled(isLoading)
            .padding(.horizontal, 32)
            .padding(.bottom, 50)
        }
    }
    
    // MARK: - Actions
    
    private func sendOTP() {
        isLoading = true
        errorMessage = ""
        
        Task {
            do {
                try await onboardingService.sendOTP(phoneNumber: "+264\(phoneNumber)")
                await MainActor.run {
                    isLoading = false
                    withAnimation {
                        currentStep = 2
                    }
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    errorMessage = error.localizedDescription
                    showingError = true
                }
            }
        }
    }
    
    private func verifyOTP() {
        isLoading = true
        errorMessage = ""
        
        Task {
            do {
                try await onboardingService.verifyOTP(phoneNumber: "+264\(phoneNumber)", otp: otpCode)
                await MainActor.run {
                    isLoading = false
                    withAnimation {
                        currentStep = 3
                    }
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    errorMessage = error.localizedDescription
                    showingError = true
                }
            }
        }
    }
    
    private func completeOnboarding() {
        isLoading = true
        
        Task {
            do {
                try await onboardingService.completeOnboarding(
                    firstName: firstName,
                    lastName: lastName,
                    phoneNumber: "+264\(phoneNumber)",
                    profileImage: profileImage
                )
                await MainActor.run {
                    isLoading = false
                    isCompleted = true
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    errorMessage = error.localizedDescription
                    showingError = true
                }
            }
        }
    }
    
    private func startOTPTimer() {
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if otpTimer > 0 {
                otpTimer -= 1
            } else {
                canResendOTP = true
                timer.invalidate()
            }
        }
    }
}

// MARK: - Supporting Views

struct OnboardingTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.9))
            .cornerRadius(8)
            .font(.system(size: 16))
    }
}

struct OTPInputView: View {
    @Binding var otpCode: String
    @FocusState private var isFocused: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            ForEach(0..<6, id: \.self) { index in
                OTPDigitView(
                    digit: digitAt(index: index),
                    isActive: index == otpCode.count
                )
            }
        }
        .onTapGesture {
            isFocused = true
        }
        .background(
            TextField("", text: $otpCode)
                .keyboardType(.numberPad)
                .focused($isFocused)
                .opacity(0)
                .onChange(of: otpCode) { newValue in
                    if newValue.count > 6 {
                        otpCode = String(newValue.prefix(6))
                    }
                }
        )
    }
    
    private func digitAt(index: Int) -> String {
        guard index < otpCode.count else { return "" }
        return String(otpCode[otpCode.index(otpCode.startIndex, offsetBy: index)])
    }
}

struct OTPDigitView: View {
    let digit: String
    let isActive: Bool
    
    var body: some View {
        Text(digit)
            .font(.system(size: 24, weight: .bold))
            .foregroundColor(.white)
            .frame(width: 50, height: 50)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isActive ? Color.white.opacity(0.3) : Color.white.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(isActive ? Color.white : Color.clear, lineWidth: 2)
                    )
            )
    }
}

struct BuffrCardView: View {
    let cardNumber: String
    let cardholderName: String
    let profileImage: UIImage?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Card Header
            HStack {
                Text("Buffr Card")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                // Buffr Logo
                Image(systemName: "creditcard.fill")
                    .font(.title2)
                    .foregroundColor(.white.opacity(0.8))
            }
            
            // Card Number
            Text(cardNumber)
                .font(.system(size: 18, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
            
            // Cardholder Name
            Text(cardholderName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.0, green: 0.71, blue: 0.85),
                    Color(red: 0.0, green: 0.47, blue: 0.71)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
        .padding(.horizontal, 20)
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    let sourceType: UIImagePickerController.SourceType
    @Environment(\.presentationMode) var presentationMode
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}

#Preview {
    OnboardingFlowView()
}
