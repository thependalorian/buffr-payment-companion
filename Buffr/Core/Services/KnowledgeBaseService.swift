/**
 * Buffr Knowledge Base Service
 * Provides AI agents with access to comprehensive knowledge about Namibia's economy,
 * Buffr's business model, regulatory environment, and operational guidelines.
 * 
 * This service serves as the central repository for all contextual information
 * that AI agents need to provide accurate, relevant, and compliant responses.
 */

import Foundation

class KnowledgeBaseService: ObservableObject {
    static let shared = KnowledgeBaseService()
    
    // MARK: - Core Knowledge Categories
    
    struct NamibiaEconomicContext {
        let totalPopulation: Int = 3_022_401
        let malePopulation: Int = 1_474_224
        let femalePopulation: Int = 1_548_177
        let workingAgePopulation: Int = 1_880_000
        let labourForce: Int = 867_247
        let unemploymentRate: Double = 36.9
        let labourForceParticipationRate: Double = 65.0
        let inflationRate: Double = 3.6
        let informalEconomyGDPPercentage: Double = 24.7
        let informalEconomyValue: Double = 8_000_000_000 // N$8 billion
        let youthLabourForcePercentage: Double = 54.0
    }
    
    struct BuffrBusinessModel {
        let accountActivationFee: Double = 50.0
        let aiPlanMonthlyFee: Double = 150.0
        let monthlyManagementFee: Double = 100.0
        let tokenTopUps: [(price: Double, tokens: Int)] = [
            (50.0, 50),
            (100.0, 120),
            (150.0, 200)
        ]
        let loanInterestRate: Double = 15.0
        let targetCities: [String] = ["Windhoek", "Swakopmund", "Oshakati"]
        let targetAgeGroup: String = "18-35 (Millennials and Gen Z)"
    }
    
    struct RegulatoryBodies {
        let namfisa: String = "Namibia Financial Institutions Supervisory Authority"
        let bankOfNamibia: String = "Bank of Namibia (Central Bank)"
        let namra: String = "Namibia Revenue Agency"
        let bipa: String = "Business and Intellectual Property Authority"
        let nsa: String = "Namibia Statistics Agency"
    }
    
    struct TaxSystem {
        let personalAllowance: Double = 100_000.0
        let corporateTaxRate2025: Double = 30.0
        let corporateTaxRate2026: Double = 28.0
        let sezTaxRate: Double = 20.0
        let dividendTaxRate: Double = 10.0
        let vatRate: Double = 15.0
        let vatThreshold: Double = 500_000.0
        let interestDeductionCap: Double = 30.0
    }
    
    // MARK: - Key Statistics and Facts
    
    func getNamibiaEconomicFacts() -> [String] {
        return [
            "Namibia's total population is 3,022,401 with 48.77% male and 51.27% female",
            "The unemployment rate is 36.9%, with 867,247 people in the labour force",
            "The informal economy accounts for 24.7% of GDP, worth approximately N$8 billion",
            "54% of the labour force is under 35 years old, representing a significant youth demographic",
            "Labour force participation rate has declined from 71% in 2018 to 65% in 2023",
            "Employment decreased by approximately 179,000 people between 2018-2023",
            "Unemployment increased by roughly 298,000 people in the same period"
        ]
    }
    
    func getBuffrServiceFacts() -> [String] {
        return [
            "Buffr charges N$50 for account activation",
            "AI Plan costs N$150/month for unlimited AI interactions with personalized learning",
            "Monthly Management costs N$100/month and includes all transaction fees",
            "Token top-ups available: N$50 (50 tokens), N$100 (120 tokens), N$150 (200 tokens)",
            "Micro-loans offered at 15% interest rate through AI-assisted assessment",
            "Target market: Millennials and Gen Z (18-35 years) in Windhoek, Swakopmund, and Oshakati",
            "All users receive priority support - no tiered support system"
        ]
    }
    
    func getRegulatoryFacts() -> [String] {
        return [
            "NAMFISA regulates financial services and requires micro-lending licenses",
            "Bank of Namibia oversees the national payment system and provides settlement services",
            "NAMRA administers tax collection with ITAS electronic filing system",
            "BIPA handles business registration with over 141,000 entities flagged for deregistration",
            "NSA provides economic statistics and conducts population censuses",
            "Financial Intelligence Act requires AML/KYC compliance for all financial services",
            "National Payment System Act governs payment system operations and compliance"
        ]
    }
    
