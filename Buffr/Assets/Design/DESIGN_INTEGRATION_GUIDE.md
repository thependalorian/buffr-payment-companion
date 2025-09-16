# Buffr Design Integration Guide

This guide explains how to use the imported SVG design resources to implement the iOS UI components that match the Buffr design system.

## 🎨 Design Resources Overview

### Imported Assets
- **App Screens**: Home, Settings, QR Scan, Add Card, Receipt
- **Card Designs**: MasterCard, Visa
- **Design System**: Colors, typography, spacing, components

## 🛠️ How to Use the Design Resources

### 1. **Color Extraction from SVG Files**

Extract colors from the SVG files to create your SwiftUI color palette:

```swift
// Buffr Color Palette (extracted from SVG files)
extension Color {
    static let buffrPrimary = Color(red: 0.0, green: 0.16, blue: 0.84) // #0029D6
    static let buffrSecondary = Color(red: 0.15, green: 0.39, blue: 0.92) // #2563EB
    static let buffrAccent = Color(red: 0.0, green: 0.0, blue: 0.0) // #000000
    static let buffrBackground = Color(red: 0.97, green: 0.98, blue: 0.99) // #F8FAFC
    static let buffrSurface = Color(red: 1.0, green: 1.0, blue: 1.0) // #FFFFFF
    static let buffrText = Color(red: 0.06, green: 0.09, blue: 0.16) // #0F172A
    static let buffrTextSecondary = Color(red: 0.39, green: 0.45, blue: 0.55) // #64748B
    static let buffrBorder = Color(red: 0.89, green: 0.91, blue: 0.94) // #E2E8F0
    static let buffrSuccess = Color(red: 0.0, green: 0.69, blue: 0.31) // #00B050
    static let buffrWarning = Color(red: 1.0, green: 0.65, blue: 0.0) // #FFA500
    static let buffrError = Color(red: 0.84, green: 0.0, blue: 0.0) // #D70000
}
```

### 2. **Typography System**

Based on the SVG designs, implement the typography system:

```swift
// Buffr Typography
extension Font {
    static let buffrLargeTitle = Font.system(size: 34, weight: .bold, design: .default)
    static let buffrTitle1 = Font.system(size: 28, weight: .bold, design: .default)
    static let buffrTitle2 = Font.system(size: 22, weight: .semibold, design: .default)
    static let buffrTitle3 = Font.system(size: 20, weight: .semibold, design: .default)
    static let buffrHeadline = Font.system(size: 17, weight: .semibold, design: .default)
    static let buffrBody = Font.system(size: 17, weight: .regular, design: .default)
    static let buffrCallout = Font.system(size: 16, weight: .regular, design: .default)
    static let buffrSubheadline = Font.system(size: 15, weight: .regular, design: .default)
    static let buffrFootnote = Font.system(size: 13, weight: .regular, design: .default)
    static let buffrCaption1 = Font.system(size: 12, weight: .regular, design: .default)
    static let buffrCaption2 = Font.system(size: 11, weight: .regular, design: .default)
}
```

### 3. **Spacing System**

Extract spacing values from the SVG designs:

```swift
// Buffr Spacing System
extension CGFloat {
    static let buffrSpacingXS: CGFloat = 4
    static let buffrSpacingS: CGFloat = 8
    static let buffrSpacingM: CGFloat = 16
    static let buffrSpacingL: CGFloat = 24
    static let buffrSpacingXL: CGFloat = 32
    static let buffrSpacingXXL: CGFloat = 48
}
```

### 4. **Component Implementation Examples**

#### Home Screen Implementation
Based on `Home screen.svg`:

```swift
struct HomeDashboardView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: .buffrSpacingL) {
                // Header Section (from SVG)
                headerSection
                
                // Balance Card (from SVG)
                balanceCard
                
                // Quick Actions (from SVG)
                quickActionsSection
                
                // Recent Transactions (from SVG)
                recentTransactionsSection
            }
            .padding(.horizontal, .buffrSpacingM)
        }
        .background(Color.buffrBackground)
    }
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("Good morning, John")
                    .font(.buffrTitle2)
                    .foregroundColor(.buffrText)
                
                Text("Welcome back to Buffr")
                    .font(.buffrBody)
                    .foregroundColor(.buffrTextSecondary)
            }
            
            Spacer()
            
            // Profile image placeholder
            Circle()
                .fill(Color.buffrPrimary)
                .frame(width: 40, height: 40)
        }
    }
    
    private var balanceCard: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            Text("Total Balance")
                .font(.buffrSubheadline)
                .foregroundColor(.buffrTextSecondary)
            
            Text("N$ 12,450.00")
                .font(.buffrLargeTitle)
                .foregroundColor(.buffrText)
            
            HStack {
                Image(systemName: "arrow.up.right")
                    .foregroundColor(.buffrSuccess)
                Text("+2.5% this month")
                    .font(.buffrCaption1)
                    .foregroundColor(.buffrSuccess)
            }
        }
        .padding(.buffrSpacingL)
        .background(Color.buffrSurface)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
    }
    
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            Text("Quick Actions")
                .font(.buffrHeadline)
                .foregroundColor(.buffrText)
            
            HStack(spacing: .buffrSpacingM) {
                QuickActionButton(
                    icon: "arrow.up.right",
                    title: "Send\nMoney",
                    color: .buffrPrimary
                )
                
                QuickActionButton(
                    icon: "qrcode.viewfinder",
                    title: "Scan\nQR",
                    color: .buffrSecondary
                )
                
                QuickActionButton(
                    icon: "creditcard",
                    title: "Add\nCard",
                    color: .buffrAccent
                )
                
                QuickActionButton(
                    icon: "ellipsis",
                    title: "More",
                    color: .buffrTextSecondary
                )
            }
        }
    }
}

struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        VStack(spacing: .buffrSpacingS) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(title)
                .font(.buffrCaption1)
                .foregroundColor(.buffrText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.buffrSpacingM)
        .background(Color.buffrSurface)
        .cornerRadius(12)
    }
}
```

