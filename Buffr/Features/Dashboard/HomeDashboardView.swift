import SwiftUI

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

    private var recentTransactionsSection: some View {
        // Placeholder for recent transactions
        Text("Recent transactions will be shown here.")
            .font(.buffrBody)
            .foregroundColor(.buffrTextSecondary)
            .padding()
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

#Preview {
    HomeDashboardView()
}