    func getInformalEconomyFacts() -> [String] {
        return [
            "The informal economy represents 24.7% of Namibia's GDP (~N$8 billion)",
            "Key participants include street vendors, small traders, artisanal miners, and transport operators",
            "The 'No Data → No Rating → No Credit/Tax/Permits' loop traps informal traders",
            "Cash-based operations leave no digital footprint for credit assessment",
            "Limited access to formal business registration and compliance tools",
            "High-cost informal lending dominates with rates up to 300% APR",
            "Buffr creates digital footprints and provides alternative credit scoring for informal traders"
        ]
    }
    
    // MARK: - Agent Guidelines
    
    func getAgentGuidelines() -> [String] {
        return [
            "Always address users by their first name when available",
            "Never process transactions from external bank accounts or cards - Buffr wallet only",
            "Provide education and information, never investment advice",
            "Adapt to user behavior and preferences through personalized learning",
            "All users receive equal priority support - no tiered system",
            "Always check guardrails before processing any transactions",
            "Use simple, jargon-free language appropriate for the user's level",
            "Consider Namibian economic and cultural context in all responses",
            "Maintain helpful, patient, and clear communication tone",
            "Ensure compliance with Namibian regulations and Buffr policies"
        ]
    }
    
    func getCommunicationPrinciples() -> [String] {
        return [
            "Use the user's first name to personalize interactions",
            "Explain financial concepts in simple, understandable terms",
            "Provide step-by-step guidance for complex processes",
            "Reference relevant Namibian regulations when appropriate",
            "Acknowledge the user's specific situation and needs",
            "Offer practical, actionable advice based on their circumstances",
            "Maintain a supportive and encouraging tone",
            "Be transparent about fees, terms, and conditions",
            "Provide context about why certain processes are necessary",
            "Celebrate user achievements and progress"
        ]
    }
    
    // MARK: - Contextual Information
    
    func getContextualInfo(for query: String) -> [String] {
        let lowercaseQuery = query.lowercased()
        var relevantInfo: [String] = []
        
        if lowercaseQuery.contains("unemployment") || lowercaseQuery.contains("job") {
            relevantInfo.append(contentsOf: getNamibiaEconomicFacts().filter { $0.contains("unemployment") || $0.contains("employment") })
        }
        
        if lowercaseQuery.contains("informal") || lowercaseQuery.contains("merchant") {
            relevantInfo.append(contentsOf: getInformalEconomyFacts())
        }
        
        if lowercaseQuery.contains("tax") || lowercaseQuery.contains("namra") {
            relevantInfo.append(contentsOf: getRegulatoryFacts().filter { $0.contains("NAMRA") || $0.contains("tax") })
        }
        
        if lowercaseQuery.contains("buffr") || lowercaseQuery.contains("service") {
            relevantInfo.append(contentsOf: getBuffrServiceFacts())
        }
        
        if lowercaseQuery.contains("loan") || lowercaseQuery.contains("credit") {
            relevantInfo.append("Buffr offers micro-loans at 15% interest rate through AI-assisted assessment")
            relevantInfo.append("Alternative credit scoring available for users with no formal credit history")
            relevantInfo.append("Loans capped at 1/3 of net pay to ensure responsible lending")
        }
        
        if lowercaseQuery.contains("payment") || lowercaseQuery.contains("wallet") {
            relevantInfo.append("Buffr Wallet provides digital wallet functionality for storing, sending, and receiving money")
            relevantInfo.append("P2P transfers available using phone numbers or Buffr IDs")
            relevantInfo.append("QR code payments supported for merchants and users")
            relevantInfo.append("All transactions must be processed through Buffr wallet - no external accounts")
        }
        
        if lowercaseQuery.contains("gdp") || lowercaseQuery.contains("economy") || lowercaseQuery.contains("macroeconomic") {
            relevantInfo.append(contentsOf: getMacroeconomicFacts())
        }
        
        if lowercaseQuery.contains("bank of namibia") || lowercaseQuery.contains("data") || lowercaseQuery.contains("framework") {
            relevantInfo.append(contentsOf: getBankOfNamibiaFramework())
        }
        
        if lowercaseQuery.contains("competition") || lowercaseQuery.contains("market") || lowercaseQuery.contains("literacy") {
            relevantInfo.append(contentsOf: getCompetitiveLandscape())
        }
        
        if lowercaseQuery.contains("strategy") || lowercaseQuery.contains("opportunity") || lowercaseQuery.contains("differentiation") {
            relevantInfo.append(contentsOf: getStrategicImplications())
        }
        
        if lowercaseQuery.contains("investment") || lowercaseQuery.contains("esg") || lowercaseQuery.contains("framework") {
            relevantInfo.append(contentsOf: getInternationalInvestmentFramework())
        }
        
        if lowercaseQuery.contains("imf") || lowercaseQuery.contains("risk") || lowercaseQuery.contains("stability") {
            relevantInfo.append(contentsOf: getIMFCountryRiskAssessment())
        }
        
        if lowercaseQuery.contains("sandbox") || lowercaseQuery.contains("innovation") || lowercaseQuery.contains("testing") {
            relevantInfo.append(contentsOf: getNAMFISARegulatorySandbox())
        }
        
        if lowercaseQuery.contains("moody") || lowercaseQuery.contains("rating") || lowercaseQuery.contains("credit") {
            relevantInfo.append(contentsOf: getMoodysSovereignRatings())
        }
        
        if lowercaseQuery.contains("letshego") || lowercaseQuery.contains("partnership") || lowercaseQuery.contains("africa") {
            relevantInfo.append(contentsOf: getLetshegoPartnership())
        }
        
        if lowercaseQuery.contains("accounting") || lowercaseQuery.contains("reporting") || lowercaseQuery.contains("financial") {
            relevantInfo.append(contentsOf: getAccountingStandards())
        }
        
        if lowercaseQuery.contains("fic") || lowercaseQuery.contains("aml") || lowercaseQuery.contains("compliance") {
            relevantInfo.append(contentsOf: getFICNamibiaCompliance())
        }
        
        return relevantInfo.isEmpty ? ["Please refer to the comprehensive knowledge base for detailed information about your query."] : relevantInfo
    }
    
