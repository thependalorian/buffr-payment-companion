//
//  TaxCalculatorView.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import SwiftUI

struct TaxCalculatorView: View {
    @StateObject private var taxService = TaxInfoService()
    @State private var selectedYear = Calendar.current.component(.year, from: Date())
    @State private var income = ""
    @State private var isBusiness = false
    @State private var sezQualified = false
    @State private var showingResults = false
    @State private var taxResult: TaxCalculationResult?
    
    private let years = Array(2020...2030)
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header Section
                    headerSection
                    
                    // Tax Year Selection
                    taxYearSection
                    
                    // Income Input Section
                    incomeSection
                    
                    // Business Type Section
                    businessTypeSection
                    
                    // SEZ Qualification Section
                    if isBusiness {
                        sezQualificationSection
                    }
                    
                    // Calculate Button
                    calculateButton
                    
                    // Results Section
                    if showingResults, let result = taxResult {
                        resultsSection(result)
                    }
                    
                    // Tax Information Section
                    taxInfoSection
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
            }
            .background(Color(red: 0.98, green: 0.98, blue: 0.98)) // #FAFAFA
            .navigationTitle("Tax Calculator")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: - Header Section - Updated to match wireframe
    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 48))
                .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85)) // Buffr primary
            
            Text("2025/26 Tax Calculator")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.primary)
            
            Text("Calculate your tax obligations based on the latest Namibia tax rates")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }
    
    // MARK: - Tax Year Section
    private var taxYearSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tax Year")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
            
            Picker("Tax Year", selection: $selectedYear) {
                ForEach(years, id: \.self) { year in
                    Text("\(year)/\(year + 1)")
                        .tag(year)
                }
            }
            .pickerStyle(MenuPickerStyle())
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.white)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
        }
    }
    
    // MARK: - Income Section
    private var incomeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Annual Income")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
            
            HStack {
                Text("N$")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                    .frame(width: 30)
                
                TextField("Enter your annual income", text: $income)
                    .textFieldStyle(TaxTextFieldStyle())
                    .keyboardType(.decimalPad)
                    .font(.system(size: 18, weight: .semibold, design: .monospaced))
            }
        }
    }
    
    // MARK: - Business Type Section
    private var businessTypeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Account Type")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
            
            VStack(spacing: 8) {
                Button(action: { isBusiness = false }) {
                    HStack {
                        Image(systemName: isBusiness ? "circle" : "checkmark.circle.fill")
                            .foregroundColor(isBusiness ? .gray : Color(red: 0.0, green: 0.71, blue: 0.85))
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Individual")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.primary)
                            
                            Text("Personal income tax")
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    .padding(12)
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(isBusiness ? Color.gray.opacity(0.3) : Color(red: 0.0, green: 0.71, blue: 0.85), lineWidth: 1)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                
                Button(action: { isBusiness = true }) {
                    HStack {
                        Image(systemName: isBusiness ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(isBusiness ? Color(red: 0.0, green: 0.71, blue: 0.85) : .gray)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Business")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.primary)
                            
                            Text("Corporate income tax")
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    .padding(12)
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(isBusiness ? Color(red: 0.0, green: 0.71, blue: 0.85) : Color.gray.opacity(0.3), lineWidth: 1)
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
    
    // MARK: - SEZ Qualification Section
    private var sezQualificationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Special Economic Zone (SEZ)")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
            
            HStack {
                Button(action: { sezQualified.toggle() }) {
                    Image(systemName: sezQualified ? "checkmark.square.fill" : "square")
                        .foregroundColor(sezQualified ? Color(red: 0.0, green: 0.71, blue: 0.85) : .gray)
                        .font(.system(size: 20))
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("SEZ Qualified Business")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.primary)
                    
                    Text("20% corporate tax rate (vs 30% standard)")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            .padding(12)
            .background(Color.white)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
        }
    }
    
    // MARK: - Calculate Button
    private var calculateButton: some View {
        Button(action: calculateTax) {
            HStack {
                Text("Calculate Tax")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Color(red: 0.0, green: 0.71, blue: 0.85)) // #00B4D8
            .cornerRadius(12)
            .shadow(color: Color(red: 0.0, green: 0.71, blue: 0.85).opacity(0.3), radius: 4, x: 0, y: 2)
        }
        .disabled(income.isEmpty || Double(income) == nil)
    }
    
    // MARK: - Results Section
    private func resultsSection(_ result: TaxCalculationResult) -> some View {
        VStack(spacing: 16) {
            HStack {
                Text("Tax Calculation Results")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            VStack(spacing: 12) {
                // Tax Owed
                ResultRow(
                    title: "Tax Owed",
                    value: formatCurrency(result.taxOwed),
                    color: Color(red: 1.0, green: 0.27, blue: 0.27) // #FF4444
                )
                
                // Refund or Amount Due
                ResultRow(
                    title: result.isRefund ? "Refund" : "Amount Due",
                    value: formatCurrency(abs(result.refundOrDue)),
                    color: result.isRefund ? Color(red: 0.0, green: 0.8, blue: 0.32) : Color(red: 1.0, green: 0.27, blue: 0.27)
                )
                
                // Effective Rate
                ResultRow(
                    title: "Effective Tax Rate",
                    value: String(format: "%.1f%%", result.effectiveRate),
                    color: Color(red: 0.0, green: 0.71, blue: 0.85) // #00B4D8
                )
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
    }
    
    // MARK: - Tax Information Section
    private var taxInfoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("2025/26 Tax Information")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
            
            VStack(spacing: 8) {
                TaxInfoRow(
                    title: "Individual Tax Brackets",
                    description: "0% up to N$50,000, then 18%, 25%, 28%, 30%, 32%"
                )
                
                TaxInfoRow(
                    title: "Corporate Tax Rate",
                    description: "30% for non-mining companies (reduced from 32%)"
                )
                
                TaxInfoRow(
                    title: "SEZ Tax Rate",
                    description: "20% for qualified Special Economic Zone businesses"
                )
                
                TaxInfoRow(
                    title: "Dividend Tax",
                    description: "10% dividend tax effective January 2026"
                )
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
    }
    
    // MARK: - Helper Methods
    private func calculateTax() {
        guard let incomeValue = Double(income) else { return }
        
        let result = taxService.calculateTax(
            year: selectedYear,
            income: Decimal(incomeValue),
            isBusiness: isBusiness,
            sezQualified: sezQualified
        )
        
        taxResult = result
        showingResults = true
    }
    
    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "NAD"
        formatter.locale = Locale(identifier: "en_NA")
        
        return formatter.string(from: amount as NSDecimalNumber) ?? "N$0.00"
    }
}

// MARK: - Result Row
struct ResultRow: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.primary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .monospaced))
                .foregroundColor(color)
        }
    }
}

// MARK: - Tax Info Row
struct TaxInfoRow: View {
    let title: String
    let description: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.primary)
            
            Text(description)
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Custom Text Field Style
struct TaxTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.white)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
    }
}

// MARK: - Preview
struct TaxCalculatorView_Previews: PreviewProvider {
    static var previews: some View {
        TaxCalculatorView()
    }
}
