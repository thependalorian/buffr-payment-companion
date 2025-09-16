//
//  SellerVerificationView.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import SwiftUI

struct SellerVerificationView: View {
    @StateObject private var viewModel = SellerVerificationViewModel()
    @State private var showingVerificationForm = false
    @State private var showingDocumentUpload = false
    @State private var selectedSeller: VerifiedSeller?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header Section
                    headerSection
                    
                    // Verification Status
                    verificationStatusSection
                    
                    // Quick Actions
                    quickActionsSection
                    
                    // Verified Sellers
                    verifiedSellersSection
                    
                    // Pending Verifications
                    pendingVerificationsSection
                    
                    // Recent Activity
                    recentActivitySection
                }
                .padding()
            }
            .navigationTitle("Seller Verification")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Verify") {
                        showingVerificationForm = true
                    }
                }
            }
            .sheet(isPresented: $showingVerificationForm) {
                SellerVerificationFormView(viewModel: viewModel)
            }
            .sheet(isPresented: $showingDocumentUpload) {
                DocumentUploadView(viewModel: viewModel)
            }
            .sheet(item: $selectedSeller) { seller in
                SellerDetailView(seller: seller, viewModel: viewModel)
            }
            .onAppear {
                viewModel.loadVerificationData()
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Seller Verification")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Text("\(viewModel.verifiedSellersCount) Verified")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("My Status")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(viewModel.myVerificationStatus.displayName)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(viewModel.myVerificationStatus.color)
                }
            }
            
            Text("Build trust in the marketplace through verified seller profiles")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.leading)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Verification Status Section
    
    private var verificationStatusSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Verification Status")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack(spacing: 16) {
                StatusCard(
                    title: "Verified",
                    count: viewModel.verifiedSellersCount,
                    color: .green,
                    icon: "checkmark.circle.fill"
                )
                
                StatusCard(
                    title: "Pending",
                    count: viewModel.pendingVerificationsCount,
                    color: .orange,
                    icon: "clock.fill"
                )
                
                StatusCard(
                    title: "Rejected",
                    count: viewModel.rejectedVerificationsCount,
                    color: .red,
                    icon: "xmark.circle.fill"
                )
            }
        }
    }
    
    // MARK: - Quick Actions Section
    
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack(spacing: 16) {
                QuickActionButton(
                    title: "Start Verification",
                    icon: "person.badge.plus",
                    color: .blue
                ) {
                    showingVerificationForm = true
                }
                
                QuickActionButton(
                    title: "Upload Documents",
                    icon: "doc.fill",
                    color: .green
                ) {
                    showingDocumentUpload = true
                }
                
                QuickActionButton(
                    title: "Check Status",
                    icon: "magnifyingglass",
                    color: .orange
                ) {
                    viewModel.checkVerificationStatus()
                }
            }
        }
    }
    
    // MARK: - Verified Sellers Section
    
    private var verifiedSellersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Verified Sellers")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("View All") {
                    // Navigate to all verified sellers
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            
            if viewModel.verifiedSellers.isEmpty {
                EmptyStateView(
                    icon: "person.circle",
                    title: "No Verified Sellers",
                    message: "Verified sellers in your area will appear here."
                )
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.verifiedSellers.prefix(3)) { seller in
                        SellerCard(seller: seller) {
                            selectedSeller = seller
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Pending Verifications Section
    
    private var pendingVerificationsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Pending Verifications")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("View All") {
                    // Navigate to all pending verifications
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            
            if viewModel.pendingVerifications.isEmpty {
                EmptyStateView(
                    icon: "clock",
                    title: "No Pending Verifications",
                    message: "Your verification requests will appear here."
                )
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.pendingVerifications.prefix(3)) { verification in
                        PendingVerificationCard(verification: verification)
                    }
                }
            }
        }
    }
    
    // MARK: - Recent Activity Section
    
    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Activity")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("View All") {
                    // Navigate to activity history
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            
            if viewModel.recentActivity.isEmpty {
                EmptyStateView(
                    icon: "clock",
                    title: "No Recent Activity",
                    message: "Your verification activity will appear here."
                )
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(viewModel.recentActivity.prefix(5)) { activity in
                        ActivityRow(activity: activity)
                    }
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct StatusCard: View {
    let title: String
    let count: Int
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text("\(count)")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct SellerCard: View {
    let seller: VerifiedSeller
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Profile Image
                AsyncImage(url: URL(string: seller.profileImageUrl ?? "")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Image(systemName: "person.circle.fill")
                        .font(.title)
                        .foregroundColor(.secondary)
                }
                .frame(width: 50, height: 50)
                .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(seller.businessName)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Text(seller.category)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                            .font(.caption)
                        
                        Text("\(seller.rating, specifier: "%.1f")")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                        
                        Text("(\(seller.reviewCount) reviews)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Verified")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.green)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(8)
                    
                    Text(seller.location)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct PendingVerificationCard: View {
    let verification: PendingVerification
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "clock.circle.fill")
                .font(.title2)
                .foregroundColor(.orange)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(verification.businessName)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("Submitted \(verification.submittedDate, formatter: dateFormatter)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text("Status: \(verification.status.displayName)")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(verification.status.color)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(verification.daysPending) days")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                
                if verification.requiresAction {
                    Text("Action Required")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.red)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

struct ActivityRow: View {
    let activity: VerificationActivity
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: activity.type.icon)
                .foregroundColor(activity.type.color)
                .font(.title3)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(activity.description)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                Text(activity.date, formatter: dateFormatter)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if let status = activity.status {
                Text(status.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(status.color)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(status.color.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Date Formatter

private let dateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    return formatter
}()

// MARK: - Preview

struct SellerVerificationView_Previews: PreviewProvider {
    static var previews: some View {
        SellerVerificationView()
    }
}
