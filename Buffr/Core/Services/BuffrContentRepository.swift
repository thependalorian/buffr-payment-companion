import Foundation

// MARK: - Enhanced Buffr Content Repository
class BuffrContentRepository: ContentRepository {
    
    // MARK: - Daily Content
    func getDailyContent(for date: Date, userProfile: UserProfile) -> LearningContent {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
        let contentIndex = dayOfYear % dailyContentTemplates.count
        let template = dailyContentTemplates[contentIndex]
        
        return LearningContent(
            id: UUID(),
            title: template.title,
            description: template.description,
            duration: 5 * 60, // 5 minutes
            difficulty: .beginner,
            contentType: .text,
            topics: template.topics,
            resourceURL: nil,
            interactiveElements: template.interactiveElements
        )
    }
    
    // MARK: - Weekly Content
    func getWeeklyContent(for date: Date, userProfile: UserProfile) -> LearningContent {
        let weekOfYear = Calendar.current.component(.weekOfYear, from: date)
        let contentIndex = weekOfYear % weeklyContentTemplates.count
        let template = weeklyContentTemplates[contentIndex]
        
        return LearningContent(
            id: UUID(),
            title: template.title,
            description: template.description,
            duration: 30 * 60, // 30 minutes
            difficulty: .intermediate,
            contentType: .interactive,
            topics: template.topics,
            resourceURL: nil,
            interactiveElements: template.interactiveElements
        )
    }
    
    // MARK: - Monthly Content
    func getMonthlyContent(for date: Date, userProfile: UserProfile) -> LearningContent {
        let month = Calendar.current.component(.month, from: date)
        let contentIndex = (month - 1) % monthlyContentTemplates.count
        let template = monthlyContentTemplates[contentIndex]
        
        return LearningContent(
            id: UUID(),
            title: template.title,
            description: template.description,
            duration: 60 * 60, // 60 minutes
            difficulty: .advanced,
            contentType: .interactive,
            topics: template.topics,
            resourceURL: nil,
            interactiveElements: template.interactiveElements
        )
    }
    
    // MARK: - Quarterly Content
    func getQuarterlyContent(for date: Date, userProfile: UserProfile) -> LearningContent {
        let quarter = (Calendar.current.component(.month, from: date) - 1) / 3
        let contentIndex = quarter % quarterlyContentTemplates.count
        let template = quarterlyContentTemplates[contentIndex]
        
        return LearningContent(
            id: UUID(),
            title: template.title,
            description: template.description,
            duration: 90 * 60, // 90 minutes
            difficulty: .advanced,
            contentType: .interactive,
            topics: template.topics,
            resourceURL: nil,
            interactiveElements: template.interactiveElements
        )
    }
    
