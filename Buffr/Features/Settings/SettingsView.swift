import SwiftUI

struct SettingsView: View {
    @State private var userProfile = UserProfile(
        userId: UUID(), // TODO: Get actual user ID
        firstName: "John",
        lastName: "Doe",
        email: "john.doe@example.com",
        phoneNumber: "+264 81 123 4567",
        dateOfBirth: Calendar.current.date(byAdding: .year, value: -25, to: Date()),
        isVerified: true
    )
    
    var body: some View {
        NavigationView {
            List {
                // Profile Section
                profileSection
                
                // Account Settings
                accountSettingsSection
                
                // Privacy & Security Settings
                privacySecuritySection
                
                // Data Management Section
                dataManagementSection
                
                // App Settings
                appSettingsSection
                
                // Support Section
                supportSection
            }
            .navigationTitle("Settings")
            .background(Color.buffrBackground)
        }
    }
    
    private var profileSection: some View {
        Section {
            NavigationLink(destination: ProfileSettingsView(userProfile: userProfile)) {
                HStack(spacing: .buffrSpacingM) {
                    // Profile Photo or Initials
                    if let photoData = userProfile.profilePhotoData,
                       let uiImage = UIImage(data: photoData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 60, height: 60)
                            .clipShape(Circle())
                    } else {
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.buffrPrimary, Color.buffrSecondary]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 60, height: 60)
                            .overlay(
                                Text(userProfile.initials)
                                    .font(.system(size: 24, weight: .semibold))
                                    .foregroundColor(.white)
                            )
                    }
                    
                    VStack(alignment: .leading) {
                        Text(userProfile.fullName)
                            .font(.buffrHeadline)
                            .foregroundColor(.buffrText)
                        
                        Text(userProfile.email)
                            .font(.buffrSubheadline)
                            .foregroundColor(.buffrTextSecondary)
                        
                        HStack(spacing: 4) {
                            Image(systemName: userProfile.isVerified ? "checkmark.shield.fill" : "exclamationmark.shield")
                                .font(.system(size: 12))
                                .foregroundColor(userProfile.isVerified ? .buffrSuccess : .buffrWarning)
                            
                            Text(userProfile.isVerified ? "Verified" : "Not Verified")
                                .font(.buffrCaption)
                                .foregroundColor(userProfile.isVerified ? .buffrSuccess : .buffrWarning)
                        }
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.buffrTextSecondary)
                }
                .padding(.vertical, .buffrSpacingS)
            }
        }
    }
    
    private var accountSettingsSection: some View {
        Section("Account") {
            NavigationLink(destination: ProfileSettingsView(userProfile: userProfile)) {
                SettingsRow(
                    icon: "person.circle",
                    title: "Personal Information",
                    color: .buffrPrimary
                )
            }
            
            SettingsRow(
                icon: "creditcard",
                title: "Payment Methods",
                color: .buffrSecondary
            )
            
            SettingsRow(
                icon: "building.columns",
                title: "Bank Accounts",
                color: .buffrAccent
            )
            
            SettingsRow(
                icon: "key",
                title: "Change Password",
                color: .buffrSuccess
            )
        }
    }
    
    private var privacySecuritySection: some View {
        Section("Privacy & Security") {
            NavigationLink(destination: PrivacySettingsView(privacySettings: userProfile.privacySettings)) {
                SettingsRow(
                    icon: "eye.slash",
                    title: "Privacy Settings",
                    color: .buffrError
                )
            }
            
            SettingsRow(
                icon: "touchid",
                title: "Biometric Authentication",
                color: .buffrWarning
            )
            
            SettingsRow(
                icon: "lock.shield",
                title: "Two-Factor Authentication",
                color: .buffrSuccess
            )
            
            SettingsRow(
                icon: "shield.checkered",
                title: "Security Alerts",
                color: .buffrAccent
            )
        }
    }
    
    private var dataManagementSection: some View {
        Section("Data Management") {
            NavigationLink(destination: DataExportView()) {
                SettingsRow(
                    icon: "square.and.arrow.up",
                    title: "Export My Data",
                    color: .buffrPrimary
                )
            }
            
            NavigationLink(destination: ComplianceDashboardView()) {
                SettingsRow(
                    icon: "shield.checkered",
                    title: "NAMFISA Compliance",
                    color: .buffrSuccess
                )
            }
            
            SettingsRow(
                icon: "trash",
                title: "Delete Account",
                color: .buffrError
            )
            
            SettingsRow(
                icon: "chart.bar",
                title: "Data Sharing Preferences",
                color: .buffrSecondary
            )
        }
    }

    private var appSettingsSection: some View {
        Section("App") {
            SettingsRow(
                icon: "bell",
                title: "Notifications",
                color: .buffrPrimary
            )
            
            SettingsRow(
                icon: "globe",
                title: "Language & Region",
                color: .buffrSecondary
            )
            
            SettingsRow(
                icon: "moon",
                title: "Appearance",
                color: .buffrAccent
            )
            
            SettingsRow(
                icon: "arrow.clockwise",
                title: "Sync Settings",
                color: .buffrSuccess
            )
        }
    }

    private var supportSection: some View {
        Section("Support") {
            SettingsRow(
                icon: "questionmark.circle",
                title: "Help Center",
                color: .buffrPrimary
            )
            
            SettingsRow(
                icon: "envelope",
                title: "Contact Support",
                color: .buffrSecondary
            )
            
            SettingsRow(
                icon: "star",
                title: "Rate Buffr",
                color: .buffrWarning
            )
            
            SettingsRow(
                icon: "info.circle",
                title: "About",
                color: .buffrAccent
            )
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        HStack(spacing: .buffrSpacingM) {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 24, height: 24)
            
            Text(title)
                .font(.buffrBody)
                .foregroundColor(.buffrText)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.buffrTextSecondary)
        }
        .padding(.vertical, .buffrSpacingXS)
    }
}

#Preview {
    SettingsView()
}