import SwiftUI

// MARK: - Profile Settings View
struct ProfileSettingsView: View {
    @StateObject private var profilePhotoService = ProfilePhotoService()
    @StateObject private var dataPrivacyService = DataPrivacyService()
    @State private var userProfile: UserProfile
    @State private var showingPhotoPicker = false
    @State private var showingEditForm = false
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showingSuccessAlert = false
    
    init(userProfile: UserProfile) {
        self._userProfile = State(initialValue: userProfile)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile Photo Section
                    profilePhotoSection
                    
                    // Personal Information Section
                    personalInfoSection
                    
                    // Account Information Section
                    accountInfoSection
                    
                    // Verification Status Section
                    verificationSection
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .navigationTitle("Profile Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Edit") {
                        showingEditForm = true
                    }
                    .foregroundColor(.buffrPrimary)
                }
            }
            .sheet(isPresented: $showingPhotoPicker) {
                PhotoPickerComponent(
                    onImageSelected: { imageData in
                        Task {
                            await uploadProfilePhoto(imageData)
                        }
                    },
                    onError: { error in
                        errorMessage = error.localizedDescription
                    }
                )
            }
            .sheet(isPresented: $showingEditForm) {
                ProfileEditView(
                    userProfile: userProfile,
                    onSave: { updatedProfile in
                        userProfile = updatedProfile
                        showingSuccessAlert = true
                    }
                )
            }
            .alert("Success", isPresented: $showingSuccessAlert) {
                Button("OK") { }
            } message: {
                Text("Profile updated successfully")
            }
            .alert("Error", isPresented: .constant(errorMessage != nil)) {
                Button("OK") {
                    errorMessage = nil
                }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }
    
    // MARK: - Profile Photo Section
    private var profilePhotoSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Profile Photo")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                Spacer()
            }
            
            HStack(spacing: 20) {
                // Current Photo
                profilePhotoService.getProfileImageView(for: userProfile, size: 80)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Update your profile photo")
                        .font(.buffrBody)
                        .foregroundColor(.buffrText)
                    
                    Text("A clear photo helps with verification and security")
                        .font(.buffrCaption)
                        .foregroundColor(.buffrTextSecondary)
                    
                    Button("Change Photo") {
                        showingPhotoPicker = true
                    }
                    .font(.buffrCaption)
                    .foregroundColor(.buffrPrimary)
                }
                
                Spacer()
            }
            .padding(16)
            .background(Color.buffrSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Personal Information Section
    private var personalInfoSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Personal Information")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                Spacer()
            }
            
            VStack(spacing: 12) {
                InfoRow(
                    title: "Full Name",
                    value: userProfile.fullName,
                    icon: "person.fill"
                )
                
                InfoRow(
                    title: "Email",
                    value: userProfile.email,
                    icon: "envelope.fill"
                )
                
                InfoRow(
                    title: "Phone Number",
                    value: userProfile.phoneNumber ?? "Not provided",
                    icon: "phone.fill"
                )
                
                InfoRow(
                    title: "Date of Birth",
                    value: userProfile.dateOfBirth?.formatted(date: .abbreviated, time: .omitted) ?? "Not provided",
                    icon: "calendar"
                )
                
                if let age = userProfile.age {
                    InfoRow(
                        title: "Age",
                        value: "\(age) years old",
                        icon: "clock"
                    )
                }
            }
            .padding(16)
            .background(Color.buffrSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Account Information Section
    private var accountInfoSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Account Information")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                Spacer()
            }
            
            VStack(spacing: 12) {
                InfoRow(
                    title: "Account ID",
                    value: userProfile.userId.uuidString,
                    icon: "number"
                )
                
                InfoRow(
                    title: "Member Since",
                    value: userProfile.createdAt.formatted(date: .abbreviated, time: .omitted),
                    icon: "person.badge.plus"
                )
                
                InfoRow(
                    title: "Last Updated",
                    value: userProfile.updatedAt.formatted(date: .abbreviated, time: .omitted),
                    icon: "clock.arrow.circlepath"
                )
            }
            .padding(16)
            .background(Color.buffrSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Verification Section
    private var verificationSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Verification Status")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                Spacer()
            }
            
            HStack(spacing: 16) {
                Image(systemName: userProfile.isVerified ? "checkmark.shield.fill" : "exclamationmark.shield")
                    .font(.system(size: 24))
                    .foregroundColor(userProfile.isVerified ? .buffrSuccess : .buffrWarning)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(userProfile.isVerified ? "Account Verified" : "Account Not Verified")
                        .font(.buffrBody)
                        .fontWeight(.semibold)
                        .foregroundColor(.buffrText)
                    
                    Text(userProfile.isVerified ? 
                         "Your account is fully verified and secure" : 
                         "Complete verification to access all features")
                        .font(.buffrCaption)
                        .foregroundColor(.buffrTextSecondary)
                }
                
                Spacer()
                
                if !userProfile.isVerified {
                    Button("Verify") {
                        // Navigate to verification flow
                    }
                    .font(.buffrCaption)
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.buffrPrimary)
                    .cornerRadius(6)
                }
            }
            .padding(16)
            .background(Color.buffrSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Helper Methods
    private func uploadProfilePhoto(_ imageData: Data) async {
        isLoading = true
        do {
            let photo = try await profilePhotoService.uploadPhoto(imageData, userId: userProfile.userId)
            userProfile.profilePhotoData = photo.imageData
            userProfile.updatedAt = Date()
        } catch {
            errorMessage = "Failed to upload photo: \(error.localizedDescription)"
        }
        isLoading = false
    }
}

