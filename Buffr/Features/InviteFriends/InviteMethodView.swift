//
//  InviteMethodView.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import SwiftUI
import MessageUI

struct InviteMethodView: View {
    let method: InviteMethod
    @ObservedObject var viewModel: InviteFriendsViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var recipient = ""
    @State private var message = ""
    @State private var isSending = false
    @State private var showingMessageComposer = false
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Invite via \(method.title)")) {
                    TextField(recipientPlaceholder, text: $recipient)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(keyboardType)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    
                    if method == .email {
                        TextField("Subject", text: .constant("Join me on Buffr!"))
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .disabled(true)
                    }
                    
                    TextField("Message", text: $message, axis: .vertical)
                        .lineLimit(3...6)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                
                Section(header: Text("Preview")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your message:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(finalMessage)
                            .font(.subheadline)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                    }
                }
                
                Section {
                    Button(action: sendInvite) {
                        HStack {
                            if isSending {
                                ProgressView()
                                    .scaleEffect(0.8)
                            }
                            Text(isSending ? "Sending..." : "Send Invite")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .disabled(!isFormValid || isSending)
                    .buttonStyle(.borderedProminent)
                }
            }
            .navigationTitle(method.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                message = viewModel.inviteMessage
            }
        }
    }
    
    private var recipientPlaceholder: String {
        switch method {
        case .email: return "Email address"
        case .sms: return "Phone number"
        case .share, .social, .qr, .link: return "Recipient"
        }
    }
    
    private var keyboardType: UIKeyboardType {
        switch method {
        case .email: return .emailAddress
        case .sms: return .phonePad
        default: return .default
        }
    }
    
    private var finalMessage: String {
        if message.isEmpty {
            return viewModel.inviteMessage
        }
        return message
    }
    
    private var isFormValid: Bool {
        switch method {
        case .email:
            return !recipient.isEmpty && recipient.contains("@")
        case .sms:
            return !recipient.isEmpty && recipient.count >= 10
        case .share, .social, .qr, .link:
            return true
        }
    }
    
    private func sendInvite() {
        isSending = true
        
        switch method {
        case .email:
            viewModel.sendEmailInvite(
                to: recipient,
                subject: "Join me on Buffr!",
                message: finalMessage
            )
        case .sms:
            viewModel.sendSMSInvite(
                to: recipient,
                message: finalMessage
            )
        case .share, .social, .qr, .link:
            // These will be handled by the system share sheet
            break
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            dismiss()
        }
    }
}

struct ReferralCodeView: View {
    @ObservedObject var viewModel: InviteFriendsViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // QR Code
                VStack(spacing: 16) {
                    Text("Your Referral QR Code")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    // QR Code would be generated here
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                        .frame(width: 200, height: 200)
                        .overlay(
                            VStack {
                                Image(systemName: "qrcode")
                                    .font(.system(size: 60))
                                    .foregroundColor(.secondary)
                                
                                Text("QR Code")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        )
                }
                
                // Referral Code
                VStack(spacing: 12) {
                    Text("Referral Code")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(viewModel.referralCode)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                        .padding()
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(12)
                }
                
                // Referral Link
                VStack(spacing: 12) {
                    Text("Referral Link")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text("https://buffr.app/invite?code=\(viewModel.referralCode)")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                        .multilineTextAlignment(.center)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                }
                
                // Actions
                VStack(spacing: 12) {
                    Button("Copy Link") {
                        viewModel.copyReferralLink()
                    }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)
                    
                    Button("Share") {
                        // Share functionality
                    }
                    .buttonStyle(.bordered)
                    .frame(maxWidth: .infinity)
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Referral Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: nil
        )
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Preview

struct InviteMethodView_Previews: PreviewProvider {
    static var previews: some View {
        InviteMethodView(method: .email, viewModel: InviteFriendsViewModel())
    }
}
