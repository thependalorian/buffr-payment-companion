import SwiftUI
import Foundation

// MARK: - Main Financial Literacy Calendar View
struct FinancialLiteracyCalendarView: View {
    @StateObject private var viewModel: FinancialLiteracyCalendarViewModel
    @State private var selectedDate = Date()
    @State private var showingEventDetail = false
    @State private var selectedEvent: CalendarEvent?
    
    init(userProfile: UserProfile) {
        self._viewModel = StateObject(wrappedValue: FinancialLiteracyCalendarViewModel(userProfile: userProfile))
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header with progress summary
                ProgressHeaderView(progress: viewModel.userProgress)
                    .padding(.horizontal)
                    .padding(.top, 8)
                
                // Calendar picker
                DatePicker("Select Date", selection: $selectedDate, displayedComponents: .date)
                    .datePickerStyle(CompactDatePickerStyle())
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                
                // Main content
                ScrollView {
                    LazyVStack(spacing: 16) {
                        // Today's events
                        if !viewModel.todaysEvents.isEmpty {
                            Section(header: SectionHeaderView(title: "Today's Learning", icon: "calendar.badge.clock")) {
                                ForEach(viewModel.todaysEvents) { event in
                                    CalendarEventCard(
                                        event: event,
                                        onTap: {
                                            selectedEvent = event
                                            showingEventDetail = true
                                        },
                                        onComplete: {
                                            viewModel.completeEvent(event)
                                        }
                                    )
                                }
                            }
                        }
                        
                        // Upcoming events
                        if !viewModel.upcomingEvents.isEmpty {
                            Section(header: SectionHeaderView(title: "Upcoming Events", icon: "calendar.badge.plus")) {
                                ForEach(viewModel.upcomingEvents.prefix(5)) { event in
                                    CalendarEventCard(
                                        event: event,
                                        onTap: {
                                            selectedEvent = event
                                            showingEventDetail = true
                                        },
                                        onComplete: {
                                            viewModel.completeEvent(event)
                                        }
                                    )
                                }
                            }
                        }
                        
                        // Recommended content
                        if !viewModel.recommendedContent.isEmpty {
                            Section(header: SectionHeaderView(title: "Recommended for You", icon: "star.fill")) {
                                ForEach(viewModel.recommendedContent.prefix(3)) { content in
                                    ContentCard(content: content)
                                }
                            }
                        }
                        
                        // Progress insights
                        ProgressInsightsView(progress: viewModel.userProgress)
                    }
                    .padding(.horizontal)
                }
            }
            .navigationTitle("Financial Learning")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        viewModel.refreshCalendar()
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        // Show settings or profile
                    }) {
                        Image(systemName: "person.circle")
                    }
                }
            }
        }
        .sheet(isPresented: $showingEventDetail) {
            if let event = selectedEvent {
                EventDetailView(event: event, onComplete: {
                    viewModel.completeEvent(event)
                    showingEventDetail = false
                })
            }
        }
        .onAppear {
            viewModel.loadCalendarEvents()
        }
    }
}

// MARK: - Progress Header View
struct ProgressHeaderView: View {
    let progress: UserProgress
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Learning Progress")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("Level \(progress.level) • \(progress.points) points")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Progress circle
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.3), lineWidth: 8)
                        .frame(width: 60, height: 60)
                    
                    Circle()
                        .trim(from: 0, to: progress.completionRate)
                        .stroke(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 60, height: 60)
                        .rotationEffect(.degrees(-90))
                    
                    Text("\(Int(progress.completionRate * 100))%")
                        .font(.caption)
                        .fontWeight(.semibold)
                }
            }
            
            // Streak and badges
            HStack(spacing: 20) {
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                    Text("\(progress.streak) day streak")
                        .font(.caption)
                        .fontWeight(.medium)
                }
                
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                    Text("\(progress.badges.count) badges")
                        .font(.caption)
                        .fontWeight(.medium)
                }
                
                Spacer()
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        )
    }
}