// MARK: - Info Row Component
struct InfoRow: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(.buffrPrimary)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.buffrCaption)
                    .foregroundColor(.buffrTextSecondary)
                
                Text(value)
                    .font(.buffrBody)
                    .foregroundColor(.buffrText)
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Profile Edit View
struct ProfileEditView: View {
    @State private var editedProfile: UserProfile
    @Environment(\.dismiss) private var dismiss
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    let onSave: (UserProfile) -> Void
    
    init(userProfile: UserProfile, onSave: @escaping (UserProfile) -> Void) {
        self._editedProfile = State(initialValue: userProfile)
        self.onSave = onSave
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Personal Information") {
                    TextField("First Name", text: $editedProfile.firstName)
                    TextField("Last Name", text: $editedProfile.lastName)
                    TextField("Phone Number", text: Binding(
                        get: { editedProfile.phoneNumber ?? "" },
                        set: { editedProfile.phoneNumber = $0.isEmpty ? nil : $0 }
                    ))
                    
                    DatePicker(
                        "Date of Birth",
                        selection: Binding(
                            get: { editedProfile.dateOfBirth ?? Date() },
                            set: { editedProfile.dateOfBirth = $0 }
                        ),
                        displayedComponents: .date
                    )
                }
                
                Section("Account Information") {
                    TextField("Email", text: $editedProfile.email)
                        .disabled(true) // Email usually can't be changed
                        .foregroundColor(.buffrTextSecondary)
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveProfile()
                    }
                    .disabled(isLoading)
                }
            }
            .alert("Error", isPresented: .constant(errorMessage != nil)) {
                Button("OK") {
                    errorMessage = nil
                }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }
    
    private func saveProfile() {
        isLoading = true
        
        // Validate input
        guard !editedProfile.firstName.isEmpty,
              !editedProfile.lastName.isEmpty,
              !editedProfile.email.isEmpty else {
            errorMessage = "Please fill in all required fields"
            isLoading = false
            return
        }
        
        // Update timestamp
        editedProfile.updatedAt = Date()
        
        // Save profile
        onSave(editedProfile)
        dismiss()
    }
}

#Preview {
    ProfileSettingsView(
        userProfile: UserProfile(
            userId: UUID(),
            firstName: "John",
            lastName: "Doe",
            email: "john.doe@example.com",
            phoneNumber: "+264 81 123 4567",
            dateOfBirth: Calendar.current.date(byAdding: .year, value: -25, to: Date()),
            isVerified: true
        )
    )
}