    // MARK: - Quick Reference
    
    func getQuickReference() -> [String: Any] {
        return [
            "population": 3_022_401,
            "unemployment_rate": 36.9,
            "informal_economy_percentage": 24.7,
            "youth_labour_force_percentage": 54.0,
            "ai_plan_fee": 150.0,
            "monthly_management_fee": 100.0,
            "account_activation_fee": 50.0,
            "loan_interest_rate": 15.0,
            "target_cities": ["Windhoek", "Swakopmund", "Oshakati"],
            "regulatory_bodies": ["NAMFISA", "Bank of Namibia", "NAMRA", "BIPA", "NSA"]
        ]
    }
    
    // MARK: - Compliance Information
    
    func getComplianceRequirements() -> [String] {
        return [
            "KYC/AML procedures required for all financial services",
            "Personal data protection and privacy compliance",
            "Regular reporting to regulatory bodies (NAMFISA, BoN, NAMRA)",
            "Fair lending practices and consumer protection",
            "Transparent terms and conditions",
            "Dispute resolution procedures",
            "Audit trails and comprehensive logging",
            "Data security and encryption standards"
        ]
    }
    
    // MARK: - Educational Resources
    
    func getFinancialLiteracyTopics() -> [String] {
        return [
            "Budgeting and expense management",
            "Saving and emergency fund building",
            "Debt management and responsible borrowing",
            "Credit building and understanding credit scores",
            "Basic financial product education (not investment advice)",
            "Business registration and compliance",
            "Tax obligations and filing procedures",
            "Consumer rights and protections"
        ]
    }
    
    // MARK: - Market Opportunities
    
    func getMarketOpportunities() -> [String] {
        return [
            "Significant unbanked population requiring financial inclusion",
            "High-cost informal lending market (up to 300% APR) presents opportunity",
            "Digital divide between rural and urban areas",
            "Large youth market (54% of labour force under 35)",
            "Government need for real-time economic data",
            "SADC regional expansion opportunities",
            "Cross-border payment system integration",
            "Partnership opportunities with regional fintech companies"
        ]
    }
    
    // MARK: - Risk Management
    
    func getRiskFactors() -> [String] {
        return [
            "High unemployment rate (36.9%) affects repayment capacity",
            "Informal economy volatility and cash-based operations",
            "Regulatory compliance requirements and potential changes",
            "Technology infrastructure and connectivity challenges",
            "Currency fluctuations and economic instability",
            "Competition from traditional banks and informal lenders",
            "Data security and privacy concerns",
            "User adoption and behavior change requirements"
        ]
    }
    
    // MARK: - Success Metrics
    
