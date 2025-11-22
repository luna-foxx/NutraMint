# NutraMint

A Clarity smart contract for the Stacks blockchain that enables minting and managing synthetic nutrition assets based on nutrigenomics data, personalized diet technology, and health food innovation metrics.

## Overview

NutraMint is a nutrition biotech protocol that tokenizes personalized nutrition data and health innovations as synthetic on-chain assets. The protocol tracks nutrigenomic profiles, diet technology categories, and health innovation metrics to create verifiable digital representations of nutrition science advancements.

## Features

- **Synthetic Asset Minting**: Create unique nutrition assets with customizable parameters including nutrigenomic scores, diet technology categories, and health innovation indices
- **Nutrigenomic Profile Management**: Store and update personalized genetic markers, metabolic types, and dietary sensitivity data on-chain
- **Asset Portfolio Tracking**: Maintain user portfolios of nutrition assets with ownership verification
- **Asset Transfer System**: Securely transfer nutrition assets between users with built-in authorization checks
- **Innovation Metrics Recording**: Track and store health innovation measurements with timestamping
- **Access Control**: Owner-controlled minting capabilities with enable/disable functionality
- **Asset Lifecycle Management**: Deactivate assets while preserving historical data

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Clarity Version**: 3
- **Contract Name**: NutraMint
- **Version**: 1.0.0
- **Token**: nutramint-token (fungible token)

### Data Structures

#### Nutrition Assets
Each synthetic nutrition asset contains:
- `asset-id`: Unique identifier (uint)
- `owner`: Principal address of the asset owner
- `asset-type`: Classification of the nutrition asset (string-ascii 50)
- `nutrigenomic-score`: Score based on genetic nutrition data (uint)
- `diet-tech-category`: Diet technology classification (string-ascii 50)
- `health-innovation-index`: Innovation metric score (uint)
- `mint-timestamp`: Block height at time of minting (uint)
- `active`: Asset status flag (bool)

#### Nutrigenomic Profiles
User-specific genetic nutrition data:
- `genetic-markers`: DNA markers relevant to nutrition (string-ascii 100)
- `metabolic-type`: User's metabolic classification (string-ascii 30)
- `dietary-sensitivity`: Sensitivity score (uint)
- `last-updated`: Block height of last update (uint)

