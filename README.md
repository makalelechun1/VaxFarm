
## Overview

VaxFarm enables livestock owners, veterinarians, and regulatory authorities to maintain comprehensive vaccination records for animals. The system ensures data integrity, prevents fraud, and facilitates compliance with health regulations.

## Features

### Core Functionality
- **Animal Registration**: Register livestock with unique identifiers
- **Vaccine Administration**: Record vaccination events with detailed metadata
- **Health History Tracking**: Maintain complete medical history for each animal
- **Veterinarian Management**: Authorized vet registration and certification
- **Compliance Reporting**: Generate reports for regulatory compliance
- **Ownership Transfer**: Track animal ownership changes with vaccine history preservation

### Key Benefits
- **Immutable Records**: Blockchain-based storage prevents tampering
- **Transparency**: Public verification of vaccination status
- **Traceability**: Complete audit trail from birth to current status
- **Compliance**: Automated regulatory reporting capabilities
- **Fraud Prevention**: Cryptographic verification of all records

## Smart Contract Architecture

### Main Contract: `livestock-vaccine-registry.clar`
The core contract manages all registry operations including:
- Animal registration and management
- Vaccination record creation and updates
- Veterinarian authorization
- Ownership transfers
- Query functions for health history

## Data Models

### Animal Record
- Unique animal ID
- Owner principal
- Species and breed information
- Birth date and registration date
- Current health status

### Vaccination Record
- Vaccine type and manufacturer
- Administration date and expiry
- Administering veterinarian
- Batch/lot numbers
- Next due date

### Veterinarian Profile
- Licensed veterinarian principal
- Certification details
- Authorization status
- Practice information

## Usage

### For Livestock Owners
1. Register animals in the system
2. Schedule vaccinations with authorized vets
3. Transfer ownership while preserving history
4. Generate compliance reports

### For Veterinarians
1. Register as authorized practitioner
2. Administer vaccines and record details
3. Update animal health status
4. Verify vaccination history

### For Regulators
1. Query vaccination compliance
2. Verify veterinarian authorization
3. Generate population health reports
4. Audit vaccination records

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing
- Node.js for testing scripts

### Installation
```bash
git clone <repository-url>
cd VaxFarm
clarinet check
```

### Testing
```bash
clarinet test
```

### Deployment
```bash
clarinet deploy --testnet
```

## Contract Functions

### Public Functions
- `register-animal`: Register new livestock
- `add-vaccination-record`: Record vaccine administration
- `register-veterinarian`: Add authorized vet
- `transfer-ownership`: Change animal ownership
- `update-health-status`: Update animal health information

### Read-Only Functions  
- `get-animal-info`: Retrieve animal details
- `get-vaccination-history`: Get complete vaccine history
- `get-vet-info`: Veterinarian information lookup
- `check-compliance`: Verify vaccination compliance
- `get-ownership-history`: Track ownership changes

## Security Features

- **Authorization Controls**: Only authorized parties can modify records
- **Data Validation**: Comprehensive input validation on all functions
- **Immutable History**: Historical records cannot be altered
- **Veterinarian Verification**: Only certified vets can administer vaccines

## Future Enhancements

- Integration with IoT devices for automated data collection
- Mobile app for field veterinarians
- AI-powered health analytics
- Cross-border animal movement tracking
- Insurance integration for automated claims

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contact

For questions, issues, or contributions, please contact the development team.

---

**VaxFarm**: Building trust in livestock health through blockchain transparency.