# Manufacturing Process IP Registry

A decentralized intellectual property registry smart contract for protecting industrial manufacturing processes and techniques on the Stacks blockchain.

## Overview

The Manufacturing Process IP Registry enables companies and individuals to register, manage, and protect their manufacturing processes and techniques as immutable intellectual property records on the blockchain. This contract provides a transparent, verifiable, and decentralized system for claiming ownership, licensing, and transferring manufacturing process IP rights.

## Features

- **Process Registration**: Register manufacturing processes with detailed metadata including name, description, and cryptographic technique hash
- **Ownership Management**: Track and verify process ownership with on-chain records
- **License Management**: Grant, track, and revoke time-based licenses for registered processes
- **Access Control**: Owner-only functions for updating, activating, and deactivating processes
- **Ownership Transfer**: Transfer process ownership between principals with automatic tracking updates
- **Process Discovery**: Query process details, license status, and ownership information
- **Multi-Process Support**: Track multiple processes per owner with automated counting
- **Time-Based Licensing**: Grant licenses with customizable expiration periods based on block height
- **Process Activation Control**: Enable or disable processes without deleting registration data

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Name**: manufacturing-process

### Data Structures

#### Manufacturing Process
```clarity
{
    owner: principal,
    process-name: (string-ascii 100),
    description: (string-utf8 500),
    technique-hash: (buff 32),
    registered-at: uint,
    is-active: bool,
    license-fee: uint
}
```

#### Process License
```clarity
{
    granted-at: uint,
    expires-at: uint,
    is-active: bool
}
```

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-found | Process or license not found |
| u102 | err-already-exists | Resource already exists |
| u103 | err-unauthorized | Caller not authorized for this operation |
| u104 | err-invalid-input | Invalid input parameters |
| u105 | err-transfer-failed | Transfer operation failed |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v14.0.0 or higher (optional, for testing)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd manufacturing-process
```

2. Navigate to the contract directory:
```bash
cd manufacturing-process_contract
```

3. Install dependencies (if applicable):
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Register a Manufacturing Process

```clarity
(contract-call? .manufacturing-process register-process
    "Advanced Polymer Molding"
    u"Revolutionary technique for creating high-strength polymer composites with reduced energy consumption"
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
    u1000000)
```

**Parameters**:
- `process-name`: ASCII string (max 100 characters)
- `description`: UTF-8 string (max 500 characters)
- `technique-hash`: 32-byte buffer (cryptographic hash of the technique details)
- `license-fee`: Unsigned integer (fee in microSTX)

**Returns**: `(ok uint)` - The new process ID

### Update Process Details

```clarity
(contract-call? .manufacturing-process update-process
    u1
    u"Updated description with additional efficiency improvements"
    u1500000)
