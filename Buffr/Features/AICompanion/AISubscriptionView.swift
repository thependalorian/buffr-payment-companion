//
//  AISubscriptionView.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import SwiftUI

// MARK: - AI Subscription View
struct AISubscriptionView: View {
    @StateObject private var subscriptionService = AISubscriptionService()
    @State private var showingPlanSelection = false
    @State private var selectedPlan: AISubscriptionPlan?
    @State private var showingPaymentSheet = false
    @State private var showingUsageDetails = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: .buffrSpacingL) {
                    // Current Subscription Header
                    currentSubscriptionSection
                    
                    // Token Usage
                    tokenUsageSection
                    
                    // Available Plans
                    availablePlansSection
                    
                    // Usage Analytics
                    usageAnalyticsSection
                }
                .padding(.buffrSpacingM)
            }
            .background(Color.buffrBackground)
            .navigationTitle("AI Assistant")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Usage") {
                        showingUsageDetails = true
                    }
                    .font(.buffrCaption1)
                    .foregroundColor(.buffrPrimary)
                }
            }
            .sheet(isPresented: $showingPlanSelection) {
                PlanSelectionView(
                    availablePlans: subscriptionService.availablePlans,
                    currentPlan: subscriptionService.currentSubscription?.planId,
                    onPlanSelected: { plan in
                        selectedPlan = plan
                        showingPaymentSheet = true
                    }
                )
            }
            .sheet(isPresented: $showingPaymentSheet) {
                if let plan = selectedPlan {
                    PaymentConfirmationView(
                        plan: plan,
                        onConfirm: {
                            Task {
                                try? await subscriptionService.subscribe(to: plan)
                            }
                            showingPaymentSheet = false
                        },
                        onCancel: {
                            showingPaymentSheet = false
                        }
                    )
                }
            }
            .sheet(isPresented: $showingUsageDetails) {
                UsageDetailsView(
                    usage: subscriptionService.tokenUsage,
                    analytics: subscriptionService.getUsageAnalytics()
                )
            }
        }
    }
    
    // MARK: - Current Subscription Section
    private var currentSubscriptionSection: some View {
        VStack(spacing: .buffrSpacingM) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .font(.title)
                    .foregroundColor(.buffrPrimary)
                
                VStack(alignment: .leading, spacing: .buffrSpacingXS) {
                    Text("Current Plan")
                        .font(.buffrSubheadline)
                        .foregroundColor(.buffrTextSecondary)
                    
                    if let subscription = subscriptionService.currentSubscription,
                       let plan = subscriptionService.availablePlans.first(where: { $0.id == subscription.planId }) {
                        Text(plan.name)
                            .font(.buffrHeadline)
                            .foregroundColor(.buffrText)
                    } else {
                        Text("No Active Plan")
                            .font(.buffrHeadline)
                            .foregroundColor(.buffrTextSecondary)
                    }
                }
                
                Spacer()
                
                if let subscription = subscriptionService.currentSubscription {
                    VStack(alignment: .trailing, spacing: .buffrSpacingXS) {
                        Text("Expires")
                            .font(.buffrCaption1)
                            .foregroundColor(.buffrTextSecondary)
                        
                        Text(subscription.endDate, style: .date)
                            .font(.buffrCaption1)
                            .foregroundColor(.buffrText)
                    }
                }
            }
            
            if let subscription = subscriptionService.currentSubscription {
                HStack {
                    Text("\(subscription.daysRemaining) days remaining")
                        .font(.buffrCaption1)
                        .foregroundColor(.buffrTextSecondary)
                    
                    Spacer()
                    
                    if subscription.autoRenew {
                        HStack(spacing: .buffrSpacingXS) {
                            Image(systemName: "arrow.clockwise")
                                .font(.caption)
                            Text("Auto-renewal ON")
                                .font(.buffrCaption1)
                        }
                        .foregroundColor(.buffrSuccess)
                    }
                }
            }
        }
        .padding(.buffrSpacingL)
        .background(Color.buffrSurface)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
    }
    
    // MARK: - Token Usage Section
    private var tokenUsageSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            HStack {
                Text("Token Usage")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                
                Spacer()
                
                let status = subscriptionService.getTokenStatus()
                HStack(spacing: .buffrSpacingXS) {
                    Image(systemName: status.icon)
                        .foregroundColor(status.color)
                    Text(status == .good ? "Good" : status == .moderate ? "Moderate" : status == .warning ? "Warning" : "Critical")
                        .font(.buffrCaption1)
                        .foregroundColor(status.color)
                }
            }
            
            VStack(spacing: .buffrSpacingS) {
                HStack {
                    Text("Used")
                        .font(.buffrBody)
                        .foregroundColor(.buffrTextSecondary)
                    
                    Spacer()
                    
                    Text(subscriptionService.tokenUsage.formattedUsage)
                        .font(.buffrBody)
                        .foregroundColor(.buffrText)
                        .fontWeight(.medium)
                }
                
                ProgressView(value: subscriptionService.tokenUsage.usagePercentage)
                    .progressViewStyle(LinearProgressViewStyle(tint: subscriptionService.getTokenStatus().color))
                    .scaleEffect(x: 1, y: 2, anchor: .center)
                
                HStack {
                    Text("Remaining")
                        .font(.buffrCaption1)
                        .foregroundColor(.buffrTextSecondary)
                    
                    Spacer()
                    
                    Text("\(subscriptionService.tokenUsage.remaining) tokens")
                        .font(.buffrCaption1)
                        .foregroundColor(.buffrTextSecondary)
                }
            }
        }
        .padding(.buffrSpacingL)
        .background(Color.buffrSurface)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
    }
    
    // MARK: - Available Plans Section
    private var availablePlansSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            HStack {
                Text("Available Plans")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                
                Spacer()
                
                Button("Change Plan") {
                    showingPlanSelection = true
                }
                .font(.buffrCaption1)
                .foregroundColor(.buffrPrimary)
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: .buffrSpacingM) {
                ForEach(subscriptionService.availablePlans) { plan in
                    PlanCard(
                        plan: plan,
                        isCurrentPlan: subscriptionService.currentSubscription?.planId == plan.id,
                        onSelect: {
                            selectedPlan = plan
                            showingPaymentSheet = true
                        }
                    )
                }
            }
        }
    }
    
    // MARK: - Usage Analytics Section
    private var usageAnalyticsSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            Text("Usage Analytics")
                .font(.buffrHeadline)
                .foregroundColor(.buffrText)
            
            let analytics = subscriptionService.getUsageAnalytics()
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: .buffrSpacingM) {
                AnalyticsCard(
                    title: "Daily Average",
                    value: "\(analytics.dailyAverage)",
                    icon: "calendar",
                    color: .buffrPrimary
                )
                
                AnalyticsCard(
                    title: "Weekly Usage",
                    value: "\(analytics.weeklyUsage)",
                    icon: "chart.bar",
                    color: .buffrSecondary
                )
                
                AnalyticsCard(
                    title: "Projected Monthly",
                    value: "\(analytics.projectedMonthlyUsage)",
                    icon: "chart.line.uptrend.xyaxis",
                    color: .buffrSuccess
                )
                
                AnalyticsCard(
                    title: "Days Until Reset",
                    value: "\(analytics.daysUntilReset)",
                    icon: "clock",
                    color: .buffrWarning
                )
            }
        }
    }
}

