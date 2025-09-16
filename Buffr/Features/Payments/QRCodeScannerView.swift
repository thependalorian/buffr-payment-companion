//
//  QRCodeScannerView.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import SwiftUI
import AVFoundation

// MARK: - QR Code Scanner View
struct QRCodeScannerView: View {
    @StateObject private var cameraService = CameraService.shared
    @State private var showingPaymentDetails = false
    @State private var scannedCode: String = ""
    @Environment(\.dismiss) private var dismiss
    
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
        .onReceive(cameraService.$scannedCode) { code in
            if !code.isEmpty {
                scannedCode = code
                showingPaymentDetails = true
            }
        }
        .sheet(isPresented: $showingPaymentDetails) {
            PaymentDetailsView(scannedCode: scannedCode)
        }
    }
    
    private var topBar: some View {
        HStack {
            Button("Cancel") {
                dismiss()
            }
            .font(.buffrBody)
            .foregroundColor(.white)
            
            Spacer()
            
            Text("Scan QR Code")
                .font(.buffrHeadline)
                .foregroundColor(.white)
            
            Spacer()
            
            Button("Flash") {
                cameraService.toggleFlash()
            }
            .font(.buffrBody)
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
            
            // Center crosshair
            Image(systemName: "plus")
                .font(.title)
                .foregroundColor(.buffrPrimary)
                .opacity(0.7)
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
            .font(.buffrBody)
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

// MARK: - Camera Preview View
struct CameraPreviewView: UIViewRepresentable {
    @StateObject private var cameraService = CameraService.shared
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: UIScreen.main.bounds)
        cameraService.setupPreviewLayer(in: view)
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        // Update if needed
    }
}

// MARK: - Camera Permission View
struct CameraPermissionView: View {
    var body: some View {
        VStack(spacing: .buffrSpacingL) {
            Image(systemName: "camera.fill")
                .font(.system(size: 60))
                .foregroundColor(.buffrTextSecondary)
            
            Text("Camera Access Required")
                .font(.buffrTitle2)
                .foregroundColor(.buffrText)
            
            Text("Please allow camera access to scan QR codes")
                .font(.buffrBody)
                .foregroundColor(.buffrTextSecondary)
                .multilineTextAlignment(.center)
            
            Button("Open Settings") {
                if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(settingsUrl)
                }
            }
            .font(.buffrBody)
            .foregroundColor(.white)
            .padding(.buffrSpacingM)
            .background(Color.buffrPrimary)
            .cornerRadius(12)
        }
        .padding(.buffrSpacingXL)
        .background(Color.buffrBackground)
    }
}

// MARK: - Payment Details View
struct PaymentDetailsView: View {
    let scannedCode: String
    @Environment(\.dismiss) private var dismiss
    @State private var amount: String = ""
    @State private var description: String = ""
    @State private var isProcessing = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: .buffrSpacingL) {
                // QR Code Info
                VStack(spacing: .buffrSpacingM) {
                    Image(systemName: "qrcode")
                        .font(.system(size: 60))
                        .foregroundColor(.buffrPrimary)
                    
                    Text("QR Code Scanned")
                        .font(.buffrTitle2)
                        .foregroundColor(.buffrText)
                    
                    Text(scannedCode)
                        .font(.buffrCaption1)
                        .foregroundColor(.buffrTextSecondary)
                        .padding(.buffrSpacingS)
                        .background(Color.buffrBorder)
                        .cornerRadius(8)
                }
                
                // Payment Form
                VStack(spacing: .buffrSpacingM) {
                    TextField("Amount (N$)", text: $amount)
                        .textFieldStyle(BuffrTextFieldStyle())
                        .keyboardType(.decimalPad)
                    
                    TextField("Description (Optional)", text: $description)
                        .textFieldStyle(BuffrTextFieldStyle())
                }
                
                Spacer()
                
                // Action Buttons
                VStack(spacing: .buffrSpacingM) {
                    Button("Send Payment") {
                        processPayment()
                    }
                    .buttonStyle(BuffrPrimaryButtonStyle())
                    .disabled(amount.isEmpty || isProcessing)
                    
                    Button("Cancel") {
                        dismiss()
                    }
                    .buttonStyle(BuffrSecondaryButtonStyle())
                }
            }
            .padding(.buffrSpacingL)
            .navigationTitle("Payment Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func processPayment() {
        isProcessing = true
        // Simulate payment processing
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isProcessing = false
            dismiss()
        }
    }
}

// MARK: - Custom Button Styles
struct BuffrPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.buffrBody)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.buffrSpacingM)
            .background(Color.buffrPrimary)
            .cornerRadius(12)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct BuffrSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.buffrBody)
            .foregroundColor(.buffrPrimary)
            .frame(maxWidth: .infinity)
            .padding(.buffrSpacingM)
            .background(Color.buffrSurface)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.buffrPrimary, lineWidth: 1)
            )
            .cornerRadius(12)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Custom Text Field Style
struct BuffrTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .font(.buffrBody)
            .padding(.buffrSpacingM)
            .background(Color.buffrSurface)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.buffrBorder, lineWidth: 1)
            )
            .cornerRadius(12)
    }
}

// MARK: - Preview
struct QRCodeScannerView_Previews: PreviewProvider {
    static var previews: some View {
        QRCodeScannerView()
    }
}