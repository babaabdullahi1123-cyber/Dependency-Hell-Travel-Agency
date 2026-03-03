# Dependency Hell Travel Agency

A satirical smart contract system that curates circular dependency loops as exotic vacation destinations and manages package versioning chaos on the Stacks blockchain.

## Overview

The Dependency Hell Travel Agency is a humorous yet functional demonstration of smart contract capabilities, themed around the developer pain points of dependency management. The system provides two core contracts that manage "vacation packages" in dependency hell and archaeological expeditions into ancient package versions.

## Contracts

### 1. package-version-roulette

This contract implements a random package version selection system that intentionally picks incompatible versions for entertainment purposes. It simulates the chaos developers face when dealing with version conflicts.

**Key Features:**
- Random version selection mechanism
- Incompatibility tracking and scoring
- User participation in version roulette games
- Reward system for finding the most incompatible combinations
- Version history tracking

**Core Functions:**
- `spin-roulette`: Initiates a new version selection round
- `submit-incompatibility`: Records version conflicts
- `claim-chaos-reward`: Distributes rewards to participants
- `get-incompatibility-score`: Retrieves conflict metrics

### 2. transitive-dependency-archaeologist

This contract manages the discovery and cataloging of packages with dependencies on libraries older than the internet itself. It's a playful take on legacy dependency management.

**Key Features:**
- Dependency age tracking system
- Archaeological expedition management
- Artifact (old package) discovery and cataloging
- Reputation system for archaeologists
- Historical dependency graph

**Core Functions:**
- `start-expedition`: Begins a new dependency excavation
- `discover-artifact`: Registers ancient package findings
- `carbon-date-dependency`: Estimates dependency age
- `claim-archaeologist-badge`: Awards achievement tokens

## Technical Architecture

### Data Structures

Both contracts utilize Clarity's native data structures:
- **Maps**: For storing user data, package information, and expedition records
- **Variables**: For tracking global state like total discoveries and active expeditions
- **Constants**: For defining system parameters and error codes

### Security Considerations

- Input validation on all public functions
- Authorization checks for sensitive operations
- Safe arithmetic operations to prevent overflow
- Access control for administrative functions

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js v16+ (for testing)
- Git for version control

### Installation

```bash
# Clone the repository
git clone https://github.com/babaabdullahi1123-cyber/Dependency-Hell-Travel-Agency.git
cd Dependency-Hell-Travel-Agency

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Deploy to testnet
clarinet deploy --testnet
```

## Contract Testing

Each contract includes comprehensive test coverage:

```bash
# Run all tests
npm test

# Run specific contract tests
npm test -- package-version-roulette
npm test -- transitive-dependency-archaeologist
```

## Usage Examples

### Package Version Roulette

```clarity
;; Spin the roulette
(contract-call? .package-version-roulette spin-roulette u100)

;; Submit an incompatibility finding
(contract-call? .package-version-roulette submit-incompatibility 
  "react" "18.0.0" "react-dom" "17.0.0" u95)
```

### Transitive Dependency Archaeologist

```clarity
;; Start an expedition
(contract-call? .transitive-dependency-archaeologist start-expedition 
  "Ancient jQuery Quest")

;; Discover an artifact
(contract-call? .transitive-dependency-archaeologist discover-artifact 
  "jquery" "1.0" u2006)
```

## Deployment

The contracts are configured for deployment on:
- **Devnet**: Local development environment
- **Testnet**: Stacks testnet for testing
- **Mainnet**: Production deployment (configured but requires manual trigger)

Configuration files are located in the `settings/` directory.

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes with clear messages
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is open source and available under the MIT License.

## Acknowledgments

- Inspired by every developer who has ever faced dependency hell
- Built with Clarity and Clarinet
- Powered by the Stacks blockchain

## Contact

- GitHub: [@babaabdullahi1123-cyber](https://github.com/babaabdullahi1123-cyber)
- Project Link: [https://github.com/babaabdullahi1123-cyber/Dependency-Hell-Travel-Agency](https://github.com/babaabdullahi1123-cyber/Dependency-Hell-Travel-Agency)

---

*Remember: In dependency hell, no one can hear you scream... except your CI/CD pipeline.*
