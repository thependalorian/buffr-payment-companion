# Buffr AI Agent - TypeScript Implementation

## Overview

This is a TypeScript implementation of the Buffr AI Agent based on the Product Requirements Prompt (PRP). The agent is equipped with tools that can read data from the core banking system (Apache Fineract) and provide intelligent financial assistance to users in Namibia.

## Features

### 🤖 AI Agent Capabilities
- **Natural Language Processing**: Understands user queries in natural language
- **Context Awareness**: Maintains conversation context and user intent
- **Multi-Domain Expertise**: Handles transactions, loans, taxes, and financial advice
- **Namibian-Specific**: Tailored for Namibian financial regulations and practices

### 🛠️ Available Tools

#### 1. **getUserBalance**
- **Purpose**: Retrieve user account balances from Apache Fineract
- **Input**: User ID
- **Output**: Array of account balances with details
- **Use Case**: "What is my current balance?"

#### 2. **getTransactionHistory**
- **Purpose**: Get user transaction history from core banking system
- **Input**: User ID, optional limit
- **Output**: Array of recent transactions
- **Use Case**: "Show me my recent transactions"

#### 3. **calculateTax**
- **Purpose**: Calculate Namibian tax based on annual income
- **Input**: Annual income, tax year
- **Output**: Tax calculation with breakdown
- **Use Case**: "Calculate my tax for N$200,000 income"

#### 4. **sendMoney**
- **Purpose**: Send money from user account to another recipient
- **Input**: From user ID, recipient, amount, description
- **Output**: Transaction result with new balance
- **Use Case**: "Send N$500 to John for groceries"

#### 5. **applyForLoan**
- **Purpose**: Apply for a loan on behalf of the user
- **Input**: User ID, amount, purpose, term
- **Output**: Loan application result
- **Use Case**: "I want to apply for a N$10,000 loan"

#### 6. **getUserProfile**
- **Purpose**: Get user profile information from core banking system
- **Input**: User ID
- **Output**: User profile data
- **Use Case**: "What is my profile information?"

## Architecture

### Core Components

1. **BuffrAIAgent**: Main agent class that orchestrates conversations
2. **BuffrAgentTools**: Tool implementations that interface with Fineract
3. **FineractAPIClient**: HTTP client for Apache Fineract API
4. **Type Definitions**: Comprehensive TypeScript interfaces

### Integration Points

- **Apache Fineract**: Core banking system for account and transaction data
- **DeepSeek AI**: Language model for natural language understanding
- **Namibian Tax System**: Built-in tax calculation for 2025/26 tax year

## Installation

```bash
# Install dependencies
npm install

# Build the project
npm run build

# Run in development
npm run dev

# Run examples
npm run example
```

## Configuration

### Environment Variables

```bash
# Fineract Configuration
FINERACT_BASE_URL=https://fineract.buffr.com
FINERACT_API_KEY=your-fineract-api-key
FINERACT_TENANT_ID=default

# DeepSeek Configuration
DEEPSEEK_API_KEY=sk-fba9622dfe0d4ef4b9459444fc4df127
```

### Fineract Setup

The agent requires a properly configured Apache Fineract instance with:

- **Authentication**: HTTP Basic Auth with API key
- **Tenant Configuration**: Proper tenant ID setup
- **API Endpoints**: Standard Fineract REST API endpoints
- **Client Data**: User accounts and transaction history

## Usage Examples

### Basic Usage

```typescript
import { BuffrAIAgent } from './buffr-agent';

const agent = new BuffrAIAgent(fineractConfig, deepSeekAPIKey);

// Chat with the agent
const response = await agent.chat(
  'What is my current balance?',
  'user123'
);

console.log(response);
```

### Advanced Usage

```typescript
// Check balance
const balance = await agent.chat('Show me my account balance', 'user123');

// Calculate tax
const tax = await agent.chat('Calculate tax for N$200,000 income', 'user123');

// Send money
const transfer = await agent.chat('Send N$500 to John', 'user123');

// Apply for loan
const loan = await agent.chat('I need a N$10,000 loan for 12 months', 'user123');
```

## API Reference

### BuffrAIAgent

#### Constructor
```typescript
new BuffrAIAgent(fineractConfig: FineractConfig, deepSeekAPIKey: string)
```

#### Methods

##### `chat(userMessage: string, userId: string, context?: any): Promise<string>`
- **Description**: Main method to chat with the AI agent
- **Parameters**:
  - `userMessage`: User's natural language query
  - `userId`: Unique user identifier
  - `context`: Optional conversation context
- **Returns**: AI agent response as string

### FineractAPIClient

#### Methods

##### `getClient(clientId: string): Promise<any>`
- **Description**: Get client information from Fineract
- **Returns**: Client data object

##### `getSavingsAccounts(clientId: string): Promise<any>`
- **Description**: Get user's savings accounts
- **Returns**: Array of savings accounts

##### `getAccountBalance(accountId: string): Promise<any>`
- **Description**: Get account balance
- **Returns**: Account balance data

##### `getTransactions(accountId: string, limit?: number): Promise<any>`
- **Description**: Get account transactions
- **Returns**: Array of transactions

##### `createTransaction(accountId: string, transactionData: any): Promise<any>`
- **Description**: Create a new transaction
- **Returns**: Transaction result

## Error Handling

The agent includes comprehensive error handling:

- **Network Errors**: Graceful handling of API failures
- **Authentication Errors**: Proper error messages for auth issues
- **Data Validation**: Input validation and sanitization
- **Fallback Responses**: Mock data when APIs are unavailable

## Security Considerations

- **API Key Management**: Secure storage of API keys
- **Data Privacy**: No sensitive data logging
- **Input Validation**: All inputs are validated and sanitized
- **Rate Limiting**: Built-in rate limiting for API calls

## Testing

```bash
# Run tests
npm test

# Run with coverage
npm run test:coverage
```

## Deployment

### Production Build

```bash
# Build for production
npm run build

# Start production server
npm start
```

### Docker Deployment

```dockerfile
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY dist/ ./dist/
CMD ["npm", "start"]
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## License

MIT License - see LICENSE file for details

## Support

For support and questions:
- Email: support@buffr.com
- Documentation: https://docs.buffr.com
- Issues: GitHub Issues

---

**Note**: This implementation is based on the Buffr Payment Companion PRP and integrates with Apache Fineract for core banking functionality. The agent provides intelligent financial assistance while maintaining security and compliance with Namibian financial regulations.
