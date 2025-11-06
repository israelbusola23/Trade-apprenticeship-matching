# Trade Apprenticeship Matching

## Overview

The Trade Apprenticeship Matching platform is a blockchain-based skilled trades system connecting apprentices with union contractors and tracking on-the-job training hours. This smart contract solution provides transparent management of apprenticeship programs with comprehensive skill milestone verification and certification tracking.

## Purpose

This platform addresses critical challenges in skilled trades training by:
- Matching apprentices with qualified union contractors
- Tracking on-the-job training hours accurately
- Verifying skill milestone achievements
- Managing trade certifications and licenses
- Coordinating apprenticeship placements
- Maintaining immutable training records

## Features

### Apprentice Matching
- Profile creation with skill levels and trade interests
- Automated matching with contractor needs
- Experience and certification verification
- Application and acceptance workflow
- Multi-trade support

### Training Hour Tracking
- Accurate on-the-job hour logging
- Milestone-based progression
- Supervisor verification
- Compliance with union requirements
- Automated hour accumulation

### Skill Verification
- Milestone tracking by trade level
- Competency assessments
- Supervisor sign-offs
- Certificate issuance
- Journeyman qualification

### Contractor Coordination
- Contractor registration with capacity
- Project-based placements
- Multi-apprentice management
- Performance tracking
- Union compliance verification

## Smart Contract Architecture

### Core Contract: `apprentice-matcher`

The main contract implements:
- **Apprentice Registration**: Create profiles with skills and goals
- **Contractor Management**: Register contractors and capacity
- **Matching Algorithm**: Connect apprentices with opportunities
- **Hour Tracking**: Log and verify training hours
- **Milestone Verification**: Track skill progression
- **Certification**: Issue completion certificates

### Data Structures

- **Apprentices Map**: Stores apprentice profiles and progress
- **Contractors Map**: Tracks contractor details and capacity
- **Placements Map**: Records apprenticeship assignments
- **Hours Map**: Logs training hour entries
- **Milestones Map**: Tracks skill achievement records

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js and npm (for testing)

### Installation

```bash
# Clone the repository
git clone https://github.com/israelbusola23/Trade-apprenticeship-matching.git

# Navigate to project directory
cd Trade-apprenticeship-matching

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

## Usage Examples

### Register Apprentice

```clarity
(contract-call? .apprentice-matcher register-apprentice
  {
    name: "John Doe",
    trade: "electrician",
    current-level: u1,
    total-hours: u0
  }
)
```

### Log Training Hours

```clarity
(contract-call? .apprentice-matcher log-hours
  {
    apprentice-id: u1,
    hours: u8,
    date: u1234567890,
    supervisor: tx-sender
  }
)
```

### Verify Milestone

```clarity
(contract-call? .apprentice-matcher verify-milestone
  {
    apprentice-id: u1,
    milestone-level: u2,
    skills-demonstrated: "conduit bending, panel installation"
  }
)
```

## Security Considerations

- Only authorized contractors can log hours
- Supervisor verification required for milestones
- Immutable training records
- Union compliance validation
- Certification authenticity

## Testing

```bash
npm test
```

## Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet
```

## License

MIT License

## Support

For issues or questions, please open an issue on GitHub.

## Roadmap

- [ ] Mobile app for hour logging
- [ ] Integration with union databases
- [ ] Automated certification generation
- [ ] Skill assessment modules
- [ ] Contractor rating system

## Acknowledgments

Built with Clarity smart contract language on the Stacks blockchain, supporting transparent skilled trades training.