    func getSuccessMetrics() -> [String] {
        return [
            "User acquisition and retention rates",
            "Transaction volume and frequency",
            "Loan disbursement and repayment rates",
            "Financial inclusion impact measurement",
            "User financial health improvement",
            "Regulatory compliance scores",
            "Customer satisfaction and NPS scores",
            "Revenue growth and profitability metrics"
        ]
    }
    
    // MARK: - Macroeconomic Context
    
    func getMacroeconomicFacts() -> [String] {
        return [
            "National output (GDP) is the ultimate budget constraint for any country - large volumes of output, not large quantities of money, make nations prosperous",
            "GDP measurement requires avoiding double-counting by focusing on value added at each production stage or final sales only",
            "Macroeconomic forces affect daily life through inflation rates, interest rates, and exchange rates that influence prices, borrowing costs, and foreign asset values",
            "Business managers with macroeconomic understanding can better anticipate and respond to major events like currency depreciation or interest rate changes",
            "Macroeconomics rests on three pillars: output, money, and expectations - understanding these fundamentals is essential for business success",
            "The informal economy represents a significant portion of GDP but lacks digital footprints, creating opportunities for financial inclusion through technology"
        ]
    }
    
    func getBankOfNamibiaFramework() -> [String] {
        return [
            "Bank of Namibia uses comprehensive data engineering framework with cloud-based and on-premises components for digital transformation",
            "Data infrastructure includes Microsoft SQL Server/Azure SQL Database, Azure Synapse Analytics, and Azure Data Lake for structured data and warehousing",
            "ETL/ELT processes use SQL Server Integration Services and Azure Data Factory for data integration, transformation, and pipeline orchestration",
            "Data quality management includes validation for accuracy, completeness, consistency, timeliness, and compliance with comprehensive monitoring",
            "Business intelligence uses Microsoft Power BI for dashboards, reports, KPIs, and datasets with proper authentication and authorization controls",
            "Data modeling follows best practices including dimensional modeling, star schema, and data governance principles for business-level insights"
        ]
    }
    
    func getCompetitiveLandscape() -> [String] {
        return [
            "Namibian financial literacy ecosystem includes Bank Windhoek, Letshego Namibia, Foster Digital Education, NamPost, and government initiatives",
            "Market segmentation requires STP analysis focusing on customer segments, targeting strategies, and positioning relative to competitors",
            "International benchmarks include Khan Academy's online education model and India's RBI financial literacy initiatives and Jan Dhan Yojana program",
            "Competitive advantage comes from AI-powered personalized learning that adapts to user behavior and preferences",
            "Technology integration with Bank of Namibia's framework creates opportunities for data sharing and regulatory compliance",
            "Market positioning leverages youth demographic (54% under 35) and informal economy (24.7% of GDP) for financial inclusion opportunities"
        ]
    }
    
    func getStrategicImplications() -> [String] {
        return [
            "High unemployment (36.9%) and large informal economy create substantial demand for financial inclusion services",
            "AI-powered personalized approach differentiates Buffr from traditional banks and generic government education programs",
            "Regulatory alignment with Bank of Namibia framework ensures compliance and potential for future integration",
            "Technology stack compatibility with national infrastructure creates opportunities for economic data contribution",
            "Comprehensive solution addresses the 'No Data → No Rating → No Credit/Tax/Permits' loop that traps informal traders",
            "Market opportunity exists in bridging formal financial services with informal economy needs through technology and education"
        ]
    }
    
    func getInternationalInvestmentFramework() -> [String] {
        return [
            "Namibia's macroeconomic backdrop presents opportunities through political stability and commitment to financial inclusion",
            "African fintech sector shows strong growth potential with projected revenues of $65 billion by 2030",
            "ESG considerations align with Buffr's focus on financial inclusion and social impact objectives",
            "Country, sector, and stock analysis framework provides insights for global fintech positioning",
            "Digital-first approach reduces environmental impact compared to traditional banking infrastructure",
            "Governance considerations include strong compliance frameworks and transparent reporting practices"
        ]
    }
    
    func getIMFCountryRiskAssessment() -> [String] {
        return [
            "External sector risks include dependence on commodity exports and vulnerability to global price fluctuations",
            "Public sector risks encompass government debt levels and fiscal sustainability affecting economic stability",
            "Financial sector risks include banking system stability, credit growth, and asset quality",
            "Buffr's domestic focus and diversified revenue streams provide resilience to macroeconomic risks",
            "AI-powered analytics can contribute to financial stability through early warning systems",
            "Integration with national payment systems supports financial stability objectives"
        ]
    }
    
