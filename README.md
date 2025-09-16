# Buffr Payment Companion iOS App

**Author:** George Nekwaya  
**Email:** george@buffr.ai  
**Version:** 1.1 (Updated: September 2025)
**Bundle ID:** com.buffr.paymentcompanion

## Overview

Buffr Payment Companion is the iOS client for the Buffr Lend financial services platform, an AI-powered financial inclusion platform designed for the Southern African market. The app provides digital wallet services, QR payments, AI financial assistance, and microfinance solutions, with a strong focus on NAMFISA compliance.

## Project Architecture

The Buffr Lend platform is composed of several key components:

-   **Frontend (iOS App)**: This repository, a native iOS application built with Swift and SwiftUI.
-   **Frontend (Web)**: Next.js 14 application with TypeScript and DaisyUI.
-   **Backend API**: FastAPI agent API with Pydantic AI framework.
-   **Database**: Supabase PostgreSQL with pgvector and Row Level Security (RLS) policies.
-   **RAG Pipeline**: Google Drive integration for KYC document processing.
-   **AI Agent**: Specialized in financial services, KYC verification, and NAMFISA compliance.
-   **Caching & Queuing**: Redis integration for caching, session management, and asynchronous task queuing.
-   **Infrastructure**: Deployed on Google Cloud Platform (GCP) using Cloud Run, Cloud Storage, Load Balancer, and SSL certificates.

## 🚨 Critical 2025 App Store Requirements

**MANDATORY:** Starting April 24, 2025, apps uploaded to App Store Connect must be built with Xcode 16 or later using an SDK for iOS 18, iPadOS 18, tvOS 18, visionOS 2, or watchOS 11.

- ✅ **Xcode 16 or later** (mandatory)
- ✅ **iOS 18 SDK or later** (mandatory for submission)
- ✅ iOS deployment target can still be lower (e.g., iOS 14.0+)

## Development Requirements

### 1. System Requirements (2025 Updated)
- **macOS:** 13.0 or later (macOS 14+ with Apple Silicon recommended)
- **Xcode:** 16.0 or later (MANDATORY for App Store submissions starting April 24, 2025)
- **iOS SDK:** 18.0 or later (MANDATORY for App Store submissions)
- **iOS Deployment Target:** 14.0+ (can be lower than SDK version)
- **Swift:** 5.9 or later (included with Xcode 16)
- **Swift:** 5.0+

### 2. Apple Developer Account Setup
1. **Enroll in Apple Developer Program** ($99/year)
   - Required for device testing and App Store distribution
   - Access to provisioning profiles and certificates
   - TestFlight beta testing capabilities

2. **Create App ID**
   - Bundle Identifier: `com.buffr.paymentcompanion`
   - Enable required capabilities (Push Notifications, In-App Purchase, etc.)

3. **Generate Certificates**
   - iOS Development Certificate
   - iOS Distribution Certificate
   - Apple Push Notification service (APNs) certificate

4. **Create Provisioning Profiles**
   - Development Profile (for testing)
   - Distribution Profile (for App Store)

### 3. Required Permissions & Privacy

The app requires the following permissions (already configured in Info.plist):

```xml
<key>NSFaceIDUsageDescription</key>
<string>Use Face ID to securely access your Buffr account</string>

<key>NSCameraUsageDescription</key>
<string>Camera access is needed to scan QR codes for payments</string>

<key>NSMicrophoneUsageDescription</key>
<string>Microphone access is needed for voice commands with the AI assistant</string>

<key>NSLocationWhenInUseUsageDescription</key>
<string>Location access helps provide location-based financial services</string>

<key>NSUserNotificationsUsageDescription</key>
<string>Notifications keep you updated about your transactions and account activity</string>
```

### 4. Privacy Policy Requirements

**MANDATORY:** Create a comprehensive privacy policy covering:
- Data collection practices
- How user data is used
- Data sharing policies
- User rights and controls
- Contact information for privacy concerns

**Sample Privacy Policy URL:** `https://buffr.ai/privacy-policy`

### 5. App Store Compliance Checklist