    // MARK: - Seasonal Content
    func getSeasonalContent(for date: Date, userProfile: UserProfile) -> LearningContent {
        let month = Calendar.current.component(.month, from: date)
        
        switch month {
        case 1: // January - New Year Planning
            return LearningContent(
                id: UUID(),
                title: "New Year Financial Planning",
                description: "Start the year right with comprehensive financial planning. Set SMART goals, create your annual budget, and establish healthy financial habits for the year ahead.",
                duration: 45 * 60,
                difficulty: .intermediate,
                contentType: .interactive,
                topics: ["Goal Setting", "Budget Planning", "Financial Habits"],
                resourceURL: nil,
                interactiveElements: [
                    InteractiveElement(type: "calculator", data: ["type": "budget_planner"]),
                    InteractiveElement(type: "quiz", data: ["topic": "financial_goals"])
                ]
            )
            
        case 2...3: // February-March - Tax Season
            return LearningContent(
                id: UUID(),
                title: "Tax Season Preparation",
                description: "Prepare for tax season with proper documentation, understanding of Namibian tax laws, and optimization strategies to minimize your tax liability while remaining compliant.",
                duration: 40 * 60,
                difficulty: .intermediate,
                contentType: .interactive,
                topics: ["Tax Planning", "Documentation", "Compliance"],
                resourceURL: nil,
                interactiveElements: [
                    InteractiveElement(type: "calculator", data: ["type": "tax_calculator"]),
                    InteractiveElement(type: "checklist", data: ["type": "tax_documents"])
                ]
            )
            
        case 4...6: // April-June - Mid-Year Review
            return LearningContent(
                id: UUID(),
                title: "Mid-Year Financial Review",
                description: "Review your financial progress for the first half of the year. Assess goal achievement, adjust strategies, and plan for the remaining months.",
                duration: 50 * 60,
                difficulty: .intermediate,
                contentType: .interactive,
                topics: ["Progress Review", "Strategy Adjustment", "Goal Refinement"],
                resourceURL: nil,
                interactiveElements: [
                    InteractiveElement(type: "dashboard", data: ["type": "progress_tracker"]),
                    InteractiveElement(type: "simulation", data: ["type": "goal_adjustment"])
                ]
            )
            
        case 7...9: // July-September - Back to School
            return LearningContent(
                id: UUID(),
                title: "Education Financial Planning",
                description: "Plan for education expenses, whether for yourself or your children. Learn about education savings, student loans, and scholarship opportunities in Namibia.",
                duration: 35 * 60,
                difficulty: .intermediate,
                contentType: .interactive,
                topics: ["Education Savings", "Student Loans", "Scholarships"],
                resourceURL: nil,
                interactiveElements: [
                    InteractiveElement(type: "calculator", data: ["type": "education_savings"]),
                    InteractiveElement(type: "resource", data: ["type": "scholarship_finder"])
                ]
            )
            
        case 10...12: // October-December - Year-End Planning
            return LearningContent(
                id: UUID(),
                title: "Year-End Financial Planning",
                description: "Prepare for the end of the year with holiday budgeting, tax optimization, and planning for the upcoming year. Make the most of year-end financial opportunities.",
                duration: 55 * 60,
                difficulty: .advanced,
                contentType: .interactive,
                topics: ["Holiday Budgeting", "Tax Optimization", "Year-End Planning"],
                resourceURL: nil,
                interactiveElements: [
                    InteractiveElement(type: "calculator", data: ["type": "holiday_budget"]),
                    InteractiveElement(type: "planner", data: ["type": "year_end_checklist"])
                ]
            )
            
        default:
            return getDailyContent(for: date, userProfile: userProfile)
        }
    }
    
    // MARK: - Behavioral Content
    func getContentForOverspending() -> LearningContent {
        return LearningContent(
            id: UUID(),
            title: "Budget Review and Spending Control",
            description: "Your spending patterns indicate you may be exceeding your budget. Learn effective strategies to control spending, identify triggers, and get back on track with your financial goals.",
            duration: 20 * 60,
            difficulty: .beginner,
            contentType: .interactive,
            topics: ["Budget Review", "Spending Control", "Financial Discipline"],
            resourceURL: nil,
            interactiveElements: [
                InteractiveElement(type: "calculator", data: ["type": "spending_analyzer"]),
                InteractiveElement(type: "quiz", data: ["topic": "spending_triggers"])
            ]
        )
    }
    
    func getContentForLowSavings() -> LearningContent {
        return LearningContent(
            id: UUID(),
            title: "Building Your Savings Habit",
            description: "Your savings rate could be improved. Learn practical strategies to increase your savings, automate the process, and build a strong financial foundation.",
            duration: 25 * 60,
            difficulty: .beginner,
            contentType: .interactive,
            topics: ["Savings Strategies", "Automation", "Financial Foundation"],
            resourceURL: nil,
            interactiveElements: [
                InteractiveElement(type: "calculator", data: ["type": "savings_planner"]),
                InteractiveElement(type: "simulation", data: ["type": "compound_interest"])
            ]
        )
    }
    
