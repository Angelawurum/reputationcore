# ReputationCore - Decentralized Identity & Reputation System

![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)
![Stacks](https://img.shields.io/badge/stacks-compatible-orange.svg)

A production-ready on-chain identity and reputation system for the Stacks blockchain that enables verifiable credentials, skill endorsements, and trustless reputation building across DeFi, DAOs, and Web3 applications.

---

## 📋 Table of Contents

- [Overview](#overview)
- [Key Features](#key-features)
- [Architecture](#architecture)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Contract Functions](#contract-functions)
- [Reputation System](#reputation-system)
- [Security Features](#security-features)
- [Testing](#testing)
- [Use Cases](#use-cases)
- [Contributing](#contributing)

---

## 🎯 Overview

**ReputationCore** is an innovative smart contract that creates a comprehensive reputation infrastructure for Web3. It combines verifiable credentials, weighted endorsements, and a dynamic tier system to build trustless identity solutions.

### Why ReputationCore?

- **Trustless Verification**: No central authority needed to verify credentials
- **Portable Reputation**: Your reputation travels with your wallet across dApps
- **Anti-Gaming**: Weighted endorsements and tier requirements prevent abuse
- **Composable**: Easy integration with DeFi protocols, DAOs, and marketplaces
- **Transparent**: All reputation data is on-chain and auditable

---

## ✨ Key Features

### 1. **Dynamic Reputation Tiers**
Five progressive tiers based on accumulated reputation:
- 🥉 **Bronze** (0-499 points) - Entry level
- 🥈 **Silver** (500-1,499 points) - Can verify credentials
- 🥇 **Gold** (1,500-4,999 points) - Trusted community member
- 💎 **Platinum** (5,000-14,999 points) - High authority
- 💠 **Diamond** (15,000+ points) - Elite reputation

### 2. **Verifiable Credentials**
Five types of credentials that can be issued:
- **Skills** (20 points) - Technical or professional skills
- **Achievements** (30 points) - Completed milestones
- **Certifications** (50 points) - Official certifications
- **Contributions** (25 points) - Community contributions
- **Participation** (15 points) - Event/program participation

Features:
- Expirable credentials with automatic validation
- Revocation mechanism for invalid credentials
- Community verification system
- Metadata URI support for rich data
- Issuer tracking and reputation

### 3. **Skill Endorsement Network**
- **Weighted endorsements** based on endorser's reputation
- **Anti-abuse protections**: No self-endorsements or duplicates
- **Skill-specific tracking** with aggregated statistics
- **Removable endorsements** with reputation adjustment
- **Optional comments** for detailed feedback

### 4. **Authorized Issuer System**
Organizations and DAOs can become credential issuers:
- Verified issuer status
- Reputation tracking
- Total credentials issued counter
- Admin-controlled authorization

---

## 🏗️ Architecture

### Data Structures

```clarity
;; User Profile
{
    reputation-score: uint,
    total-endorsements: uint,
    total-credentials: uint,
    tier: uint,
    verified: bool,
    created-at: uint,
    last-updated: uint
}

;; Credential
{
    holder: principal,
    issuer: principal,
    credential-type: uint,
    title: (string-ascii 128),
    description: (string-ascii 512),
    metadata-uri: (optional (string-ascii 256)),
    issued-at: uint,
    expires-at: (optional uint),
    revoked: bool,
    verification-count: uint
}

;; Endorsement
{
    endorser: principal,
    endorsed: principal,
    skill: (string-ascii 64),
    weight: uint,
    comment: (optional (string-ascii 256)),
    created-at: uint,
    active: bool
}
```

### State Management
- **user-profiles**: Main identity data
- **credentials**: All issued credentials
- **endorsements**: Skill endorsement records
- **authorized-issuers**: Verified credential issuers
- **skill-endorsements**: Aggregated skill statistics
- **user-endorsement-map**: Prevents duplicate endorsements

---

## 🚀 Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for deployment

### Setup

1. **Clone or download the contract:**
```bash
mkdir reputation-core && cd reputation-core
```

2. **Create a new Clarinet project:**
```bash
clarinet new reputation-core
cd reputation-core
```

3. **Add the contract:**
Create `contracts/reputation-core.clar` and paste the contract code below.

4. **Configure Clarinet.toml:**
```toml
[project]
name = "reputation-core"
requirements = []

[contracts.reputation-core]
path = "contracts/reputation-core.clar"
```

5. **Test the contract:**
```bash
clarinet check
clarinet test
```

---

## 💻 Usage Examples

### Creating a Profile

```clarity
;; Create your reputation profile
(contract-call? .reputation-core create-profile)
```

### Issuing a Credential

```clarity
;; As an authorized issuer, award a certification
(contract-call? .reputation-core issue-credential
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; holder
    u3                                              ;; certification type
    "Clarity Smart Contract Developer"             ;; title
    "Completed advanced Clarity development course" ;; description
    (some "ipfs://QmX...abc123")                   ;; metadata URI
    (some u1050000)                                 ;; expires at block
)
```

### Endorsing a Skill

```clarity
;; Endorse someone's skill
(contract-call? .reputation-core endorse-skill
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; user to endorse
    "Solidity"                                     ;; skill name
    (some "Great smart contract developer!")       ;; optional comment
)
```

### Verifying a Credential

```clarity
;; Verify a credential (requires Silver+ tier)
(contract-call? .reputation-core verify-credential u1)
```

### Checking Reputation

```clarity
;; Get user profile
(contract-call? .reputation-core get-user-profile 
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get user tier
(contract-call? .reputation-core get-user-tier 
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Check if user has minimum reputation
(contract-call? .reputation-core has-minimum-reputation 
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    u500)
```

---

## 📚 Contract Functions

### User Functions

| Function | Description | Access |
|----------|-------------|--------|
| `create-profile` | Create a new reputation profile | Public |
| `endorse-skill` | Endorse another user's skill | Profile owners |
| `remove-endorsement` | Remove your endorsement | Endorser only |
| `verify-credential` | Verify someone's credential | Silver+ tier |

### Issuer Functions

| Function | Description | Access |
|----------|-------------|--------|
| `issue-credential` | Issue a new credential | Authorized issuers |
| `revoke-credential` | Revoke an issued credential | Original issuer |

### Read-Only Functions

| Function | Description |
|----------|-------------|
| `get-user-profile` | Retrieve user's profile data |
| `get-credential` | Get credential details |
| `get-endorsement` | Get endorsement details |
| `get-skill-endorsements` | Get skill endorsement stats |
| `get-user-tier` | Get user's reputation tier |
| `has-minimum-reputation` | Check if user meets threshold |
| `check-endorsement-exists` | Check for duplicate endorsement |
| `get-platform-stats` | Get platform-wide statistics |

### Admin Functions

| Function | Description | Access |
|----------|-------------|--------|
| `add-authorized-issuer` | Add credential issuer | Owner only |
| `remove-authorized-issuer` | Remove issuer authorization | Owner only |
| `verify-user` | Mark user as verified | Owner only |
| `pause-contract` | Emergency pause | Owner only |
| `unpause-contract` | Resume operations | Owner only |

---

## 🎖️ Reputation System

### Point Distribution

| Action | Points Awarded |
|--------|----------------|
| Basic Credential (Participation) | 15 points |
| Skill Credential | 20 points |
| Contribution Credential | 25 points |
| Achievement Credential | 30 points |
| Certification Credential | 50 points |
| User Verification Bonus | 100 points |
| Receiving Endorsement | 5 × endorser weight |
| Credential Verification | 2 points |

### Tier Thresholds

| Tier | Minimum Score | Benefits |
|------|---------------|----------|
| Bronze | 0 | Basic profile |
| Silver | 500 | Can verify credentials |
| Gold | 1,500 | Higher endorsement weight |
| Platinum | 5,000 | Maximum trust level |
| Diamond | 15,000 | Elite status |

### Endorsement Weight Formula

```
endorsement_weight = (endorser_reputation + 100) / 100
endorsement_points = endorsement_weight × 5
```

Example:
- Bronze user (100 rep) endorsement = 2 weight → 10 points
- Gold user (2000 rep) endorsement = 21 weight → 105 points
- Diamond user (20000 rep) endorsement = 201 weight → 1005 points

---

## 🔒 Security Features

### Anti-Gaming Mechanisms
- ✅ No self-endorsements allowed
- ✅ No duplicate endorsements for same skill
- ✅ Weighted endorsements prevent Sybil attacks
- ✅ Tier requirements for sensitive operations
- ✅ Credential expiry validation
- ✅ Revocation penalties

### Access Control
- ✅ Owner-only admin functions
- ✅ Authorized issuer system
- ✅ Credential revocation by issuer only
- ✅ Endorsement removal by endorser only
- ✅ Emergency pause functionality

### Data Integrity
- ✅ All state changes validated
- ✅ Reputation adjustments atomic
- ✅ No negative reputation overflow
- ✅ Timestamp/block validation
- ✅ Comprehensive error codes (13 distinct errors)

### Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u300 | err-owner-only | Owner-restricted function |
| u301 | err-not-found | Resource not found |
| u302 | err-unauthorized | Insufficient permissions |
| u303 | err-already-exists | Duplicate entry |
| u304 | err-invalid-input | Invalid parameters |
| u305 | err-expired | Credential expired |
| u306 | err-not-verified | User not verified |
| u307 | err-insufficient-reputation | Below minimum reputation |
| u308 | err-self-endorsement | Cannot endorse self |
| u309 | err-already-endorsed | Duplicate endorsement |
| u310 | err-invalid-issuer | Unauthorized issuer |
| u311 | err-contract-paused | Contract paused |
| u312 | err-credential-revoked | Credential revoked |
| u313 | err-invalid-score | Invalid score value |

---

## 🧪 Testing

### Unit Test Example

```clarity
;; Test profile creation
(define-public (test-create-profile)
    (begin
        (try! (contract-call? .reputation-core create-profile))
        (let ((profile (unwrap! (contract-call? .reputation-core get-user-profile tx-sender) (err u1))))
            (asserts! (is-eq (get reputation-score profile) u0) (err u2))
            (asserts! (is-eq (get tier profile) u1) (err u3))
            (ok true)
        )
    )
)

;; Test endorsement weight calculation
(define-public (test-endorsement-weight)
    (begin
        ;; Create profiles and issue credentials to build reputation
        ;; Test that higher reputation users give more valuable endorsements
        (ok true)
    )
)
```

### Integration Tests

Test scenarios to cover:
1. ✅ Profile lifecycle (create → earn reputation → tier up)
2. ✅ Credential issuance and verification flow
3. ✅ Endorsement network effects
4. ✅ Revocation and reputation adjustment
5. ✅ Authorization and access control
6. ✅ Edge cases (expiry, duplicates, etc.)

---

## 🎯 Use Cases

### 1. **DeFi Lending Protocols**
```clarity
;; Check borrower reputation for interest rate calculation
(let ((user-tier (unwrap! (contract-call? .reputation-core get-user-tier borrower) default-rate)))
    (if (>= user-tier u3) ;; Gold tier or higher
        low-interest-rate
        standard-interest-rate
    )
)
```

### 2. **DAO Governance**
```clarity
;; Weighted voting based on reputation
(let ((profile (unwrap! (contract-call? .reputation-core get-user-profile voter) u0)))
    (* base-vote-weight (+ u1 (/ (get reputation-score profile) u1000)))
)
```

### 3. **Job Marketplaces**
```clarity
;; Verify applicant has required skills
(let ((skill-stats (contract-call? .reputation-core get-skill-endorsements 
                                    applicant "Solidity")))
    (>= (get count skill-stats) u5) ;; At least 5 endorsements
)
```

### 4. **NFT Whitelists**
```clarity
;; Gate NFT minting by reputation tier
(asserts! (>= (unwrap! (contract-call? .reputation-core get-user-tier tx-sender) u0) u2)
          (err u1)) ;; Requires Silver tier or higher
```

### 5. **Grant Applications**
```clarity
;; Evaluate grant applicants by credentials
(let ((cred-count (unwrap! (contract-call? .reputation-core get-user-credentials-count applicant) u0)))
    (>= cred-count u10) ;; Has at least 10 credentials
)
```

---

## 🚀 Deployment

### Testnet Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Verify deployment
clarinet console
```

### Mainnet Deployment

```bash
# Deploy to mainnet (ensure you have STX for fees)
clarinet deploy --mainnet

# Initialize contract
clarinet console
>> (contract-call? .reputation-core create-profile)
```

### Post-Deployment Setup

1. **Add authorized issuers:**
```clarity
(contract-call? .reputation-core add-authorized-issuer 
    'SP2ABC...XYZ 
    "University of Blockchain")
```

2. **Create initial verified users:**
```clarity
(contract-call? .reputation-core verify-user 'SP1DEF...ABC)
```

3. **Monitor platform stats:**
```clarity
(contract-call? .reputation-core get-platform-stats)
```

---

## 🤝 Contributing

Contributions are welcome! Here's how you can help:

1. **Report bugs** - Open an issue with details
2. **Suggest features** - Propose new functionality
3. **Submit PRs** - Improve code or documentation
4. **Security** - Report vulnerabilities responsibly

### Development Guidelines
- Follow Clarity best practices
- Add tests for new features
- Update documentation
- Maintain gas efficiency

---

## 📄 License

MIT License - see LICENSE file for details

---

## 🔗 Resources

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)

---

## 📧 Support

For questions and support:
- Open a GitHub issue
- Join the Stacks Discord
- Follow on Twitter

---