// MARK: - Plan Card
struct PlanCard: View {
    let plan: AISubscriptionPlan
    let isCurrentPlan: Bool
    let onSelect: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            HStack {
                VStack(alignment: .leading, spacing: .buffrSpacingXS) {
                    Text(plan.name)
                        .font(.buffrHeadline)
                        .foregroundColor(.buffrText)
                    
                    Text(plan.formattedPrice)
                        .font(.buffrTitle3)
                        .foregroundColor(.buffrPrimary)
                        .fontWeight(.bold)
                }
                
                Spacer()
                
                if plan.isPopular {
                    Text("POPULAR")
                        .font(.buffrCaption2)
                        .foregroundColor(.white)
                        .padding(.horizontal, .buffrSpacingS)
                        .padding(.vertical, .buffrSpacingXS)
                        .background(Color.buffrWarning)
                        .cornerRadius(4)
                }
                
                if let savings = plan.savingsPercentage {
                    Text("\(savings)% OFF")
                        .font(.buffrCaption2)
                        .foregroundColor(.buffrSuccess)
                        .padding(.horizontal, .buffrSpacingS)
                        .padding(.vertical, .buffrSpacingXS)
                        .background(Color.buffrSuccess.opacity(0.1))
                        .cornerRadius(4)
                }
            }
            
            VStack(alignment: .leading, spacing: .buffrSpacingXS) {
                Text("\(plan.tokenLimit) tokens")
                    .font(.buffrBody)
                    .foregroundColor(.buffrText)
                
                Text(plan.duration.displayName)
                    .font(.buffrCaption1)
                    .foregroundColor(.buffrTextSecondary)
            }
            
            VStack(alignment: .leading, spacing: .buffrSpacingXS) {
                ForEach(plan.features.prefix(3), id: \.self) { feature in
                    HStack(spacing: .buffrSpacingXS) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundColor(.buffrSuccess)
                        
                        Text(feature)
                            .font(.buffrCaption1)
                            .foregroundColor(.buffrTextSecondary)
                    }
                }
                
                if plan.features.count > 3 {
                    Text("+ \(plan.features.count - 3) more features")
                        .font(.buffrCaption2)
                        .foregroundColor(.buffrTextSecondary)
                }
            }
            
            Spacer()
            
            Button(isCurrentPlan ? "Current Plan" : "Select Plan") {
                if !isCurrentPlan {
                    onSelect()
                }
            }
            .font(.buffrBody)
            .foregroundColor(isCurrentPlan ? .buffrTextSecondary : .white)
            .frame(maxWidth: .infinity)
            .padding(.buffrSpacingS)
            .background(isCurrentPlan ? Color.buffrBorder : Color.buffrPrimary)
            .cornerRadius(8)
            .disabled(isCurrentPlan)
        }
        .padding(.buffrSpacingM)
        .frame(height: 280)
        .background(Color.buffrSurface)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isCurrentPlan ? Color.buffrPrimary : Color.clear, lineWidth: 2)
        )
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
    }
}

