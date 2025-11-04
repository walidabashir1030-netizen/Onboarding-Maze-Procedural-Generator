# Onboarding-Maze-Procedural-Generator

A Clarity smart contract system designed to create infinite onboarding loops with missing permissions by design.

## Overview

This project implements a satirical yet functional blockchain-based system that simulates bureaucratic complexity in access management and documentation. It consists of two interconnected smart contracts that work together to create an intentionally convoluted onboarding experience.

## Description

**Onboarding-Maze-Procedural-Generator** creates infinite onboarding loops with missing permissions by design. The system demonstrates the complexities of permission management and documentation chaos through blockchain technology.

## Contracts

### 1. access-request-sisyphus

This contract manages access requests with an innovative approach to approval management. Key features include:

- **Auto-expiring Approvals**: Implements a time-based approval system where granted permissions automatically expire before they can be utilized
- **Request Tracking**: Maintains a comprehensive ledger of all access requests with timestamps
- **Approval Lifecycle**: Tracks the complete lifecycle from request submission to expiration
- **Admin Management**: Allows designated administrators to manage the approval process

**Core Functionality:**
- Submit access requests with user identification
- Process approvals with built-in expiration logic
- Query request status and approval validity
- Track approval history and expiration events

### 2. doc-portal-multiverse

This contract creates a multi-dimensional documentation portal system. Key features include:

- **Multiple Documentation Versions**: Spawns 7 conflicting setup guides simultaneously
- **Version Management**: Maintains distinct documentation versions with unique identifiers
- **Content Tracking**: Stores and retrieves documentation content across different versions
- **Conflict Resolution**: Intentionally maintains conflicting information for complexity demonstration

**Core Functionality:**
- Create and store multiple documentation versions
- Query specific documentation by version ID
- List all available documentation versions
- Track documentation creation timestamps

## Architecture

The system is built on the Stacks blockchain using Clarity smart contracts. Each contract operates independently while conceptually contributing to the overall onboarding maze experience.

### Design Principles

- **Immutability**: All records are permanently stored on-chain
- **Transparency**: Every action is publicly auditable
- **Decentralization**: No central authority controls the maze
- **Simplicity**: Clean, straightforward implementation without cross-contract dependencies

## Technical Stack

- **Language**: Clarity (Smart Contract Language)
- **Blockchain**: Stacks
- **Development Tool**: Clarinet
- **Testing Framework**: Vitest

## Installation

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet/getting-started) installed
- Node.js and npm (for testing)
- Git

### Setup

```bash
# Clone the repository
git clone https://github.com/walidabashir1030-netizen/Onboarding-Maze-Procedural-Generator.git

# Navigate to project directory
cd Onboarding-Maze-Procedural-Generator

# Install dependencies
npm install

# Check contracts
clarinet check
```

## Usage

### Running Tests

```bash
npm test
```

### Deploying Contracts

```bash
clarinet deploy
```

### Interacting with Contracts

Use Clarinet console to interact with the contracts:

```bash
clarinet console
```

## Smart Contract Functions

### access-request-sisyphus

- `submit-request`: Submit a new access request
- `approve-request`: Approve a pending request (admin only)
- `check-approval-status`: Verify if an approval is still valid
- `get-request-details`: Retrieve information about a specific request

### doc-portal-multiverse

- `create-documentation`: Add a new documentation version
- `get-documentation`: Retrieve specific documentation by version
- `list-all-versions`: Get all documentation version IDs
- `get-version-count`: Return total number of documentation versions

## Development

### Project Structure

```
Onboarding-Maze-Procedural-Generator/
├── contracts/
│   ├── access-request-sisyphus.clar
│   └── doc-portal-multiverse.clar
├── tests/
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

### Adding New Features

1. Create a new branch for your feature
2. Implement changes in the appropriate contract
3. Add corresponding tests
4. Run `clarinet check` to validate syntax
5. Submit a pull request

## Testing

All contracts include comprehensive test coverage. Tests are written using Vitest and validate:

- Function execution success
- Error handling
- State management
- Access control
- Edge cases

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to your branch
5. Open a Pull Request

## Security Considerations

This project is designed for educational and demonstrative purposes. While the contracts are functional, they intentionally implement anti-patterns for satirical effect. Do not use in production without thorough security review and modifications.

## License

MIT License - See LICENSE file for details

## Contact

- GitHub: [@walidabashir1030-netizen](https://github.com/walidabashir1030-netizen)
- Email: walidabashir1030@gmail.com

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem.

---

*Note: This project is a conceptual demonstration of bureaucratic complexity in digital systems. The "infinite loop" and "auto-expiring approvals" are intentional design choices for educational purposes.*