    func getContentForDebtManagement() -> LearningContent {
        return LearningContent(
            id: UUID(),
            title: "Effective Debt Management",
            description: "Learn proven strategies to manage and eliminate debt. Understand different debt repayment methods, negotiate with creditors, and avoid common debt traps.",
            duration: 30 * 60,
            difficulty: .intermediate,
            contentType: .interactive,
            topics: ["Debt Repayment", "Negotiation", "Debt Avoidance"],
            resourceURL: nil,
            interactiveElements: [
                InteractiveElement(type: "calculator", data: ["type": "debt_payoff"]),
                InteractiveElement(type: "planner", data: ["type": "debt_strategy"])
            ]
        )
    }
    
    // MARK: - Recommended Content
    func getRecommendedContent(for userProfile: UserProfile, progress: UserProgress) -> [LearningContent] {
        var recommendations: [LearningContent] = []
        
        // Based on user circumstances
        switch userProfile.employmentStatus {
        case .unemployed:
            recommendations.append(getUnemploymentContent())
        case .student:
            recommendations.append(getStudentContent())
        case .selfEmployed:
            recommendations.append(getSelfEmployedContent())
        case .retired:
            recommendations.append(getRetirementContent())
        default:
            break
        }
        
        // Based on financial experience
        switch userProfile.financialExperience {
        case .beginner:
            recommendations.append(getBeginnerContent())
        case .intermediate:
            recommendations.append(getIntermediateContent())
        case .advanced:
            recommendations.append(getAdvancedContent())
        }
        
        // Based on income level
        switch userProfile.incomeLevel {
        case .low:
            recommendations.append(getLowIncomeContent())
        case .middle:
            recommendations.append(getMiddleIncomeContent())
        case .high:
            recommendations.append(getHighIncomeContent())
        }
        
        return recommendations
    }
    
    // MARK: - Content Templates
    
    private let dailyContentTemplates: [ContentTemplate] = [
        ContentTemplate(
            title: "Daily Financial Tip: Track Your Expenses",
            description: "Start your day by tracking yesterday's expenses. This simple habit helps you understand your spending patterns and make better financial decisions.",
            topics: ["Expense Tracking", "Financial Awareness"],
            interactiveElements: [InteractiveElement(type: "tracker", data: ["type": "daily_expenses"])]
        ),
        ContentTemplate(
            title: "Daily Financial Tip: Emergency Fund Check",
            description: "Review your emergency fund progress. Aim to have 3-6 months of expenses saved for unexpected situations.",
            topics: ["Emergency Fund", "Financial Security"],
            interactiveElements: [InteractiveElement(type: "calculator", data: ["type": "emergency_fund"])]
        ),
        ContentTemplate(
            title: "Daily Financial Tip: Smart Shopping",
            description: "Before making any purchase today, ask yourself: Do I need this? Can I afford it? Is there a better deal available?",
            topics: ["Smart Shopping", "Financial Discipline"],
            interactiveElements: [InteractiveElement(type: "checklist", data: ["type": "purchase_decision"])]
        ),
        ContentTemplate(
            title: "Daily Financial Tip: Credit Score Awareness",
            description: "Your credit score affects your ability to borrow money and the interest rates you'll pay. Check your credit report regularly and understand what affects your score.",
            topics: ["Credit Score", "Credit Management"],
            interactiveElements: [InteractiveElement(type: "quiz", data: ["topic": "credit_score"])]
        ),
        ContentTemplate(
            title: "Daily Financial Tip: Investment Basics",
            description: "Learn about the power of compound interest. Even small amounts invested regularly can grow significantly over time.",
            topics: ["Investing", "Compound Interest"],
            interactiveElements: [InteractiveElement(type: "calculator", data: ["type": "compound_interest"])]
        )
    ]
    