#### Settings Screen Implementation
Based on `Settings.svg`:

```swift
struct SettingsView: View {
    var body: some View {
        NavigationView {
            List {
                // Profile Section
                profileSection
                
                // Account Settings
                accountSettingsSection
                
                // Security Settings
                securitySettingsSection
                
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
            HStack(spacing: .buffrSpacingM) {
                Circle()
                    .fill(Color.buffrPrimary)
                    .frame(width: 60, height: 60)
                
                VStack(alignment: .leading) {
                    Text("John Doe")
                        .font(.buffrHeadline)
                        .foregroundColor(.buffrText)
                    
                    Text("john.doe@example.com")
                        .font(.buffrSubheadline)
                        .foregroundColor(.buffrTextSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.buffrTextSecondary)
            }
            .padding(.vertical, .buffrSpacingS)
        }
    }
    
    private var accountSettingsSection: some View {
        Section("Account") {
            SettingsRow(
                icon: "person.circle",
                title: "Personal Information",
                color: .buffrPrimary
            )
            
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
        }
    }
    
    private var securitySettingsSection: some View {
        Section("Security") {
            SettingsRow(
                icon: "lock.shield",
                title: "Change Password",
                color: .buffrSuccess
            )
            
            SettingsRow(
                icon: "touchid",
                title: "Biometric Authentication",
                color: .buffrWarning
            )
            
            SettingsRow(
                icon: "eye.slash",
                title: "Privacy Settings",
                color: .buffrError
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
```

### 5. **Card Design Implementation**
Based on `Master Card.svg` and `Visa.svg`:

```swift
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
```

### 6. **QR Code Scanner Implementation**
Based on `QR Scan.svg`:

```swift
struct QRCodeScannerView: View {
    @StateObject private var cameraService = CameraService.shared
    @State private var showingPaymentDetails = false
    
    var body: some View {
        ZStack {
            // Camera Preview
            if cameraService.isAuthorized {
                CameraPreviewView()
                    .ignoresSafeArea()
            } else {
                CameraPermissionView()
            }
            
            // Overlay UI
            VStack {
                // Top Bar
                topBar
                
                Spacer()
                
                // Scanning Frame
                scanningFrame
                
                Spacer()
                
                // Bottom Actions
                bottomActions
            }
        }
        .onAppear {
            cameraService.startQRCodeScanning()
        }
        .onDisappear {
            cameraService.stopQRCodeScanning()
        }
    }
    
    private var topBar: some View {
        HStack {
            Button("Cancel") {
                // Dismiss scanner
            }
            .foregroundColor(.white)
            
            Spacer()
            
            Text("Scan QR Code")
                .font(.buffrHeadline)
                .foregroundColor(.white)
            
            Spacer()
            
            Button("Flash") {
                cameraService.toggleFlash()
            }
            .foregroundColor(.white)
        }
        .padding(.buffrSpacingM)
        .background(Color.black.opacity(0.5))
    }
    
    private var scanningFrame: some View {
        ZStack {
            // Scanning frame overlay
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.buffrPrimary, lineWidth: 2)
                .frame(width: 250, height: 250)
            
            // Corner indicators
            ForEach(0..<4) { index in
                cornerIndicator(at: index)
            }
        }
    }
    
    private func cornerIndicator(at index: Int) -> some View {
        let positions: [Alignment] = [.topLeading, .topTrailing, .bottomLeading, .bottomTrailing]
        let rotations: [Double] = [0, 90, 270, 180]
        
        return Rectangle()
            .fill(Color.buffrPrimary)
            .frame(width: 20, height: 3)
            .rotationEffect(.degrees(rotations[index]))
            .frame(width: 250, height: 250, alignment: positions[index])
    }
    
    private var bottomActions: some View {
        VStack(spacing: .buffrSpacingM) {
            Button("Enter Code Manually") {
                // Show manual entry
            }
            .foregroundColor(.white)
            .padding(.buffrSpacingM)
            .background(Color.buffrPrimary)
            .cornerRadius(12)
            
            Text("Position QR code within the frame")
                .font(.buffrCaption1)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
        }
        .padding(.buffrSpacingL)
        .background(Color.black.opacity(0.5))
    }
}
```

## 🎯 Implementation Strategy

### Phase 1: Core Components
1. Extract colors and create color palette
2. Implement typography system
3. Create spacing constants
4. Build basic UI components

### Phase 2: Screen Implementation
1. Implement Home Dashboard
2. Create Settings Screen
3. Build QR Scanner
4. Add Card Management

### Phase 3: Advanced Features
1. Implement animations
2. Add haptic feedback
3. Create custom transitions
4. Optimize for different screen sizes

## 📱 Design System Benefits

- **Consistency**: Unified design language across all screens
- **Scalability**: Easy to maintain and update
- **Accessibility**: High contrast and readable text
- **Performance**: Optimized for iOS rendering
- **Localization**: Support for multiple languages

## 🔧 Tools for SVG Analysis

- **Sketch/Figma**: For detailed design inspection
- **SVG Viewer**: For color and dimension extraction
- **Color Picker**: For accurate color values
- **Design Tokens**: For systematic implementation

This guide provides a comprehensive approach to implementing the Buffr design system using the imported SVG resources as reference materials.