// MARK: - Section Header View
struct SectionHeaderView: View {
    let title: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .font(.title3)
            
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
            
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Calendar Event Card
struct CalendarEventCard: View {
    let event: CalendarEvent
    let onTap: () -> Void
    let onComplete: () -> Void
    
    @State private var isCompleted = false
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(event.title)
                            .font(.headline)
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.leading)
                        
                        Text(event.type.rawValue)
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.blue)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(8)
                    }
                    
                    Spacer()
                    
                    // Event type indicator
                    Circle()
                        .fill(colorForEventType(event.type))
                        .frame(width: 12, height: 12)
                }
                
                Text(event.content.description)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .foregroundColor(.secondary)
                        Text("\(Int(event.duration / 60)) min")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .foregroundColor(.secondary)
                        Text(formattedDate(event.scheduledDate))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Topics
                if !event.content.topics.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(event.content.topics, id: \.self) { topic in
                                Text(topic)
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.gray.opacity(0.1))
                                    .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal, 1)
                    }
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .overlay(
            // Complete button
            VStack {
                HStack {
                    Spacer()
                    Button(action: {
                        isCompleted.toggle()
                        onComplete()
                    }) {
                        Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(isCompleted ? .green : .gray)
                            .font(.title2)
                    }
                    .padding(.top, 8)
                    .padding(.trailing, 8)
                }
                Spacer()
            }
        )
    }
    
    private func colorForEventType(_ type: CalendarEventType) -> Color {
        switch type {
        case .dailyMicroLearning: return .blue
        case .weeklyDeepDive: return .green
        case .monthlyStrategic: return .orange
        case .quarterlyReview: return .purple
        case .seasonalEvent: return .red
        case .behavioralTrigger: return .yellow
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        if Calendar.current.isDateInToday(date) {
            return "Today"
        } else if Calendar.current.isDateInTomorrow(date) {
            return "Tomorrow"
        } else {
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
    }
}

// MARK: - Content Card
struct ContentCard: View {
    let content: LearningContent
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(content.title)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("\(Int(content.duration / 60)) min read")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Difficulty indicator
                Text(content.difficulty.rawValue.capitalized)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(difficultyColor(content.difficulty))
                    .cornerRadius(8)
            }
            
            Text(content.description)
                .font(.body)
                .foregroundColor(.secondary)
                .lineLimit(3)
            
            // Topics
            if !content.topics.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(content.topics, id: \.self) { topic in
                            Text(topic)
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.1))
                                .foregroundColor(.blue)
                                .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal, 1)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        )
    }
    
    private func difficultyColor(_ difficulty: FinancialExperience) -> Color {
        switch difficulty {
        case .beginner: return .green
        case .intermediate: return .orange
        case .advanced: return .red
        }
    }
}

// MARK: - Progress Insights View
struct ProgressInsightsView: View {
    let progress: UserProgress
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your Learning Insights")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                InsightCard(
                    title: "Completion Rate",
                    value: "\(Int(progress.completionRate * 100))%",
                    icon: "chart.pie.fill",
                    color: .blue
                )
                
                InsightCard(
                    title: "Current Streak",
                    value: "\(progress.streak) days",
                    icon: "flame.fill",
                    color: .orange
                )
                
                InsightCard(
                    title: "Total Points",
                    value: "\(progress.points)",
                    icon: "star.fill",
                    color: .yellow
                )
                
                InsightCard(
                    title: "Level",
                    value: "\(progress.level)",
                    icon: "trophy.fill",
                    color: .purple
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        )
    }
}

// MARK: - Insight Card
struct InsightCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
        )
    }
}

