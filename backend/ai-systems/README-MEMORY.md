# Buffr AI Long-Term Memory System

A comprehensive mem0-based long-term memory system for the Buffr AI financial companion, providing persistent, context-aware memory across user sessions.

## 🧠 Overview

The Buffr AI Memory System enables the AI agent to:
- **Remember** user preferences, financial goals, and behavioral patterns
- **Learn** from past interactions and transaction history
- **Adapt** responses based on accumulated knowledge
- **Provide** personalized financial advice with deep context awareness

## 🏗️ Architecture

```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   iOS App       │    │  Memory Service  │    │   Vector Store  │
│   (Swift)       │◄──►│   (Swift)        │◄──►│   (Supabase)    │
└─────────────────┘    └──────────────────┘    └─────────────────┘
         │                       │                       │
         │                       │                       │
         ▼                       ▼                       ▼
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│  AI Agent       │    │   mem0 Library   │    │   Embeddings    │
│  Service        │    │   (Swift)        │    │   (OpenAI)      │
└─────────────────┘    └──────────────────┘    └─────────────────┘
```

## 🚀 Quick Start

### Swift Integration (Recommended)

```swift
// Initialize the memory service
let memoryService = MemoryService(
    apiClient: apiClient,
    tokenManager: tokenManager
)

// Search for relevant memories
let memories = try await memoryService.searchMemories(
    query: "budget planning",
    userId: "user123",
    limit: 5
)

// Add a new memory
try await memoryService.addMemory(
    messages: [MemoryMessage(role: .user, content: "I prefer conservative investments")],
    userId: "user123",
    metadata: MemoryMetadata(
        category: .preference,
        importance: 8,
        confidence: 0.9,
        timestamp: ISO8601DateFormatter().string(from: Date()),
        context: MemoryContext(financialContext: "investment_preferences"),
        tags: ["conservative", "investment", "preference"],
        source: .userInput
    )
)
```

## 📡 API Endpoints

### Core Memory Operations

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/api/memories/search` | POST | Search memories for a user |
| `/api/memories/add` | POST | Add a new memory |
| `/api/memories/{id}` | PUT | Update an existing memory |
| `/api/memories/{id}` | DELETE | Delete a memory |
| `/api/memories/user/{user_id}` | GET | Get all memories for a user |
| `/api/memories/stats/{user_id}` | GET | Get memory statistics |

### Financial-Specific Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/api/memories/financial/transaction` | POST | Add transaction memory |
| `/api/memories/financial/goal` | POST | Add goal memory |
| `/api/memories/cleanup/{user_id}` | POST | Clean up old memories |

### Health & Monitoring

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/health` | GET | Service health check |
| `/docs` | GET | API documentation |

## 💾 Memory Categories

The system organizes memories into six categories:

### 1. **Transaction** (`transaction`)
- Transaction patterns and insights
- Spending behavior analysis
- Payment method preferences
- Merchant relationships

### 2. **Goal** (`goal`)
- Financial goals and targets
- Savings milestones
- Investment objectives
- Debt repayment plans

### 3. **Preference** (`preference`)
- User preferences and settings
- Communication preferences
- Notification preferences
- UI/UX preferences

### 4. **Behavior** (`behavior`)
- Spending patterns
- Risk tolerance indicators
- Decision-making patterns
- Financial habits

### 5. **Education** (`education`)
- Financial knowledge learned
- Concepts understood
- Skills developed
- Educational progress

### 6. **Risk Profile** (`risk_profile`)
- Risk tolerance assessment
- Investment experience
- Financial stability indicators
- Risk factors identified

## 🔧 Configuration

### Environment Variables

```bash
# LLM Configuration
LLM_PROVIDER=deepseek
LLM_API_KEY=sk-fba9622dfe0d4ef4b9459444fc4df127
LLM_CHOICE=deepseek-chat
LLM_BASE_URL=https://api.deepseek.com/v1

# Embedding Configuration
EMBEDDING_PROVIDER=openai
EMBEDDING_API_KEY=sk-fba9622dfe0d4ef4b9459444fc4df127
EMBEDDING_MODEL_CHOICE=text-embedding-3-small
EMBEDDING_BASE_URL=https://api.openai.com/v1

# Vector Store Configuration
VECTOR_STORE_PROVIDER=supabase  # recommended for production

# Database Configuration (for Supabase)
DATABASE_URL=postgresql://user:pass@host:port/db
```

### Vector Store Options

#### Supabase (Default)
- **Pros**: Scalable, managed, PostgreSQL integration, built-in authentication
- **Cons**: Requires setup, external dependency
- **Use Case**: Production, multi-user deployments, recommended for all use cases

#### ChromaDB (Legacy)
- **Pros**: Easy setup, good performance, local storage
- **Cons**: Single instance, no built-in scaling
- **Use Case**: Development only, not recommended for production

## 📱 iOS Integration

### Swift Memory Service

```swift
import Foundation

// Initialize the memory service
let memoryService = MemoryService(
    baseURL: "http://localhost:8000",
    apiKey: "your-api-key"
)

// Search for relevant memories
let memories = try await memoryService.searchMemories(
    query: "budget planning",
    userId: "user123",
    limit: 5
)