    private let weeklyContentTemplates: [ContentTemplate] = [
        ContentTemplate(
            title: "Weekly Deep Dive: Budgeting Fundamentals",
            description: "Master the art of budgeting with the 50/30/20 rule: 50% for needs, 30% for wants, and 20% for savings and debt repayment. Learn to create and maintain a budget that works for your lifestyle.",
            topics: ["Budgeting", "50/30/20 Rule", "Financial Planning"],
            interactiveElements: [
                InteractiveElement(type: "calculator", data: ["type": "budget_planner"]),
                InteractiveElement(type: "simulation", data: ["type": "budget_scenarios"])
            ]
        ),
        ContentTemplate(
            title: "Weekly Deep Dive: Savings Strategies",
            description: "Explore different savings strategies including automated savings, high-yield accounts, and goal-based saving. Learn how to make saving a habit rather than an afterthought.",
            topics: ["Savings Strategies", "Automation", "Goal Setting"],
            interactiveElements: [
                InteractiveElement(type: "calculator", data: ["type": "savings_goals"]),
                InteractiveElement(type: "planner", data: ["type": "savings_plan"])
            ]
        ),
        ContentTemplate(
            title: "Weekly Deep Dive: Credit Management",
            description: "Understand how credit works, how to build good credit, and how to use credit responsibly. Learn about different types of credit and when to use each one.",
            topics: ["Credit Management", "Credit Building", "Responsible Borrowing"],
            interactiveElements: [
                InteractiveElement(type: "calculator", data: ["type": "credit_impact"]),
                InteractiveElement(type: "quiz", data: ["topic": "credit_knowledge"])
            ]
        ),
        ContentTemplate(
            title: "Weekly Deep Dive: Investment Basics",
            description: "Introduction to investing concepts including stocks, bonds, mutual funds, and ETFs. Learn about risk and return, diversification, and how to start investing with small amounts.",
            topics: ["Investing", "Risk and Return", "Diversification"],
            interactiveElements: [
                InteractiveElement(type: "calculator", data: ["type": "investment_returns"]),
                InteractiveElement(type: "simulation", data: ["type": "portfolio_builder"])
            ]
        )
    ]
    
    private let monthlyContentTemplates: [ContentTemplate] = [
        ContentTemplate(
            title: "Monthly Strategic Planning: Financial Health Check",
            description: "Conduct a comprehensive review of your financial situation. Assess your net worth, review your budget performance, and adjust your financial strategy for the upcoming month.",
            topics: ["Financial Health", "Net Worth", "Strategy Adjustment"],
            interactiveElements: [
                InteractiveElement(type: "dashboard", data: ["type": "financial_health"]),
                InteractiveElement(type: "calculator", data: ["type": "net_worth"])
            ]
        ),
        ContentTemplate(
            title: "Monthly Strategic Planning: Goal Review and Adjustment",
            description: "Review your financial goals and assess your progress. Learn how to adjust your goals based on changing circumstances and how to stay motivated throughout your financial journey.",
            topics: ["Goal Setting", "Progress Review", "Motivation"],
            interactiveElements: [
                InteractiveElement(type: "tracker", data: ["type": "goal_progress"]),
                InteractiveElement(type: "planner", data: ["type": "goal_adjustment"])
            ]
        ),
        ContentTemplate(
            title: "Monthly Strategic Planning: Tax Optimization",
            description: "Learn about tax optimization strategies throughout the year. Understand deductions, credits, and other ways to minimize your tax liability while remaining compliant with Namibian tax laws.",
            topics: ["Tax Optimization", "Deductions", "Compliance"],
            interactiveElements: [
                InteractiveElement(type: "calculator", data: ["type": "tax_optimization"]),
                InteractiveElement(type: "checklist", data: ["type": "tax_deductions"])
            ]
        )
    ]
    
