A decentralized construction project management system built on Stacks blockchain using Clarity smart contracts. BuildChain enables transparent tracking of construction projects, supply deliveries, progress milestones, and comprehensive auditing capabilities.

## Overview

BuildChain provides a blockchain-based solution for managing construction projects with immutable records of:
- Project registration and lifecycle management
- Material supply deliveries and verification
- Construction progress milestones
- Project completion and auditing
- Contractor and supplier accountability

## Features

### Project Management
- Register new construction projects with detailed metadata
- Track project status (pending, active, completed, cancelled)
- Assign project managers and contractors
- Set project budgets and timelines

### Supply Chain Tracking
- Record material deliveries with timestamps
- Track supplier information and delivery verification
- Monitor supply costs against project budget
- Maintain immutable delivery history

### Progress Auditing
- Create milestone checkpoints with completion percentages
- Submit progress reports with descriptions
- Verify milestone completion by authorized parties
- Generate comprehensive audit trails

### Access Control
- Role-based permissions (owner, manager, contractor)
- Project-specific authorization
- Secure verification mechanisms

## Smart Contract Architecture

### Core Data Structures

**Projects**
- Unique project ID
- Owner and manager addresses
- Project name and location
- Budget and timeline
- Current status and completion percentage

**Supply Deliveries**
- Delivery ID linked to project
- Supplier information
- Material type and quantity
- Cost and verification status
- Timestamp

**Progress Milestones**
- Milestone ID and project reference
- Completion percentage
- Description and evidence
- Verification status
- Timestamp

## Usage

### Initialize a Project
```clarity
(contract-call? .buildchain-tracker create-project 
    "Downtown Office Tower" 
    "123 Main Street" 
    u50000000 
    u180)
```

### Record Supply Delivery
```clarity
(contract-call? .buildchain-tracker record-supply 
    u1 
    'ST1SUPPLIER123 
    "Concrete Mix" 
    u5000 
    u250000)
```

### Submit Progress Milestone
```clarity
(contract-call? .buildchain-tracker submit-milestone 
    u1 
    u25 
    "Foundation completed and inspected")
```

### Complete Project
```clarity
(contract-call? .buildchain-tracker complete-project u1)
```

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity and Stacks blockchain

### Installation
```bash
clarinet integrate
```

### Testing
```bash
clarinet check
clarinet test
```

## Project Structure
```
buildchain/
├── contracts/
│   └── buildchain-tracker.clar
├── tests/
│   └── buildchain-tracker.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
└── README.md
```

## Security Considerations

- All state-changing functions include proper authorization checks
- Project data is immutable once recorded
- Only authorized roles can update project status
- Supply and milestone records are permanent and auditable

## Future Enhancements

- Multi-signature approval for large expenditures
- Integration with external IoT sensors for automated progress tracking
- Payment escrow functionality
- Dispute resolution mechanisms
- Sub-contractor management

## License

MIT License

## Contributing

Contributions are welcome! Please submit pull requests or open issues for suggestions.

## Contact

For questions or support, please open an issue in the repository.