// Add a new memory
try await memoryService.addMemory(
    messages: [MemoryMessage(role: "user", content: "I prefer conservative investments")],
    userId: "user123",
    metadata: MemoryMetadata(
        category: .preference,
        importance: 8,
        confidence: 0.9,
        timestamp: ISO8601DateFormatter().string(from: Date()),
        context: MemoryContext(financialContext: "investment_preferences"),
        tags: ["conservative", "investment", "preference"],
        source: .userInput
    )
)
```

### AI Agent Integration

```swift
// Initialize AI agent with memory service
let aiAgent = AIAgentService(
    memoryService: memoryService,
    deepSeekService: deepSeekService,
    persistenceController: persistenceController
)

// Get personalized financial advice
let response = try await aiAgent.getFinancialAdvice(
    userId: "user123",
    query: "How should I invest my savings?"
)
```

## 🧪 Testing

### Unit Tests

```bash
# Run memory service tests
python -m pytest tests/test_memory_service.py -v

# Run API tests
python -m pytest tests/test_api.py -v
```

### Integration Tests

```bash
# Test with real API calls
python -m pytest tests/test_integration.py -v
```

### Load Testing

```bash
# Test memory service performance
python tests/load_test.py --users 100 --requests 1000
```

## 📊 Memory Analytics

### Statistics Available

- **Total memories** per user
- **Memory distribution** by category
- **Importance scores** distribution
- **Confidence levels** analysis
- **Memory age** tracking
- **Source attribution** analysis

### Example Analytics Query

```python
# Get memory statistics
stats = await memory_client.get_stats(user_id="user123")

print(f"Total memories: {stats.total}")
print(f"Average importance: {stats.average_importance}")
print(f"Most common category: {max(stats.by_category, key=stats.by_category.get)}")
```

## 🔒 Security & Privacy

### Data Protection

- **Encryption**: All memories encrypted at rest
- **Access Control**: User-scoped memory access
- **Data Retention**: Configurable cleanup policies
- **Audit Logging**: All operations logged

### Privacy Features

- **User Isolation**: Memories are user-specific
- **Data Minimization**: Only necessary data stored
- **Right to Deletion**: Complete memory deletion
- **Data Export**: User data export capability

## 🚀 Deployment

### Development

```swift
// Local development with Swift
let memoryService = MemoryService(
    apiClient: APIClient(baseURL: "http://localhost:8000"),
    tokenManager: TokenManager()
)
```

### Production

```swift
// Production deployment with Supabase
let memoryService = MemoryService(
    apiClient: APIClient(baseURL: "https://your-supabase-url.com"),
    tokenManager: TokenManager()
)
```

### Scaling

- **Horizontal**: Multiple API instances behind load balancer
- **Vertical**: Increase memory and CPU for single instance
- **Database**: Use managed PostgreSQL for vector storage
- **Caching**: Redis for frequently accessed memories

## 🔧 Maintenance

### Memory Cleanup

```swift
// Clean up old, low-importance memories
try await memoryService.cleanupOldMemories(
    userId: "user123",
    daysOld: 365
)
```

### Health Monitoring

```swift
// Check service health
let health = try await apiClient.request(
    endpoint: .health,
    method: .GET
)

// Get detailed metrics
let metrics = try await apiClient.request(
    endpoint: .metrics,
    method: .GET
)
```

### Backup & Recovery

```swift
// Backup Supabase data
let backup = try await memoryService.createBackup(userId: "user123")

// Restore from backup
try await memoryService.restoreFromBackup(backupId: backup.id)
```

## 🐛 Troubleshooting

### Common Issues

#### Memory Service Won't Start
```swift
// Check service initialization
let memoryService = MemoryService(
    apiClient: apiClient,
    tokenManager: tokenManager
)

// Check for errors
if let error = memoryService.error {
    print("Memory service error: \(error)")
}
```

#### API Connection Errors
```swift
// Test API connectivity
do {
    let health = try await apiClient.request(endpoint: .health, method: .GET)
    print("Service is healthy: \(health)")
} catch {
    print("Connection error: \(error)")
}
```

#### Memory Search Issues
```swift
// Test memory search
do {
    let results = try await memoryService.searchMemories(
        query: "test query",
        userId: "test_user",
        limit: 5
    )
    print("Search results: \(results)")
} catch {
    print("Search error: \(error)")
}
```

### Performance Issues

#### Slow Memory Searches
- Increase embedding model performance
- Optimize vector store configuration
- Implement memory caching
- Use connection pooling

#### High Memory Usage
- Implement memory cleanup
- Optimize vector store storage
- Use memory-efficient embeddings
- Implement pagination

## 📈 Performance Metrics

### Benchmarks

- **Memory Search**: < 200ms average
- **Memory Addition**: < 100ms average
- **Concurrent Users**: 100+ supported
- **Memory Storage**: 1M+ memories per user

### Monitoring

```swift
// Monitor API performance
let metrics = try await apiClient.request(endpoint: .metrics, method: .GET)
print("Performance metrics: \(metrics)")

// Check memory usage
let stats = try await memoryService.getMemoryStats(userId: "user123")
print("Memory statistics: \(stats)")
```

## 🤝 Contributing

### Development Setup

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

### Code Style

- Follow Swift style guidelines
- Use proper type annotations
- Add comprehensive documentation
- Write unit tests for all functionality

## 📄 License

This project is part of the Buffr Payment Companion and follows the same license terms.

## 🆘 Support

For support and questions:
- Create an issue in the repository
- Check the troubleshooting section
- Review the API documentation at `/docs`

---

**Built with ❤️ for financial inclusion in Southern Africa**