// MARK: - Analytics Card
struct AnalyticsCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: .buffrSpacingS) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.buffrTitle3)
                .foregroundColor(.buffrText)
                .fontWeight(.bold)
            
            Text(title)
                .font(.buffrCaption1)
                .foregroundColor(.buffrTextSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.buffrSpacingM)
        .background(Color.buffrSurface)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Plan Selection View
struct PlanSelectionView: View {
    let availablePlans: [AISubscriptionPlan]
    let currentPlan: String?
    let onPlanSelected: (AISubscriptionPlan) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: .buffrSpacingL) {
                    ForEach(availablePlans) { plan in
                        PlanCard(
                            plan: plan,
                            isCurrentPlan: currentPlan == plan.id,
                            onSelect: {
                                onPlanSelected(plan)
                            }
                        )
                    }
                }
                .padding(.buffrSpacingM)
            }
            .background(Color.buffrBackground)
            .navigationTitle("Choose Plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Payment Confirmation View
struct PaymentConfirmationView: View {
    let plan: AISubscriptionPlan
    let onConfirm: () -> Void
    let onCancel: () -> Void
    @State private var isProcessing = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: .buffrSpacingL) {
                VStack(spacing: .buffrSpacingM) {
                    Image(systemName: "creditcard.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.buffrPrimary)
                    
                    Text("Confirm Payment")
                        .font(.buffrTitle2)
                        .foregroundColor(.buffrText)
                    
                    Text("You will be charged \(plan.formattedPrice) for \(plan.duration.displayName)")
                        .font(.buffrBody)
                        .foregroundColor(.buffrTextSecondary)
                        .multilineTextAlignment(.center)
                }
                
                VStack(alignment: .leading, spacing: .buffrSpacingM) {
                    Text("Plan Details")
                        .font(.buffrHeadline)
                        .foregroundColor(.buffrText)
                    
                    VStack(spacing: .buffrSpacingS) {
                        DetailRow(title: "Plan", value: plan.name)
                        DetailRow(title: "Duration", value: plan.duration.displayName)
                        DetailRow(title: "Token Limit", value: "\(plan.tokenLimit)")
                        DetailRow(title: "Price", value: plan.formattedPrice)
                    }
                }
                .padding(.buffrSpacingL)
                .background(Color.buffrSurface)
                .cornerRadius(16)
                
                Spacer()
                
                VStack(spacing: .buffrSpacingM) {
                    Button("Confirm Payment") {
                        isProcessing = true
                        onConfirm()
                    }
                    .buttonStyle(BuffrPrimaryButtonStyle())
                    .disabled(isProcessing)
                    
                    Button("Cancel") {
                        onCancel()
                    }
                    .buttonStyle(BuffrSecondaryButtonStyle())
                }
            }
            .padding(.buffrSpacingL)
            .navigationTitle("Payment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        onCancel()
                    }
                }
            }
        }
    }
}

// MARK: - Usage Details View
struct UsageDetailsView: View {
    let usage: TokenUsage
    let analytics: UsageAnalytics
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: .buffrSpacingL) {
                    // Usage Overview
                    VStack(alignment: .leading, spacing: .buffrSpacingM) {
                        Text("Usage Overview")
                            .font(.buffrHeadline)
                            .foregroundColor(.buffrText)
                        
                        VStack(spacing: .buffrSpacingS) {
                            DetailRow(title: "Total Used", value: "\(usage.used)")
                            DetailRow(title: "Total Limit", value: "\(usage.limit)")
                            DetailRow(title: "Remaining", value: "\(usage.remaining)")
                            DetailRow(title: "Usage %", value: "\(Int(usage.usagePercentage * 100))%")
                        }
                    }
                    .padding(.buffrSpacingL)
                    .background(Color.buffrSurface)
                    .cornerRadius(16)
                    
                    // Analytics
                    VStack(alignment: .leading, spacing: .buffrSpacingM) {
                        Text("Analytics")
                            .font(.buffrHeadline)
                            .foregroundColor(.buffrText)
                        
                        VStack(spacing: .buffrSpacingS) {
                            DetailRow(title: "Daily Average", value: "\(analytics.dailyAverage)")
                            DetailRow(title: "Weekly Usage", value: "\(analytics.weeklyUsage)")
                            DetailRow(title: "Projected Monthly", value: "\(analytics.projectedMonthlyUsage)")
                            DetailRow(title: "Days Until Reset", value: "\(analytics.daysUntilReset)")
                        }
                    }
                    .padding(.buffrSpacingL)
                    .background(Color.buffrSurface)
                    .cornerRadius(16)
                }
                .padding(.buffrSpacingM)
            }
            .background(Color.buffrBackground)
            .navigationTitle("Usage Details")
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

// MARK: - Preview
struct AISubscriptionView_Previews: PreviewProvider {
    static var previews: some View {
        AISubscriptionView()
    }
}