#### Technical Requirements
- [ ] App builds without errors in Xcode
- [ ] No crashes during normal usage
- [ ] All features are functional
- [ ] Proper error handling implemented
- [ ] App works on all supported device sizes
- [ ] Accessibility features implemented

#### Content Requirements
- [ ] App name and description are accurate
- [ ] Screenshots showcase actual app functionality
- [ ] App icon follows Apple's design guidelines
- [ ] No placeholder content in production build
- [ ] All text is properly localized

#### Legal Requirements
- [ ] Privacy policy is accessible and comprehensive
- [ ] Terms of service are provided
- [ ] Data collection is transparent
- [ ] User consent mechanisms are in place
- [ ] Compliance with local financial regulations, specifically NAMFISA.

#### Financial App Specific Requirements
- [ ] Secure data transmission (HTTPS)
- [ ] Proper authentication mechanisms
- [ ] Transaction logging and audit trails
- [ ] Fraud detection measures
- [ ] Compliance with financial regulations, specifically NAMFISA.
- [ ] PCI DSS compliance (if handling card data)

### 6. Testing Requirements

#### Device Testing
- [ ] iPhone (various sizes: SE, 12, 13, 14, 15)
- [ ] iPad (if supported)
- [ ] Different iOS versions (14.0+)
- [ ] Physical device testing (not just simulator)

#### Feature Testing
- [ ] Authentication flows
- [ ] Payment processing
- [ ] QR code scanning
- [ ] AI assistant functionality
- [ ] Offline capabilities
- [ ] Push notifications
- [ ] Biometric authentication

#### Beta Testing
- [ ] TestFlight beta distribution
- [ ] Internal testing with team
- [ ] External testing with users
- [ ] Performance testing under load

### 7. App Store Connect Setup

#### App Information
- **App Name:** Buffr Payment Companion
- **Subtitle:** AI-Powered Financial Assistant
- **Category:** Finance
- **Content Rating:** 4+ (suitable for all ages)
- **Keywords:** finance, payments, wallet, AI, banking, Namibia

#### Pricing & Availability
- **Price:** Free (with in-app purchases)
- **Availability:** All countries (or specific regions)
- **Release Date:** Immediate or scheduled

#### App Review Information
- **Demo Account:** Provide test credentials if required
- **Review Notes:** Explain any special features or requirements
- **Contact Information:** george@buffr.ai

### 8. Build & Archive Process

1. **Clean Build**
   ```bash
   xcodebuild clean -project Buffr.xcodeproj -scheme Buffr
   ```

2. **Build for Distribution**
   ```bash
   xcodebuild archive -project Buffr.xcodeproj -scheme Buffr -archivePath Buffr.xcarchive
   ```

3. **Export for App Store**
   - Use Xcode Organizer
   - Select "App Store Connect" distribution
   - Upload to App Store Connect

### 9. Common Rejection Reasons to Avoid

- **Crashes:** Ensure app doesn't crash on launch or during normal use
- **Broken Links:** All links must be functional
- **Incomplete Information:** Provide all required metadata
- **Privacy Policy:** Must be accessible and comprehensive
- **Misleading Content:** App must match description
- **Placeholder Content:** Remove all test/placeholder content
- **Performance Issues:** App must be responsive and fast

### 10. Post-Approval Maintenance

- **Monitor Reviews:** Respond to user feedback
- **Update Regularly:** Fix bugs and add features
- **Compliance Updates:** Stay current with regulations
- **Performance Monitoring:** Track app performance metrics

## Development Team

**Lead Developer:** George Nekwaya  
**Email:** george@buffr.ai  
**Company:** Buffr Inc.  
**Website:** https://buffr.ai

## Support

For technical support or questions about the app:
- **Email:** george@buffr.ai
- **Website:** https://buffr.ai
- **Documentation:** https://docs.buffr.ai

## License

© 2025 Buffr Inc. All rights reserved.

---

**Note:** This app is designed for the Southern African market and complies with local financial regulations, including NAMFISA. Ensure all legal requirements are met before distribution.