#### Innovation Metrics
Health innovation measurements:
- `metric-id`: Unique metric identifier (uint)
- `metric-name`: Name of the metric (string-ascii 50)
- `value`: Metric value (uint)
- `timestamp`: Block height when recorded (uint)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed on your system
- [Node.js](https://nodejs.org/) (v14 or higher)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd NutraMint
```

2. Navigate to the contract directory:
```bash
cd NutraMint_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Minting a Nutrition Asset

```clarity
(contract-call? .NutraMint mint-nutrition-asset
  "protein-synthesis-optimizer"
  u850
  "precision-nutrition"
  u920)
```

Parameters:
- `asset-type`: "protein-synthesis-optimizer"
- `nutrigenomic-score`: 850 (out of 1000)
- `diet-tech-category`: "precision-nutrition"
- `health-innovation-index`: 920 (out of 1000)

### Updating Nutrigenomic Profile

```clarity
(contract-call? .NutraMint update-nutrigenomic-profile
  "MTHFR-C677T,FTO-rs9939609"
  "fast-metabolizer"
  u65)
```

Parameters:
- `genetic-markers`: Comma-separated list of SNPs
- `metabolic-type`: User's metabolic classification
- `dietary-sensitivity`: Sensitivity level (0-100)

### Transferring an Asset

```clarity
(contract-call? .NutraMint transfer-asset
  u1
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

Parameters:
- `asset-id`: ID of the asset to transfer
- `recipient`: Principal address of the recipient

### Recording Innovation Metrics

```clarity
(contract-call? .NutraMint record-innovation-metric
  u1
  "microbiome-diversity-index"
  u782)
```

### Querying Asset Information

```clarity
(contract-call? .NutraMint get-nutrition-asset u1)
```

### Checking User Portfolio

```clarity
(contract-call? .NutraMint get-user-asset-quantity
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  u1)
```

## Contract Functions Documentation

### Public Functions

#### `mint-nutrition-asset`
Creates a new synthetic nutrition asset.

**Parameters:**
- `asset-type` (string-ascii 50): Type/category of the nutrition asset
- `nutrigenomic-score` (uint): Score based on genetic nutrition data (must be > 0)
- `diet-tech-category` (string-ascii 50): Diet technology classification
- `health-innovation-index` (uint): Innovation metric score (must be > 0)

**Returns:** `(ok asset-id)` on success

**Errors:**
- `err-mint-disabled` (u107): Minting is currently disabled
- `err-invalid-asset` (u102): Invalid score parameters

#### `transfer-asset`
Transfers a nutrition asset to another user.

**Parameters:**
- `asset-id` (uint): ID of the asset to transfer
- `recipient` (principal): Address of the recipient

**Returns:** `(ok true)` on success

**Errors:**
- `err-asset-not-found` (u104): Asset does not exist
- `err-not-authorized` (u101): Caller is not the asset owner
- `err-insufficient-balance` (u105): Asset not in sender's portfolio

#### `update-nutrigenomic-profile`
Registers or updates a user's nutrigenomic profile.

**Parameters:**
- `genetic-markers` (string-ascii 100): Genetic markers string
- `metabolic-type` (string-ascii 30): Metabolic classification
- `dietary-sensitivity` (uint): Sensitivity score

**Returns:** `(ok true)` on success

#### `record-innovation-metric`
Records a health innovation metric.

**Parameters:**
- `metric-id` (uint): Unique metric identifier
- `metric-name` (string-ascii 50): Name of the metric
- `value` (uint): Metric value

**Returns:** `(ok true)` on success

#### `deactivate-asset`
Deactivates a nutrition asset (owner only).

**Parameters:**
- `asset-id` (uint): ID of the asset to deactivate

**Returns:** `(ok true)` on success

**Errors:**
- `err-asset-not-found` (u104): Asset does not exist
- `err-not-authorized` (u101): Caller is not the asset owner

#### `toggle-minting`
Enables or disables minting functionality (contract owner only).

**Parameters:**
- `enabled` (bool): True to enable, false to disable

**Returns:** `(ok true)` on success

**Errors:**
- `err-owner-only` (u100): Caller is not the contract owner

### Read-Only Functions

#### `get-nutrition-asset`
Retrieves nutrition asset details.

**Parameters:**
- `asset-id` (uint): Asset identifier

**Returns:** Asset data or none

#### `get-nutrigenomic-profile`
Retrieves a user's nutrigenomic profile.

**Parameters:**
- `user` (principal): User address

**Returns:** Profile data or none

#### `get-user-asset-quantity`
Gets the quantity of a specific asset owned by a user.

**Parameters:**
- `user` (principal): User address
- `asset-id` (uint): Asset identifier

**Returns:** Portfolio entry with quantity

#### `get-innovation-metric`
Retrieves an innovation metric by ID.

**Parameters:**
- `metric-id` (uint): Metric identifier

**Returns:** Metric data or none

#### `get-total-assets-minted`
Returns the total number of assets minted.

**Returns:** `(ok total-count)`

#### `is-minting-enabled`
Checks if minting is currently enabled.

**Returns:** `(ok bool)`

#### `get-asset-nonce`
Returns the current asset nonce (last asset ID).

**Returns:** `(ok nonce)`

#### `get-contract-owner`
Returns the contract owner's principal.

**Returns:** `(ok principal)`

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .NutraMint get-contract-owner)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml` configuration

2. Ensure thorough testing on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify deployment:
   - Check contract on Stacks Explorer
   - Verify contract owner is correct
   - Test read-only functions
   - Perform test mint transaction

## Security Notes

### Access Control
- **Contract Owner Privileges**: Only the contract owner (deployer) can toggle minting on/off
- **Asset Ownership**: Only asset owners can transfer or deactivate their assets
- **No Admin Override**: The contract does not include admin functions to transfer or modify user assets

### Important Considerations

1. **Immutable Ownership**: The contract owner is set to `tx-sender` at deployment and cannot be changed
2. **Asset Permanence**: Asset data is stored permanently on-chain; deactivation only sets the `active` flag to false
3. **No Burning Mechanism**: Assets cannot be burned or removed from the blockchain
4. **Portfolio Tracking**: Each asset can only have a quantity of 1 per portfolio entry
5. **Input Validation**: Asset scores must be greater than 0 to prevent invalid assets
6. **Minting Control**: Contract owner can disable minting to pause asset creation if needed

### Best Practices

- **Score Validation**: Always ensure nutrigenomic-score and health-innovation-index are meaningful values (> 0)
- **Profile Privacy**: Be mindful that nutrigenomic profiles are stored publicly on-chain
- **Asset Verification**: Verify asset ownership before transfer attempts
- **Metric IDs**: Use unique metric IDs to avoid overwriting existing innovation metrics
- **Testing**: Thoroughly test all functions on testnet before mainnet deployment
- **Gas Optimization**: Batch operations when possible to minimize transaction costs

### Known Limitations

- Assets have a fixed quantity of 1 per owner (no fractional ownership)
- No built-in governance mechanism for protocol upgrades
- String fields have character limits (asset-type: 50, genetic-markers: 100, etc.)
- No automatic validation of genetic marker formats or metabolic type values

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action requires contract owner privileges |
| u101 | err-not-authorized | Caller not authorized for this action |
| u102 | err-invalid-asset | Invalid asset parameters |
| u103 | err-asset-exists | Asset already exists |
| u104 | err-asset-not-found | Asset does not exist |
| u105 | err-insufficient-balance | Insufficient asset balance |
| u106 | err-invalid-amount | Invalid amount specified |
| u107 | err-mint-disabled | Minting is currently disabled |

## License

This project is provided as-is for educational and development purposes.

## Contributing

Contributions are welcome. Please ensure all code passes Clarinet checks and includes appropriate tests.

## Support

For issues, questions, or contributions, please open an issue in the project repository.