    private let quarterlyContentTemplates: [ContentTemplate] = [
        ContentTemplate(
            title: "Quarterly Comprehensive Review: Investment Portfolio",
            description: "Conduct a thorough review of your investment portfolio. Assess performance, rebalance if necessary, and adjust your investment strategy based on market conditions and your changing goals.",
            topics: ["Portfolio Review", "Rebalancing", "Investment Strategy"],
            interactiveElements: [
                InteractiveElement(type: "dashboard", data: ["type": "portfolio_analysis"]),
                InteractiveElement(type: "calculator", data: ["type": "rebalancing"])
            ]
        ),
        ContentTemplate(
            title: "Quarterly Comprehensive Review: Financial Plan Update",
            description: "Update your comprehensive financial plan. Review your insurance coverage, estate planning documents, and overall financial strategy to ensure they align with your current situation and goals.",
            topics: ["Financial Planning", "Insurance", "Estate Planning"],
            interactiveElements: [
                InteractiveElement(type: "planner", data: ["type": "financial_plan"]),
                InteractiveElement(type: "checklist", data: ["type": "insurance_review"])
            ]
        )
    ]
    
    // MARK: - Circumstance-Specific Content
    
    private func getUnemploymentContent() -> LearningContent {
        return LearningContent(
            id: UUID(),
            title: "Financial Management During Unemployment",
            description: "Learn how to manage your finances effectively during unemployment. Create a survival budget, access government benefits, and plan for your return to work.",
            duration: 30 * 60,
            difficulty: .intermediate,
            contentType: .interactive,
            topics: ["Unemployment Benefits", "Survival Budgeting", "Job Search"],
            resourceURL: nil,
            interactiveElements: [
                InteractiveElement(type: "calculator", data: ["type": "survival_budget"]),
                InteractiveElement(type: "resource", data: ["type": "benefits_finder"])
            ]
        )
    }
    
    private func getStudentContent() -> LearningContent {
        return LearningContent(
            id: UUID(),
            title: "Student Financial Management",
            description: "Learn how to manage your finances as a student. Budget for student life, understand student loans, and plan for your financial future after graduation.",
            duration: 25 * 60,
            difficulty: .beginner,
            contentType: .interactive,
            topics: ["Student Budgeting", "Student Loans", "Post-Graduation Planning"],
            resourceURL: nil,
            interactiveElements: [
                InteractiveElement(type: "calculator", data: ["type": "student_budget"]),
                InteractiveElement(type: "planner", data: ["type": "graduation_plan"])
            ]
        )
    }
    
    private func getSelfEmployedContent() -> LearningContent {
        return LearningContent(
            id: UUID(),
            title: "Self-Employed Financial Management",
            description: "Learn how to manage your finances as a self-employed individual. Separate personal and business finances, plan for irregular income, and optimize your tax situation.",
            duration: 40 * 60,
            difficulty: .advanced,
            contentType: .interactive,
            topics: ["Business Finance", "Tax Planning", "Irregular Income"],
            resourceURL: nil,
            interactiveElements: [
                InteractiveElement(type: "calculator", data: ["type": "business_budget"]),
                InteractiveElement(type: "planner", data: ["type": "tax_planning"])
            ]
        )
    }
    
    private func getRetirementContent() -> LearningContent {
        return LearningContent(
            id: UUID(),
            title: "Retirement Financial Management",
            description: "Learn how to manage your finances in retirement. Optimize your retirement income, plan for healthcare costs, and ensure your money lasts throughout retirement.",
            duration: 35 * 60,
            difficulty: .advanced,
            contentType: .interactive,
            topics: ["Retirement Income", "Healthcare Planning", "Estate Planning"],
            resourceURL: nil,
            interactiveElements: [
                InteractiveElement(type: "calculator", data: ["type": "retirement_income"]),
                InteractiveElement(type: "planner", data: ["type": "healthcare_costs"])
            ]
        )
    }
    
