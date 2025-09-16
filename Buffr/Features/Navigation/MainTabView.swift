//
//  MainTabView.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Purpose: Main tab navigation controller for the app
//  Location: Features/Navigation/MainTabView.swift
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @State private var showFloatingAction = false
    
    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                // Home Tab
                HomeDashboardView()
                    .tabItem {
                        Image(systemName: selectedTab == 0 ? "house.fill" : "house")
                        Text("Home")
                    }
                    .tag(0)
                
                // Transactions Tab
                TransactionHistoryView()
                    .tabItem {
                        Image(systemName: selectedTab == 1 ? "list.bullet.rectangle.fill" : "list.bullet.rectangle")
                        Text("Transactions")
                    }
                    .tag(1)
                
                // Wallet Tab
                WalletView()
                    .tabItem {
                        Image(systemName: selectedTab == 2 ? "creditcard.fill" : "creditcard")
                        Text("Wallet")
                    }
                    .tag(2)
                
                // AI Companion Tab
                AIChatAssistantView()
                    .tabItem {
                        Image(systemName: selectedTab == 3 ? "brain.head.profile.fill" : "brain.head.profile")
                        Text("AI")
                    }
                    .tag(3)
                
                // Settings Tab
                SettingsView()
                    .tabItem {
                        Image(systemName: selectedTab == 4 ? "gearshape.fill" : "gearshape")
                        Text("Settings")
                    }
                    .tag(4)
            }
            .accentColor(Color(red: 0.0, green: 0.7, blue: 0.85)) // Buffr primary color
            
            // Floating Action Button
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    
                    Button(action: {
                        showFloatingAction = true
                    }) {
                        Image(systemName: "plus")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 56, height: 56)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 0.0, green: 0.7, blue: 0.85),
                                        Color(red: 0.0, green: 0.6, blue: 0.75)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 100) // Above tab bar
                }
            }
        }
        .sheet(isPresented: $showFloatingAction) {
            FloatingActionSheet(selectedTab: $selectedTab)
        }
    }
}

struct FloatingActionSheet: View {
    @Binding var selectedTab: Int
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Text("Quick Actions")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text("Choose what you'd like to do")
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                }
                .padding(.top, 20)
                
                // Quick Action Buttons
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                    QuickActionCard(
                        icon: "paperplane.fill",
                        title: "Send Money",
                        subtitle: "Transfer to contacts",
                        color: Color(red: 0.0, green: 0.7, blue: 0.85)
                    ) {
                        selectedTab = 2 // Wallet tab
                        dismiss()
                    }
                    
                    QuickActionCard(
                        icon: "qrcode.viewfinder",
                        title: "Scan QR",
                        subtitle: "Pay with QR code",
                        color: Color.orange
                    ) {
                        // Navigate to QR scanner
                        dismiss()
                    }
                    
                    QuickActionCard(
                        icon: "doc.text.fill",
                        title: "Pay Bills",
                        subtitle: "Utility bills",
                        color: Color(red: 0.0, green: 0.8, blue: 0.32)
                    ) {
                        // Navigate to bill payment
                        dismiss()
                    }
                    
                    QuickActionCard(
                        icon: "chart.bar.fill",
                        title: "Analytics",
                        subtitle: "View insights",
                        color: Color.purple
                    ) {
                        selectedTab = 0 // Home tab
                        dismiss()
                    }
                }
                .padding(.horizontal, 20)
                
                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                }
            }
        }
    }
}

struct QuickActionCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 32, weight: .medium))
                    .foregroundColor(color)
                
                VStack(spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 120)
            .background(Color(.systemGray6))
            .cornerRadius(16)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    MainTabView()
}
