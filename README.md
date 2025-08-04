# Public Health Emergency Response and Resource Coordination System

A comprehensive blockchain-based system for coordinating public health emergency responses using Stacks smart contracts.

## System Overview

This system consists of five interconnected smart contracts designed to manage different aspects of public health emergency response:

### 1. Disease Outbreak Tracking Contract (`disease-outbreak-tracker.clar`)
- Monitors the spread of infectious diseases
- Identifies and tracks hotspots
- Records case data and transmission patterns
- Provides real-time outbreak status updates

### 2. Medical Supply Inventory Management Contract (`medical-supply-inventory.clar`)
- Tracks availability of essential medical supplies
- Manages equipment distribution
- Monitors supply chain status
- Handles emergency procurement requests

### 3. Healthcare Worker Deployment Contract (`healthcare-worker-deployment.clar`)
- Coordinates deployment of medical personnel
- Manages skill-based assignments
- Tracks availability and location
- Handles emergency staffing requests

### 4. Emergency Shelter Management Contract (`emergency-shelter-management.clar`)
- Manages allocation of shelter space
- Tracks resource distribution
- Monitors capacity and occupancy
- Coordinates evacuation procedures

### 5. Public Communication Contract (`public-communication.clar`)
- Provides accurate and timely public information
- Manages emergency alerts and notifications
- Tracks information dissemination
- Ensures message authenticity

## Key Features

- **Decentralized Coordination**: No single point of failure
- **Real-time Tracking**: Live updates on all emergency metrics
- **Access Control**: Role-based permissions for different stakeholders
- **Audit Trail**: Immutable record of all emergency actions
- **Scalable Architecture**: Designed to handle large-scale emergencies

## Contract Roles

### Emergency Coordinator
- Overall system administration
- Cross-contract coordination
- Emergency declaration authority

### Health Officials
- Disease tracking and reporting
- Medical supply oversight
- Public health decisions

### Medical Personnel
- Patient care coordination
- Resource requests
- Status reporting

### Shelter Managers
- Facility management
- Resource allocation
- Occupancy tracking

### Public Information Officers
- Message broadcasting
- Information verification
- Communication coordination

## Data Structures

### Disease Outbreak Data
- Outbreak ID and classification
- Geographic location and spread
- Case counts and severity
- Transmission patterns

### Medical Supply Data
- Supply type and quantity
- Location and availability
- Expiration dates
- Distribution status

### Healthcare Worker Data
- Personnel ID and credentials
- Skills and specializations
- Current assignment
- Availability status

### Shelter Data
- Facility information
- Capacity and occupancy
- Resource inventory
- Safety status

### Communication Data
- Message content and priority
- Target audience
- Delivery status
- Verification level

## Installation

1. Install Clarinet:
   \`\`\`bash
   npm install -g @hirosystems/clarinet
   \`\`\`

2. Clone and setup:
   \`\`\`bash
   git clone <repository-url>
   cd health-emergency-response
   npm install
   \`\`\`

3. Run tests:
   \`\`\`bash
   npm test
   \`\`\`

4. Deploy contracts:
   \`\`\`bash
   clarinet deploy
   \`\`\`

## Usage Examples

### Reporting a Disease Outbreak
\`\`\`clarity
(contract-call? .disease-outbreak-tracker report-outbreak
"COVID-19"
"New York"
u100
u3)
\`\`\`

### Requesting Medical Supplies
\`\`\`clarity
(contract-call? .medical-supply-inventory request-supplies
"N95 Masks"
u1000
"Emergency Department")
\`\`\`

### Deploying Healthcare Workers
\`\`\`clarity
(contract-call? .healthcare-worker-deployment deploy-worker
'SP1234...
"ICU Nurse"
"Hospital A")
\`\`\`

### Allocating Shelter Space
\`\`\`clarity
(contract-call? .emergency-shelter-management allocate-space
u50
"Evacuation Center 1")
\`\`\`

### Broadcasting Public Message
\`\`\`clarity
(contract-call? .public-communication broadcast-message
"Stay indoors - health emergency in effect"
u1)
\`\`\`

## Testing

The system includes comprehensive tests for all contracts:

- Unit tests for individual contract functions
- Integration tests for cross-contract workflows
- Edge case testing for error conditions
- Performance tests for high-load scenarios

Run tests with:
\`\`\`bash
npm test
\`\`\`

## Security Considerations

- Role-based access control prevents unauthorized actions
- Input validation ensures data integrity
- Emergency override mechanisms for critical situations
- Audit logging for all state changes

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

MIT License - see LICENSE file for details
