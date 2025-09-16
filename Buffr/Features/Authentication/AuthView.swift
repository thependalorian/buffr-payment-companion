import SwiftUI

struct AuthView: View {
    @StateObject private var viewModel: AuthViewModel
    @State private var showingBiometricAlert = false
    
    init(viewModel: AuthViewModel) {
        self._viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.0, green: 0.7, blue: 0.85), // Buffr primary
                        Color(red: 0.0, green: 0.6, blue: 0.75)  // Buffr primary dark
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 32) {
                        // Logo and title - Updated to match wireframe
                        VStack(spacing: 16) {
                            Image("BuffrLogo")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 120, height: 120)
                                .foregroundColor(.white)
                            
                            Text("Buffr")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            Text("💳 Your Next Payment Companion")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.9))
                                .multilineTextAlignment(.center)
                            
                            Text("Making financial services accessible, affordable, and enjoyable")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.8))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                        }
                        .padding(.top, 40)
                        
                        // Authentication form
                        VStack(spacing: 24) {
                            // Mode selector
                            Picker("Mode", selection: $viewModel.currentMode) {
                                Text("Login").tag(AuthenticationMode.login)
                                Text("Register").tag(AuthenticationMode.register)
                            }
                            .pickerStyle(SegmentedPickerStyle())
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(8)
                            
                            // Form content
                            VStack(spacing: 20) {
                                switch viewModel.currentMode {
                                case .login:
                                    loginForm
                                case .register:
                                    registrationForm
                                case .forgotPassword:
                                    forgotPasswordForm
                                case .biometric:
                                    biometricForm
                                }
                            }
                            .padding(24)
                            .background(Color.white)
                            .cornerRadius(16)
                            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                        }
                        .padding(.horizontal, 24)
                        
                        Spacer(minLength: 40)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .alert("Biometric Authentication", isPresented: $showingBiometricAlert) {
            Button("Enable") {
                viewModel.authenticateWithBiometrics()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Would you like to enable biometric authentication for faster access?")
        }
    }
    
    // MARK: - Login Form
    private var loginForm: some View {
        VStack(spacing: 20) {
            // Email field
            VStack(alignment: .leading, spacing: 8) {
                Text("Email")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                TextField("Enter your email", text: $viewModel.email)
                    .textFieldStyle(BuffrTextFieldStyle())
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
            }
            
            // Password field
            VStack(alignment: .leading, spacing: 8) {
                Text("Password")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                SecureField("Enter your password", text: $viewModel.password)
                    .textFieldStyle(BuffrTextFieldStyle())
            }
            
            // Forgot password
            HStack {
                Spacer()
                Button("Forgot Password?") {
                    viewModel.switchMode(to: .forgotPassword)
                }
                .font(.subheadline)
                .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
            }
            
            // Error message
            if !viewModel.errorMessage.isEmpty {
                Text(viewModel.errorMessage)
                    .font(.caption)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            }
            
            // Login button
            Button(action: viewModel.login) {
                HStack {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Text("Login")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color(red: 0.0, green: 0.7, blue: 0.85))
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(viewModel.isLoading)
            
            // Biometric authentication
            if viewModel.isBiometricEnabled {
                Button(action: viewModel.authenticateWithBiometrics) {
                    HStack {
                        Image(systemName: "faceid")
                            .font(.title2)
                        Text("Use Face ID")
                            .fontWeight(.medium)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.gray.opacity(0.1))
                    .foregroundColor(.primary)
                    .cornerRadius(12)
                }
                .disabled(viewModel.isLoading)
            }
        }
    }
    
    // MARK: - Registration Form
    private var registrationForm: some View {
        VStack(spacing: 20) {
            // First name field
            VStack(alignment: .leading, spacing: 8) {
                Text("First Name")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                TextField("Enter your first name", text: $viewModel.firstName)
                    .textFieldStyle(BuffrTextFieldStyle())
                    .autocapitalization(.words)
            }
            
            // Last name field
            VStack(alignment: .leading, spacing: 8) {
                Text("Last Name")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                TextField("Enter your last name", text: $viewModel.lastName)
                    .textFieldStyle(BuffrTextFieldStyle())
                    .autocapitalization(.words)
            }
            
            // Email field
            VStack(alignment: .leading, spacing: 8) {
                Text("Email")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                TextField("Enter your email", text: $viewModel.email)
                    .textFieldStyle(BuffrTextFieldStyle())
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
            }
            
            // Phone number field
            VStack(alignment: .leading, spacing: 8) {
                Text("Phone Number")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                TextField("Enter your phone number", text: $viewModel.phoneNumber)
                    .textFieldStyle(BuffrTextFieldStyle())
                    .keyboardType(.phonePad)
            }
            
            // Password field
            VStack(alignment: .leading, spacing: 8) {
                Text("Password")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                SecureField("Enter your password", text: $viewModel.password)
                    .textFieldStyle(BuffrTextFieldStyle())
            }
            
            // Confirm password field
            VStack(alignment: .leading, spacing: 8) {
                Text("Confirm Password")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                SecureField("Confirm your password", text: $viewModel.confirmPassword)
                    .textFieldStyle(BuffrTextFieldStyle())
            }
            
            // Error message
            if !viewModel.errorMessage.isEmpty {
                Text(viewModel.errorMessage)
                    .font(.caption)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            }
            
            // Register button
            Button(action: viewModel.register) {
                HStack {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Text("Create Account")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color(red: 0.0, green: 0.7, blue: 0.85))
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(viewModel.isLoading)
        }
    }
    
    // MARK: - Forgot Password Form
    private var forgotPasswordForm: some View {
        VStack(spacing: 20) {
            Text("Reset Password")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text("Enter your email address and we'll send you instructions to reset your password.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            // Email field
            VStack(alignment: .leading, spacing: 8) {
                Text("Email")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                TextField("Enter your email", text: $viewModel.email)
                    .textFieldStyle(BuffrTextFieldStyle())
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
            }
            
            // Error message
            if !viewModel.errorMessage.isEmpty {
                Text(viewModel.errorMessage)
                    .font(.caption)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            }
            
            // Send reset button
            Button(action: viewModel.forgotPassword) {
                HStack {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Text("Send Reset Instructions")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color(red: 0.0, green: 0.7, blue: 0.85))
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(viewModel.isLoading)
            
            // Back to login
            Button("Back to Login") {
                viewModel.switchMode(to: .login)
            }
            .font(.subheadline)
            .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
        }
    }
    
    // MARK: - Biometric Form
    private var biometricForm: some View {
        VStack(spacing: 20) {
            Image(systemName: "faceid")
                .font(.system(size: 60))
                .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
            
            Text("Biometric Authentication")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text("Use your biometric authentication to securely access your account.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button(action: viewModel.authenticateWithBiometrics) {
                HStack {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "faceid")
                        Text("Authenticate")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color(red: 0.0, green: 0.7, blue: 0.85))
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(viewModel.isLoading)
            
            Button("Use Password Instead") {
                viewModel.switchMode(to: .login)
            }
            .font(.subheadline)
            .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
        }
    }
}

// MARK: - Custom Text Field Style
struct BuffrTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(16)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
    }
}

// MARK: - Preview
struct AuthView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        let keychainService = KeychainService()
        let tokenManager = TokenManager(
            keychainService: keychainService,
            networkService: NetworkService(),
            apiClient: APIClient(networkService: NetworkService())
        )
        let biometricService = BiometricService(keychainService: keychainService)
        let fineractService = FineractService(
            apiClient: FineractAPIClient(apiClient: APIClient(networkService: NetworkService())),
            context: context
        )
        
        let viewModel = AuthViewModel(
            tokenManager: tokenManager,
            biometricService: biometricService,
            fineractService: fineractService,
            keychainService: keychainService,
            context: context
        )
        
        AuthView(viewModel: viewModel)
    }
}
