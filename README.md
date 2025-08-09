# IDShard

A Web3 identity solution where each user's verified ID token is securely stored in their Web3 wallet, enabling on-chain identity checks without exposing personal data. Built on Stacks blockchain for immutable, privacy-preserving identity proofs.

## Overview

IDShard provides a decentralized, privacy-first identity verification system that empowers Web3 platforms to verify users without exposing personal information. Users store verified identity credentials as non-transferable, privacy-preserving tokens in their wallets, enabling regulatory compliance for DeFi and Web3 services through verifiable credentials.

## Key Features

- **Decentralized Identity Tokens**: Non-transferable (soulbound) tokens containing zero-knowledge proofs of verification
- **Privacy-Preserving Verification**: Multi-method verification with personal data never stored on-chain
- **Selective Disclosure**: Users can selectively reveal certain attributes (e.g., "Over 18")
- **On-Chain Access Control**: Smart contracts check for valid IDShard tokens before allowing interactions
- **Interoperability**: Uses W3C DID and Verifiable Credentials standards
- **Developer APIs & SDKs**: Easy integration into Web3 apps via REST, GraphQL, and smart contract SDKs

## Technology Stack

- **Blockchain**: Stacks blockchain with Clarity smart contracts
- **Backend**: Node.js + TypeScript (NestJS microservices)
- **Frontend**: React.js + Next.js + TailwindCSS
- **Identity Standards**: W3C DID, Verifiable Credentials
- **Privacy Layer**: Zero-Knowledge Proof frameworks (zk-SNARKs, Halo2)
- **Storage**: IPFS, Filecoin for off-chain encrypted data
- **Wallet Integration**: Web3Modal, Stacks Wallet SDK
- **DevOps**: Docker, Kubernetes, GitHub Actions

## Project Structure

```
IDshard/
├── apps/                    # Application services
│   ├── web/                # Frontend web application
│   ├── api/                # Backend API services
│   └── verification/       # Identity verification service
├── packages/               # Shared packages
│   ├── contracts/          # Clarity smart contracts
│   ├── sdk/               # Developer SDK
│   ├── types/             # Shared TypeScript types
│   └── utils/             # Shared utilities
├── infrastructure/         # DevOps and deployment
│   ├── docker/            # Docker configurations
│   ├── k8s/               # Kubernetes manifests
│   └── terraform/         # Infrastructure as code
├── docs/                  # Documentation
└── tools/                 # Development tools and scripts
```

## Development Environment Setup

### Prerequisites

- Node.js (v18 or higher)
- npm or yarn
- Docker and Docker Compose
- Stacks CLI
- Git

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd IDshard

# Install dependencies
npm install

# Set up environment variables
cp .env.example .env
# Edit .env with your configuration

# Start development services
npm run dev
```

### Environment Configuration

1. Copy `.env.example` to `.env`
2. Configure the following variables:
   - Database connection strings
   - Stacks network configuration
   - Verification service API keys
   - Encryption keys and secrets

## Testing

```bash
# Run all tests
npm test

# Run unit tests
npm run test:unit

# Run integration tests
npm run test:integration

# Run smart contract tests
npm run test:contracts

# Generate test coverage
npm run test:coverage
```

## Deployment

### Development
```bash
npm run deploy:dev
```

### Staging
```bash
npm run deploy:staging
```

### Production
```bash
npm run deploy:prod
```

## Documentation

Detailed documentation is available in the `/docs` directory:

- [Architecture Overview](docs/architecture.md)
- [API Documentation](docs/api.md)
- [Smart Contract Documentation](docs/contracts.md)
- [SDK Documentation](docs/sdk.md)
- [Deployment Guide](docs/deployment.md)

For the complete product requirements and specifications, refer to the Product Requirements Document (PRD).

## Contributing

Please read our contributing guidelines and code of conduct before submitting pull requests.

## Security

For security concerns, please email security@idshard.com instead of opening a public issue.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For questions and support, please visit our documentation or contact the development team.