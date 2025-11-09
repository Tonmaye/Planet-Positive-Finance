# Regenerative Finance (ReFi) Token

A comprehensive SIP-010 compliant token implementation for the Stacks blockchain with integrated carbon offsetting, staking mechanisms, governance capabilities, and impact tracking.

## Overview

The ReFi Token is designed to incentivize and track regenerative finance activities including carbon offset verification, sustainable project funding, and community-driven governance. The contract implements a full-featured token ecosystem with staking rewards, democratic governance, and verified impact measurement.

## Token Specifications

- **Name:** Regenerative Finance Token
- **Symbol:** REFI
- **Decimals:** 6
- **Total Supply:** 1,000,000,000 tokens (1 billion)
- **Standard:** SIP-010 Fungible Token
- **Token URI:** https://refi.token/metadata

## Core Features

### 1. SIP-010 Token Standard

Full compliance with the SIP-010 fungible token standard including:
- Transfer functionality with memo support
- Approval and allowance mechanisms
- Transfer-from capabilities for delegated transfers
- Standard read-only functions for token metadata

### 2. Staking System

**Configuration:**
- Minimum stake: 1 token (1,000,000 micro-tokens)
- Lock period: 144 blocks (approximately 1 day)
- Unstaking cooldown: 1,008 blocks (approximately 1 week)
- Reward rate: 10 per block calculation factor

**Functions:**
- `stake-tokens`: Lock tokens to earn rewards
- `unstake-tokens`: Withdraw staked tokens after lock period
- `claim-staking-rewards`: Claim accumulated staking rewards
- `calculate-staking-rewards`: View pending rewards

**Reward Calculation:**
Rewards = (stake_amount × blocks_staked × reward_rate_per_block) / 1,000,000,000

### 3. Carbon Offset Tracking

**Features:**
- Register carbon offset contributions
- Verification system for legitimate offsets
- Impact scoring mechanism
- Reward distribution for verified offsets

**Functions:**
- `register-carbon-offset`: Record carbon offset contributions
- `verify-carbon-offset`: Verify and reward legitimate offsets (verifiers only)

**Verification Rewards:**
Verified offsets receive token rewards calculated as: (verified_amount × 1,000,000) / 10

### 4. Governance System

**Configuration:**
- Minimum stake to propose: 100 tokens
- Voting period: 2,016 blocks (approximately 2 weeks)
- Quorum threshold: 20% of total staked tokens
- Approval threshold: 60% of votes cast

**Proposal Types:**
- Funding requests
- Protocol parameter changes
- Community initiatives
- Custom proposal types

**Functions:**
- `create-proposal`: Submit governance proposals (requires minimum stake)
- `vote-on-proposal`: Cast votes weighted by stake amount
- `execute-proposal`: Execute passed proposals after voting period

**Voting Mechanics:**
- One vote per staked position per proposal
- Vote weight proportional to stake amount
- Votes locked once cast (cannot change vote)
- Proposals must meet quorum and approval thresholds to execute

### 5. Regenerative Project Funding

**Features:**
- Project creation and registration
- Community funding mechanism
- Verification system for project legitimacy
- Fund release upon milestone completion

**Functions:**
- `create-regenerative-project`: Register new regenerative projects
- `contribute-to-project`: Fund registered projects
- `verify-project`: Verify project legitimacy and impact (verifiers only)
- `release-project-funds`: Release funds to verified projects meeting goals

**Project Lifecycle:**
1. Creator registers project with funding goal
2. Community members contribute tokens
3. Verifiers assess and approve project legitimacy
4. Creator releases funds upon reaching verified goal

### 6. Impact Verification System

**Roles:**
- Impact verifiers: Authorized addresses that can verify carbon offsets and projects
- Operators: Authorized addresses with special operational permissions
- Contract owner: Full administrative control

**Admin Functions:**
- `add-impact-verifier`: Grant verification privileges
- `remove-impact-verifier`: Revoke verification privileges
- `set-operator`: Manage operator permissions
- `toggle-contract-pause`: Emergency pause mechanism

## Function Reference

### Token Operations

**transfer**
```clarity
(transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
```
Transfer tokens with optional memo. Sender must be tx-sender.

**mint**
```clarity
(mint (amount uint) (recipient principal))
```
Mint new tokens. Owner only.

**burn**
```clarity
(burn (amount uint))
```
Burn tokens from caller's balance.

**approve**
```clarity
(approve (spender principal) (amount uint))
```
Approve spender to transfer up to amount.

**transfer-from**
```clarity
(transfer-from (amount uint) (owner principal) (recipient principal))
```
Transfer tokens using allowance.

### Staking Operations

