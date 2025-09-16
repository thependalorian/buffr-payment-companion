#!/bin/bash

# 🚀 Buffr Payment Companion - App Store Build Script
# 2025 Edition - Xcode 16+ and iOS 18 SDK Required

set -e  # Exit on any error

echo "🚀 Building Buffr Payment Companion for App Store Submission"
echo "=============================================================="

# Configuration
PROJECT_NAME="Buffr"
SCHEME_NAME="Buffr"
BUNDLE_ID="com.buffr.paymentcompanion"
ARCHIVE_PATH="./build/Buffr.xcarchive"
EXPORT_PATH="./build/AppStore"
EXPORT_OPTIONS_PLIST="./scripts/ExportOptions.plist"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Xcode 16+ is installed
check_xcode_version() {
    print_status "Checking Xcode version..."
    
    XCODE_VERSION=$(xcodebuild -version | head -n 1 | cut -d ' ' -f 2)
    XCODE_MAJOR=$(echo $XCODE_VERSION | cut -d '.' -f 1)
    
    if [ "$XCODE_MAJOR" -lt 16 ]; then
        print_error "Xcode 16+ is required for App Store submissions starting April 24, 2025"
        print_error "Current version: $XCODE_VERSION"
        print_error "Please update to Xcode 16+ and iOS 18 SDK"
        exit 1
    fi
    
    print_success "Xcode version: $XCODE_VERSION ✅"
}

# Check if iOS 18 SDK is available
check_ios_sdk() {
    print_status "Checking iOS SDK version..."
    
    SDK_VERSION=$(xcodebuild -showsdks | grep iphoneos | tail -1 | cut -d ' ' -f 4)
    SDK_MAJOR=$(echo $SDK_VERSION | cut -d '.' -f 1)
    
    if [ "$SDK_MAJOR" -lt 18 ]; then
        print_error "iOS 18 SDK is required for App Store submissions starting April 24, 2025"
        print_error "Current SDK: $SDK_VERSION"
        print_error "Please update to iOS 18 SDK"
        exit 1
    fi
    
    print_success "iOS SDK version: $SDK_VERSION ✅"
}

# Clean previous builds
clean_build() {
    print_status "Cleaning previous builds..."
    
    if [ -d "./build" ]; then
        rm -rf ./build
        print_success "Previous builds cleaned"
    fi
    
    mkdir -p ./build
    print_success "Build directory created"
}

# Create archive
create_archive() {
    print_status "Creating archive for App Store distribution..."
    
    xcodebuild archive \
        -project Buffr.xcodeproj \
        -scheme $SCHEME_NAME \
        -configuration Release \
        -archivePath $ARCHIVE_PATH \
        -sdk iphoneos \
        -destination "generic/platform=iOS" \
        CODE_SIGN_STYLE=Automatic \
        DEVELOPMENT_TEAM="" \
        PROVISIONING_PROFILE_SPECIFIER="" \
        CODE_SIGN_IDENTITY="iPhone Distribution" \
        | xcpretty
    
    if [ $? -eq 0 ]; then
        print_success "Archive created successfully: $ARCHIVE_PATH"
    else
        print_error "Archive creation failed"
        exit 1
    fi
}

# Export for App Store
export_for_app_store() {
    print_status "Exporting for App Store distribution..."
    
    # Create ExportOptions.plist if it doesn't exist
    if [ ! -f "$EXPORT_OPTIONS_PLIST" ]; then
        create_export_options_plist
    fi
    
    xcodebuild -exportArchive \
        -archivePath $ARCHIVE_PATH \
        -exportPath $EXPORT_PATH \
        -exportOptionsPlist $EXPORT_OPTIONS_PLIST \
        | xcpretty
    
    if [ $? -eq 0 ]; then
        print_success "Export completed successfully: $EXPORT_PATH"
    else
        print_error "Export failed"
        exit 1
    fi
}

# Create ExportOptions.plist
create_export_options_plist() {
    print_status "Creating ExportOptions.plist..."
    
    cat > $EXPORT_OPTIONS_PLIST << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key>
    <string>app-store</string>
    <key>teamID</key>
    <string>YOUR_TEAM_ID</string>
    <key>uploadBitcode</key>
    <false/>
    <key>uploadSymbols</key>
    <true/>
    <key>compileBitcode</key>
    <false/>
    <key>destination</key>
    <string>export</string>
    <key>signingStyle</key>
    <string>automatic</string>
    <key>stripSwiftSymbols</key>
    <true/>
    <key>thinning</key>
    <string>&lt;none&gt;</string>
</dict>
</plist>
EOF
    
    print_warning "Please update ExportOptions.plist with your Team ID"
    print_warning "Replace 'YOUR_TEAM_ID' with your actual Apple Developer Team ID"
}

# Validate archive
validate_archive() {
    print_status "Validating archive..."
    
    xcrun altool --validate-app \
        -f "$EXPORT_PATH/$PROJECT_NAME.ipa" \
        -t ios \
        --apiKey "YOUR_API_KEY" \
        --apiIssuer "YOUR_ISSUER_ID" \
        | xcpretty
    
    if [ $? -eq 0 ]; then
        print_success "Archive validation successful"
    else
        print_warning "Archive validation failed - this is normal if API keys are not configured"
        print_warning "You can validate manually in Xcode Organizer"
    fi
}

# Upload to App Store Connect
upload_to_app_store() {
    print_status "Uploading to App Store Connect..."
    
    xcrun altool --upload-app \
        -f "$EXPORT_PATH/$PROJECT_NAME.ipa" \
        -t ios \
        --apiKey "YOUR_API_KEY" \
        --apiIssuer "YOUR_ISSUER_ID" \
        | xcpretty
    
    if [ $? -eq 0 ]; then
        print_success "Upload to App Store Connect successful"
    else
        print_warning "Upload failed - this is normal if API keys are not configured"
        print_warning "You can upload manually via Xcode Organizer"
    fi
}

# Main build process
main() {
    echo "Starting App Store build process..."
    echo "Project: $PROJECT_NAME"
    echo "Bundle ID: $BUNDLE_ID"
    echo "Archive Path: $ARCHIVE_PATH"
    echo ""
    
    # Pre-flight checks
    check_xcode_version
    check_ios_sdk
    
    # Build process
    clean_build
    create_archive
    export_for_app_store
    
    # Optional validation and upload
    if [ "$1" = "--validate" ]; then
        validate_archive
    fi
    
    if [ "$1" = "--upload" ]; then
        validate_archive
        upload_to_app_store
    fi
    
    print_success "Build process completed successfully! 🎉"
    echo ""
    echo "Next steps:"
    echo "1. Open Xcode Organizer"
    echo "2. Select your archive: $ARCHIVE_PATH"
    echo "3. Click 'Distribute App'"
    echo "4. Choose 'App Store Connect'"
    echo "5. Follow the distribution wizard"
    echo ""
    echo "Or use the exported IPA: $EXPORT_PATH/$PROJECT_NAME.ipa"
}

# Help function
show_help() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  --validate    Validate the archive after building"
    echo "  --upload      Upload to App Store Connect after building"
    echo "  --help        Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                    # Build only"
    echo "  $0 --validate         # Build and validate"
    echo "  $0 --upload           # Build, validate, and upload"
}

# Parse command line arguments
case "$1" in
    --help)
        show_help
        exit 0
        ;;
    --validate|--upload)
        main "$1"
        ;;
    "")
        main
        ;;
    *)
        print_error "Unknown option: $1"
        show_help
        exit 1
        ;;
esac