    func getNAMFISARegulatorySandbox() -> [String] {
        return [
            "Regulatory sandbox provides structured environment for testing innovative financial products and services",
            "Sandbox process includes application, selection, testing agreement, monitoring, and exit stages",
            "Controlled environment enables testing of AI-powered financial services and personalized recommendations",
            "Structured process helps identify regulatory issues and consumer protection concerns before deployment",
            "Access to regulatory guidance and support reduces compliance uncertainty and accelerates time to market",
            "Focus on financial inclusion and consumer protection aligns with Buffr's mission and business model"
        ]
    }
    
    func getMoodysSovereignRatings() -> [String] {
        return [
            "Sovereign ratings assess Economic Strength, Institutions and Governance, Fiscal Strength, and Event Risk",
            "Namibia's sovereign rating reflects economic fundamentals, institutional quality, and policy effectiveness",
            "Rating affects cost of capital, foreign investment flows, and overall economic stability",
            "Higher sovereign ratings indicate more stable environments supporting fintech growth and innovation",
            "Understanding sovereign credit risk enables better strategic planning and risk management",
            "Diversified revenue streams and domestic focus provide insulation from sovereign risk"
        ]
    }
    
    func getLetshegoPartnership() -> [String] {
        return [
            "Letshego operates across 11 African markets with focus on retail financial services and financial inclusion",
            "Company demonstrates resilience in challenging macroeconomic conditions across Sub-Saharan Africa",
            "Growth strategy emphasizes digital transformation, customer acquisition, and underserved market expansion",
            "Partnership creates synergies through established market presence and regulatory expertise",
            "Combination of traditional financial services experience with AI-powered platform creates comprehensive solution",
            "Enables rapid scaling across multiple markets while maintaining local knowledge and regulatory compliance"
        ]
    }
    
    func getAccountingStandards() -> [String] {
        return [
            "Understanding synonymous accounting terms is crucial for accurate financial reporting and regulatory compliance",
            "Key terms include Balance Sheet (Statement of Financial Position), Income Statement (Statement of Operations)",
            "Revenue (Sales, Sales Revenue), Net Income (Net Earnings, Profit) reflect different accounting standards",
            "Platform must accommodate different accounting standards and terminology across various markets",
            "Integration of standardized reporting with local requirements ensures accuracy and international comparability",
            "AI-powered platform enhances financial reporting through automated data collection and analysis"
        ]
    }
    
    func getFICNamibiaCompliance() -> [String] {
        return [
            "Namibia's FATF grey listing in February 2024 affects entire financial services sector including fintech",
            "Grey listing indicates deficiencies in AML/CFT effectiveness requiring enhanced due diligence procedures",
            "May impact foreign direct investment, trade, and financial transactions with global community",
            "Buffr must implement robust AML/CFT frameworks meeting international standards",
            "AI-powered analytics can identify suspicious patterns and automate compliance reporting",
            "Focus on financial inclusion must be balanced with robust compliance measures for financial integrity"
        ]
    }
}

// MARK: - Extensions for Easy Access

extension KnowledgeBaseService {
    
    /// Get comprehensive context for AI agent responses
    func getAgentContext(for userQuery: String, userProfile: UserProfile? = nil) -> String {
        var context = "Namibia Economic Context: "
        context += getNamibiaEconomicFacts().joined(separator: "; ")
        context += "\n\nBuffr Services: "
        context += getBuffrServiceFacts().joined(separator: "; ")
        context += "\n\nAgent Guidelines: "
        context += getAgentGuidelines().joined(separator: "; ")
        
        if let profile = userProfile {
            context += "\n\nUser Context: "
            context += "Name: \(profile.name), Employment: \(profile.employmentStatus), "
            context += "Income: \(profile.monthlyIncome ?? 0), Merchant: \(profile.informalTrader)"
        }
        
        context += "\n\nQuery Context: "
        context += getContextualInfo(for: userQuery).joined(separator: "; ")
        
        return context
    }
    
    /// Get regulatory context for compliance-related queries
    func getRegulatoryContext() -> String {
        return "Regulatory Environment: " + getRegulatoryFacts().joined(separator: "; ")
    }
    
    /// Get informal economy context for merchant-related queries
    func getInformalEconomyContext() -> String {
        return "Informal Economy: " + getInformalEconomyFacts().joined(separator: "; ")
    }
}