// MARK: - Event Detail View
struct EventDetailView: View {
    let event: CalendarEvent
    let onComplete: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var isCompleted = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 12) {
                        Text(event.title)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        HStack {
                            Text(event.type.rawValue)
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.blue)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(8)
                            
                            Spacer()
                            
                            Text("\(Int(event.duration / 60)) min")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    // Description
                    Text(event.content.description)
                        .font(.body)
                        .foregroundColor(.primary)
                    
                    // Topics
                    if !event.content.topics.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Topics Covered")
                                .font(.headline)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 8) {
                                ForEach(event.content.topics, id: \.self) { topic in
                                    Text(topic)
                                        .font(.caption)
                                        .fontWeight(.medium)
                                        .foregroundColor(.blue)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(Color.blue.opacity(0.1))
                                        .cornerRadius(12)
                                }
                            }
                        }
                    }
                    
                    // Learning objectives
                    if !event.content.learningObjectives.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Learning Objectives")
                                .font(.headline)
                            
                            ForEach(event.content.learningObjectives, id: \.self) { objective in
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                        .font(.caption)
                                    
                                    Text(objective)
                                        .font(.body)
                                        .foregroundColor(.primary)
                                }
                            }
                        }
                    }
                    
                    // Resources
                    if !event.content.resources.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Resources")
                                .font(.headline)
                            
                            ForEach(event.content.resources, id: \.self) { resource in
                                HStack(spacing: 8) {
                                    Image(systemName: "doc.text")
                                        .foregroundColor(.blue)
                                    
                                    Text(resource)
                                        .font(.body)
                                        .foregroundColor(.primary)
                                }
                            }
                        }
                    }
                    
                    Spacer(minLength: 100)
                }
                .padding()
            }
            .navigationTitle("Learning Event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        isCompleted.toggle()
                        onComplete()
                    }) {
                        HStack {
                            Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                            Text(isCompleted ? "Completed" : "Mark Complete")
                        }
                    }
                    .foregroundColor(isCompleted ? .green : .blue)
                }
            }
        }
    }
}

// MARK: - View Model
class FinancialLiteracyCalendarViewModel: ObservableObject {
    @Published var todaysEvents: [CalendarEvent] = []
    @Published var upcomingEvents: [CalendarEvent] = []
    @Published var recommendedContent: [LearningContent] = []
    @Published var userProgress: UserProgress = UserProgress()
    
    private let userProfile: UserProfile
    private let calendarGenerator: FinancialCalendarGenerator
    private let contentRepository: BuffrContentRepository
    
    init(userProfile: UserProfile) {
        self.userProfile = userProfile
        self.contentRepository = BuffrContentRepository()
        self.calendarGenerator = FinancialCalendarGenerator(
            contentRepository: contentRepository,
            userProfile: userProfile
        )
    }
    
    func loadCalendarEvents() {
        let dateRange = Date()...Calendar.current.date(byAdding: .month, value: 1, to: Date())!
        let allEvents = calendarGenerator.generateCalendar(for: dateRange)
        
        let today = Date()
        todaysEvents = allEvents.filter { Calendar.current.isDateInToday($0.scheduledDate) }
        upcomingEvents = allEvents.filter { $0.scheduledDate > today && !Calendar.current.isDateInToday($0.scheduledDate) }
        
        loadRecommendedContent()
        updateUserProgress()
    }
    
    func completeEvent(_ event: CalendarEvent) {
        // Mark event as completed
        userProgress.completedEvents += 1
        userProgress.points += event.points
        userProgress.streak += 1
        
        // Update level based on points
        userProgress.level = (userProgress.points / 100) + 1
        
        updateUserProgress()
    }
    
    func refreshCalendar() {
        loadCalendarEvents()
    }
    
    private func loadRecommendedContent() {
        // Generate recommended content based on user profile and progress
        recommendedContent = contentRepository.getRecommendedContent(for: userProfile, progress: userProgress)
    }
    
    private func updateUserProgress() {
        let totalEvents = todaysEvents.count + upcomingEvents.count
        userProgress.completionRate = totalEvents > 0 ? Double(userProgress.completedEvents) / Double(totalEvents) : 0.0
    }
}

// MARK: - Preview
struct FinancialLiteracyCalendarView_Previews: PreviewProvider {
    static var previews: some View {
        FinancialLiteracyCalendarView(userProfile: UserProfile())
    }
}
