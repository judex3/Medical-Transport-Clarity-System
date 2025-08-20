# Medical Transport Clarity System

A comprehensive blockchain-based system for managing specialized medical transport operations using Clarity smart contracts.

## Overview

This system provides a decentralized platform for coordinating patient transport, managing crew certifications, tracking medical equipment, processing billing and insurance claims, and ensuring quality assurance in medical transport operations.

## Core Features

### 🚑 Transport Coordination
- Patient transport request management
- Real-time status tracking
- Emergency priority handling
- Route optimization and scheduling

### 👨‍⚕️ Crew Certification Management
- Medical certification tracking
- Training record maintenance
- Skill verification system
- Certification expiry monitoring

### 🏥 Equipment Management
- Medical equipment inventory
- Maintenance scheduling
- Availability tracking
- Equipment certification status

### 💰 Billing & Insurance
- Transparent billing processes
- Insurance claim automation
- Payment tracking
- Cost transparency

### 📊 Quality Assurance
- Patient outcome tracking
- Service quality metrics
- Incident reporting
- Performance analytics

## Smart Contracts

### 1. Transport Core (`transport-core.clar`)
Manages the core transport operations including patient requests, transport assignments, and status updates.

### 2. Crew Certification (`crew-certification.clar`)
Handles crew member certifications, training records, and qualification verification.

### 3. Equipment Management (`equipment-management.clar`)
Tracks medical equipment inventory, maintenance schedules, and availability status.

### 4. Billing Insurance (`billing-insurance.clar`)
Processes billing information, insurance claims, and payment tracking.

### 5. Quality Assurance (`quality-assurance.clar`)
Manages quality metrics, patient outcomes, and service performance tracking.

## Technology Stack

- **Smart Contracts**: Clarity (Stacks blockchain)
- **Testing**: Vitest
- **Frontend**: Next.js 14 with TypeScript
- **Styling**: Tailwind CSS
- **Development**: Clarinet CLI

## Getting Started

### Prerequisites
- Node.js 18+
- Clarinet CLI
- Git

### Installation

1. Clone the repository
   \`\`\`bash
   git clone <repository-url>
   cd medical-transport-clarity
   \`\`\`

2. Install dependencies
   \`\`\`bash
   npm install
   \`\`\`

3. Check contracts
   \`\`\`bash
   npm run clarinet:check
   \`\`\`

4. Run tests
   \`\`\`bash
   npm test
   \`\`\`

### Development

Start the development server:
\`\`\`bash
npm run dev
\`\`\`

Run Clarity tests:
\`\`\`bash
npm run clarinet:test
\`\`\`

Open Clarinet console:
\`\`\`bash
npm run clarinet:console
\`\`\`

## Contract Architecture

The system follows a modular architecture where each contract handles a specific domain:

- **Data Isolation**: Each contract manages its own data structures
- **Event-Driven**: Contracts emit events for cross-system communication
- **Access Control**: Role-based permissions for different user types
- **Upgradability**: Designed for future enhancements while maintaining data integrity

## Security Features

- Multi-signature requirements for critical operations
- Role-based access control
- Data encryption for sensitive patient information
- Audit trails for all transactions
- Emergency override capabilities

## Testing

The project includes comprehensive test coverage:

- Unit tests for individual contract functions
- Integration tests for cross-contract interactions
- End-to-end scenarios for complete workflows
- Performance and gas optimization tests

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions, please open an issue in the GitHub repository or contact the development team.