**stake-tokens**
```clarity
(stake-tokens (amount uint))
```
Stake tokens to earn rewards. Minimum 1 token required.

**unstake-tokens**
```clarity
(unstake-tokens (amount uint))
```
Unstake tokens after lock period expires.

**claim-staking-rewards**
```clarity
(claim-staking-rewards)
```
Claim accumulated staking rewards.

### Carbon Offset Operations

**register-carbon-offset**
```clarity
(register-carbon-offset (tons-offset uint) (verification-proof (string-utf8 200)))
```
Register carbon offset contribution with proof.

**verify-carbon-offset**
```clarity
(verify-carbon-offset (user principal) (verified-amount uint))
```
Verify user's carbon offset. Verifiers only.

### Governance Operations

**create-proposal**
```clarity
(create-proposal 
  (title (string-ascii 100)) 
  (description (string-utf8 500)) 
  (amount uint) 
  (recipient principal) 
  (proposal-type (string-ascii 20)))
```
Create governance proposal. Requires minimum stake.

**vote-on-proposal**
```clarity
(vote-on-proposal (proposal-id uint) (vote-for bool))
```
Vote on active proposal. Weight proportional to stake.

**execute-proposal**
```clarity
(execute-proposal (proposal-id uint))
```
Execute passed proposal after voting period.

### Project Operations

**create-regenerative-project**
```clarity
(create-regenerative-project 
  (name (string-ascii 100)) 
  (category (string-ascii 50)) 
  (funding-goal uint))
```
Register new regenerative project.

**contribute-to-project**
```clarity
(contribute-to-project (project-id uint) (amount uint))
```
Contribute tokens to project funding.

**verify-project**
```clarity
(verify-project (project-id uint) (impact-score uint))
```
Verify project legitimacy and impact. Verifiers only.

**release-project-funds**
```clarity
(release-project-funds (project-id uint))
```
Release funds to project creator. Requires verification and goal completion.

### Read-Only Functions

**get-stake-info**
```clarity
(get-stake-info (staker principal))
```
Returns staking information for address.

**get-carbon-credits**
```clarity
(get-carbon-credits (user principal))
```
Returns carbon credit information for address.

**get-proposal-info**
```clarity
(get-proposal-info (proposal-id uint))
```
Returns proposal details.

**get-project-info**
```clarity
(get-project-info (project-id uint))
```
Returns project details.

**get-contribution**
```clarity
(get-contribution (project-id uint) (contributor principal))
```
Returns contribution amount for project and contributor.

**get-allowance**
```clarity
(get-allowance (owner principal) (spender principal))
```
Returns approved allowance amount.

**get-total-staked**
```clarity
(get-total-staked)
```
Returns total tokens currently staked.

**get-treasury-balance**
```clarity
(get-treasury-balance)
```
Returns treasury balance from project contributions.

**get-total-carbon-offset**
```clarity
(get-total-carbon-offset)
```
Returns total carbon offset registered.

**get-total-impact-points**
```clarity
(get-total-impact-points)
```
Returns total impact points accumulated.

**is-verifier**
```clarity
(is-verifier (address principal))
```
Check if address is authorized verifier.

**is-operator**
```clarity
(is-operator (address principal))
```
Check if address is authorized operator.

**get-contract-paused**
```clarity
(get-contract-paused)
```
Returns contract pause status.

**get-vote-info**
```clarity
(get-vote-info (proposal-id uint) (voter principal))
```
Returns voting information for proposal and voter.

## Error Codes

- `u100` - ERR-NOT-AUTHORIZED: Unauthorized action
- `u101` - ERR-INSUFFICIENT-BALANCE: Insufficient token balance
- `u102` - ERR-INVALID-AMOUNT: Invalid amount specified
- `u103` - ERR-TRANSFER-FAILED: Transfer operation failed
- `u104` - ERR-ALREADY-EXISTS: Resource already exists
- `u105` - ERR-NOT-FOUND: Resource not found
- `u106` - ERR-INVALID-PARAMETER: Invalid parameter provided
- `u107` - ERR-STAKING-LOCKED: Tokens still locked in staking
- `u108` - ERR-PROPOSAL-EXPIRED: Proposal voting period expired
- `u109` - ERR-ALREADY-VOTED: User already voted on proposal
- `u110` - ERR-PROPOSAL-NOT-ACTIVE: Proposal not in active state
- `u111` - ERR-INSUFFICIENT-STAKE: Insufficient staked tokens
- `u112` - ERR-PROJECT-NOT-VERIFIED: Project not verified
- `u113` - ERR-COOLDOWN-ACTIVE: Cooldown period still active
- `u114` - ERR-INVALID-PRINCIPAL: Invalid principal address
- `u115` - ERR-INVALID-STRING: Invalid string input