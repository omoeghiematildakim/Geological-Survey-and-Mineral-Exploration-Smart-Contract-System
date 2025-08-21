# Geological Survey and Mineral Exploration Smart Contract System

A comprehensive blockchain-based system for managing geological surveys, mineral exploration data, drilling permits, and environmental compliance using Clarity smart contracts.

## System Overview

This system provides a decentralized platform for:

- **Survey Data Management**: Secure collection and storage of geological mapping data
- **Drilling Permits**: Transparent permit application and approval process
- **Environmental Compliance**: Tracking and monitoring environmental impact assessments
- **Cost Allocation**: Transparent resource assessment and cost distribution
- **Data Sharing**: Secure sharing of geological data with authorized mining companies

## Smart Contracts

### 1. Survey Data Contract (`survey-data.clar`)
Manages geological survey data collection, storage, and access control.

**Key Features:**
- Survey registration and data storage
- Access control for sensitive geological data
- Survey status tracking and updates
- Data integrity verification

### 2. Drilling Permits Contract (`drilling-permits.clar`)
Handles drilling permit applications, approvals, and compliance tracking.

**Key Features:**
- Permit application submission
- Multi-stage approval workflow
- Compliance monitoring and reporting
- Permit status management

### 3. Environmental Compliance Contract (`environmental-compliance.clar`)
Tracks environmental impact assessments and mitigation measures.

**Key Features:**
- Environmental impact assessment registration
- Mitigation plan tracking
- Compliance status monitoring
- Environmental data reporting

### 4. Cost Allocation Contract (`cost-allocation.clar`)
Manages transparent cost distribution and resource assessment.

**Key Features:**
- Cost tracking and allocation
- Resource valuation
- Payment processing
- Financial transparency

### 5. Data Sharing Contract (`data-sharing.clar`)
Enables secure data sharing between authorized parties.

**Key Features:**
- Access permission management
- Data sharing agreements
- Audit trail for data access
- Revenue sharing for data providers

## Data Types

### Survey Data
- Survey ID
- Location coordinates
- Geological findings
- Survey date and duration
- Surveyor information
- Data classification level

### Drilling Permits
- Permit ID
- Location details
- Permit type and scope
- Application date
- Approval status
- Environmental requirements

### Environmental Assessments
- Assessment ID
- Impact level
- Mitigation measures
- Compliance status
- Monitoring requirements

## Access Control

The system implements role-based access control with the following roles:

- **Survey Administrators**: Full system access and management
- **Surveyors**: Can create and update survey data
- **Mining Companies**: Can access shared data and submit permit applications
- **Environmental Officers**: Can review and approve environmental assessments
- **Auditors**: Read-only access for compliance verification

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Basic understanding of Clarity smart contracts

### Installation
\`\`\`bash
npm install
clarinet check
\`\`\`

### Running Tests
\`\`\`bash
npm test
\`\`\`

### Deployment
\`\`\`bash
clarinet deploy
\`\`\`

## Security Considerations

- All sensitive data is encrypted before storage
- Multi-signature requirements for critical operations
- Regular security audits and compliance checks
- Immutable audit trails for all transactions

## Compliance

This system is designed to meet:
- Environmental protection regulations
- Mining industry standards
- Data privacy requirements
- Financial transparency mandates

## Contributing

Please read the PR-DETAILS.md file for contribution guidelines and development standards.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