    private func getBeginnerContent() -> LearningContent {
        return LearningContent(
            id: UUID(),
            title: "Financial Literacy Fundamentals",
            description: "Start your financial literacy journey with the basics. Learn about money management, banking, and the fundamentals of personal finance.",
            duration: 20 * 60,
            difficulty: .beginner,
            contentType: .interactive,
            topics: ["Money Management", "Banking Basics", "Personal Finance"],
            resourceURL: nil,
            interactiveElements: [
                InteractiveElement(type: "quiz", data: ["topic": "financial_basics"]),
                InteractiveElement(type: "calculator", data: ["type": "simple_budget"])
            ]
        )
    }
    
    private func getIntermediateContent() -> LearningContent {
        return LearningContent(
            id: UUID(),
            title: "Intermediate Financial Strategies",
            description: "Build on your financial knowledge with intermediate strategies. Learn about investing, advanced budgeting, and financial planning.",
            duration: 30 * 60,
            difficulty: .intermediate,
            contentType: .interactive,
            topics: ["Investing", "Advanced Budgeting", "Financial Planning"],
            resourceURL: nil,
            interactiveElements: [
                InteractiveElement(type: "calculator", data: ["type": "investment_planning"]),
                InteractiveElement(type: "simulation", data: ["type": "financial_scenarios"])
            ]
        )
    }
    
    private func getAdvancedContent() -> LearningContent {
        return LearningContent(
            id: UUID(),
            title: "Advanced Financial Strategies",
            description: "Master advanced financial strategies including tax optimization, estate planning, and sophisticated investment strategies.",
            duration: 45 * 60,
            difficulty: .advanced,
            contentType: .interactive,
            topics: ["Tax Optimization", "Estate Planning", "Advanced Investing"],
            resourceURL: nil,
            interactiveElements: [
                InteractiveElement(type: "calculator", data: ["type": "tax_optimization"]),
                InteractiveElement(type: "planner", data: ["type": "estate_planning"])
            ]
        )
    }
    
    private func getLowIncomeContent() -> LearningContent {
        return LearningContent(
            id: UUID(),
            title: "Financial Management on a Low Income",
            description: "Learn how to make the most of your money when income is limited. Discover strategies for stretching your budget and building wealth over time.",
            duration: 25 * 60,
            difficulty: .beginner,
            contentType: .interactive,
            topics: ["Budget Stretching", "Low-Cost Investing", "Wealth Building"],
            resourceURL: nil,
            interactiveElements: [
                InteractiveElement(type: "calculator", data: ["type": "low_income_budget"]),
                InteractiveElement(type: "resource", data: ["type": "free_resources"])
            ]
        )
    }
    
    private func getMiddleIncomeContent() -> LearningContent {
        return LearningContent(
            id: UUID(),
            title: "Middle-Income Financial Strategies",
            description: "Optimize your financial situation with middle-income strategies. Learn about tax-advantaged accounts, investment options, and wealth-building techniques.",
            duration: 30 * 60,
            difficulty: .intermediate,
            contentType: .interactive,
            topics: ["Tax-Advantaged Accounts", "Investment Options", "Wealth Building"],
            resourceURL: nil,
            interactiveElements: [
                InteractiveElement(type: "calculator", data: ["type": "middle_income_planning"]),
                InteractiveElement(type: "planner", data: ["type": "wealth_building"])
            ]
        )
    }
    
    private func getHighIncomeContent() -> LearningContent {
        return LearningContent(
            id: UUID(),
            title: "High-Income Financial Optimization",
            description: "Maximize your financial potential with high-income strategies. Learn about advanced tax planning, sophisticated investments, and wealth preservation.",
            duration: 40 * 60,
            difficulty: .advanced,
            contentType: .interactive,
            topics: ["Advanced Tax Planning", "Sophisticated Investments", "Wealth Preservation"],
            resourceURL: nil,
            interactiveElements: [
                InteractiveElement(type: "calculator", data: ["type": "high_income_optimization"]),
                InteractiveElement(type: "planner", data: ["type": "wealth_preservation"])
            ]
        )
    }
}

// MARK: - Content Template
struct ContentTemplate {
    let title: String
    let description: String
    let topics: [String]
    let interactiveElements: [InteractiveElement]
}

