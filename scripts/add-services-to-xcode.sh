#!/bin/bash

# Script to add missing service files to Xcode project
# This script adds all Core/Services/*.swift files to the Buffr target

PROJECT_FILE="Buffr.xcodeproj/project.pbxproj"
SERVICES_DIR="Buffr/Core/Services"

echo "Adding service files to Xcode project..."

# Get all service files
SERVICE_FILES=$(find "$SERVICES_DIR" -name "*.swift" | sort)

# Generate UUIDs for new file references
generate_uuid() {
    uuidgen | tr '[:upper:]' '[:lower:]' | tr -d '-'
}

# Add each service file to the project
for file in $SERVICE_FILES; do
    filename=$(basename "$file")
    echo "Adding $filename to project..."
    
    # Generate UUIDs for the file reference
    FILE_REF_UUID=$(generate_uuid)
    BUILD_FILE_UUID=$(generate_uuid)
    
    # Add file reference to PBXFileReference section
    sed -i '' "/\/\* End PBXFileReference section \*\//i\\
		$FILE_REF_UUID /* $filename */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = \"$filename\"; sourceTree = \"<group>\"; };\\
" "$PROJECT_FILE"
    
    # Add build file to PBXBuildFile section
    sed -i '' "/\/\* End PBXBuildFile section \*\//i\\
		$BUILD_FILE_UUID /* $filename in Sources */ = {isa = PBXBuildFile; fileRef = $FILE_REF_UUID /* $filename */; };\\
" "$PROJECT_FILE"
    
    # Add to Sources build phase
    sed -i '' "/\/\* Sources \*\//,/\/\* End Sources \*\// {
        /\/\* End Sources \*\//i\\
		$BUILD_FILE_UUID /* $filename in Sources */,
    }" "$PROJECT_FILE"
    
    # Add to Core/Services group
    sed -i '' "/path = Services;/a\\
		$FILE_REF_UUID /* $filename */,
" "$PROJECT_FILE"
done

echo "Service files added to Xcode project successfully!"
echo "Please open Xcode and verify the files are properly added to the target."