```

**Parameters**:
- `process-id`: Process identifier
- `new-description`: Updated UTF-8 description
- `new-license-fee`: Updated license fee

**Returns**: `(ok true)` on success

### Grant a License

```clarity
(contract-call? .manufacturing-process grant-license
    u1
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    u144000)
```

**Parameters**:
- `process-id`: Process to license
- `licensee`: Principal receiving the license
- `duration`: License duration in blocks (144000 blocks ≈ 1000 days)

**Returns**: `(ok true)` on success

### Transfer Process Ownership

```clarity
(contract-call? .manufacturing-process transfer-ownership
    u1
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

**Parameters**:
- `process-id`: Process to transfer
- `new-owner`: Principal receiving ownership

**Returns**: `(ok true)` on success

### Query Process Information

```clarity
(contract-call? .manufacturing-process get-process u1)
```

**Returns**: Process details or `none` if not found

### Check License Validity

```clarity
(contract-call? .manufacturing-process is-license-valid
    u1
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

**Returns**: `true` if license is active and not expired, `false` otherwise

## Contract Functions Documentation

### Public Functions

#### `register-process`
Registers a new manufacturing process on the blockchain.

**Access**: Any principal
**Parameters**:
- `process-name` (string-ascii 100): Name of the manufacturing process
- `description` (string-utf8 500): Detailed description
- `technique-hash` (buff 32): Cryptographic hash of the technique
- `license-fee` (uint): Fee for licensing this process

**Returns**: `(ok uint)` with the new process ID or error

**Validations**:
- Process name must not be empty
- Description must not be empty

#### `update-process`
Updates the description and license fee of an existing process.

**Access**: Process owner only
**Parameters**:
- `process-id` (uint): ID of the process to update
- `new-description` (string-utf8 500): Updated description
- `new-license-fee` (uint): Updated license fee

**Returns**: `(ok true)` or error

#### `deactivate-process`
Deactivates a process, preventing new licenses from being granted.

**Access**: Process owner only
**Parameters**:
- `process-id` (uint): ID of the process to deactivate

**Returns**: `(ok true)` or error

#### `reactivate-process`
Reactivates a previously deactivated process.

**Access**: Process owner only
**Parameters**:
- `process-id` (uint): ID of the process to reactivate

**Returns**: `(ok true)` or error

#### `grant-license`
Grants a time-limited license to use a manufacturing process.

**Access**: Process owner only
**Parameters**:
- `process-id` (uint): ID of the process
- `licensee` (principal): Address receiving the license
- `duration` (uint): Duration in blocks

**Returns**: `(ok true)` or error

**Validations**:
- Process must exist and be active
- Duration must be greater than 0

#### `revoke-license`
Revokes an existing license.

**Access**: Process owner only
**Parameters**:
- `process-id` (uint): ID of the process
- `licensee` (principal): Address whose license to revoke

**Returns**: `(ok true)` or error

#### `transfer-ownership`
Transfers ownership of a process to a new principal.

**Access**: Process owner only
**Parameters**:
- `process-id` (uint): ID of the process to transfer
- `new-owner` (principal): Address of the new owner

**Returns**: `(ok true)` or error

**Validations**:
- New owner must be different from current owner

### Read-Only Functions

#### `get-process`
Retrieves complete process information.

**Parameters**:
- `process-id` (uint): Process identifier

**Returns**: Process data or `none`

#### `get-license`
Retrieves license information for a specific licensee.

**Parameters**:
- `process-id` (uint): Process identifier
- `licensee` (principal): License holder address

**Returns**: License data or `none`

#### `is-license-valid`
Checks if a license is currently valid (active and not expired).

**Parameters**:
- `process-id` (uint): Process identifier
- `licensee` (principal): License holder address

**Returns**: `true` or `false`

#### `get-owner-process-count`
Returns the number of processes owned by a principal.

**Parameters**:
- `owner` (principal): Owner address

**Returns**: Count of owned processes (uint)

#### `is-process-owner`
Checks if a user owns a specific process.

**Parameters**:
- `process-id` (uint): Process identifier
- `user` (principal): User address to check

**Returns**: `true` or `false`

#### `get-process-id-nonce`
Returns the current process ID counter.

**Returns**: `(ok uint)` with the current nonce value

#### `get-contract-owner`
Returns the contract owner principal.

**Returns**: `(ok principal)` with the contract owner address

## Deployment Guide

### Local Deployment (Devnet)

1. Start the local devnet:
```bash
clarinet integrate
```

2. Deploy the contract:
```bash
clarinet deployments generate --devnet
clarinet deployments apply --devnet
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml` with production parameters

2. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Carefully review the deployment plan

4. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

**Important**: Always test thoroughly on devnet and testnet before mainnet deployment.

## Security Considerations

### Access Control
- Process owners have exclusive rights to update, activate/deactivate, license, and transfer their processes
- No administrative backdoors exist for modifying process ownership without the owner's consent
- License grants require process owner authorization

### Data Integrity
- Process registration data is immutable except for description and license fee
- Process names and technique hashes cannot be changed after registration
- Registration timestamps are automatically set to the block height at creation

### Input Validation
- All string inputs are validated for non-empty content
- License durations must be greater than zero
- Ownership transfers require distinct sender and receiver addresses

### Best Practices

1. **Technique Hash Storage**: Store the actual technique details off-chain and only register the cryptographic hash on-chain
2. **License Duration**: Consider block time (~10 minutes per block) when setting license durations
3. **License Fees**: The contract stores license-fee values but does not handle automatic payments - implement payment logic separately
4. **Process Deactivation**: Use deactivation instead of ownership transfer when temporarily suspending a process
5. **License Validation**: Always check `is-license-valid` before allowing access to licensed techniques
6. **Ownership Transfer**: Verify recipient addresses carefully before transferring ownership (transfers are irreversible)

### Known Limitations

- License fees are informational only; actual payment logic must be implemented separately
- No built-in dispute resolution mechanism
- License revocation does not provide refunds
- Process names are limited to ASCII characters (100 chars max)
- Descriptions are limited to 500 UTF-8 characters
- No batch operations for managing multiple processes simultaneously

## License

This project is provided as-is for demonstration and educational purposes. Review and customize according to your specific requirements before production use.

## Support

For issues, questions, or contributions, please refer to the project repository or contact the development team.
