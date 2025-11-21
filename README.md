# Decentralized Real Estate Rental Income Sharing Vaults

## Overview

This project splits rental cash flows from property portfolios into tokenized tranches with transparent distribution and governance. Investors receive on-chain distributions representing their share of net rental income.

A platform with 2,000 investors and 50 apartment buildings can use this system to track leases, collect rent into vaults, allocate reserves, and distribute remaining income pro-rata to token holders.

## Architecture

The Clarinet workspace is structured as:

- `Clarinet.toml` – Clarinet configuration
- `contracts/` – Clarity smart contracts
- `settings/` – network configuration
- `tests/` – test scaffolding
- `package.json`, `tsconfig.json` – tooling for tests and scripts

The system is split into four self-contained contracts (no traits or cross-contract calls):

- `property-and-lease-registry`
- `rental-income-vault`
- `tranche-tokenization`
- `governance-and-voting`

## Contracts

### `property-and-lease-registry`

Registers properties, titles, lease agreements, tenants, and rent schedules as metadata referenced by income-sharing vaults.

### `rental-income-vault`

Receives periodic rental payments, allocates reserves (maintenance, taxes, fees), and distributes remaining cash pro-rata to token holders.

### `tranche-tokenization`

Issues senior and junior tokens with different risk/return profiles, and defines how losses and missed rent are allocated between tranches.

### `governance-and-voting`

Enables token holders to vote on key portfolio decisions such as property disposals, refinancing, or major capital expenditures.

## Branching strategy

- `main`: Clarinet initialization files, configuration, and this README.
- `development`: All contract implementations and ongoing changes.

## Development notes

- Contracts are written in Clarity (`.clar`) and validated with `clarinet check`.
- No traits or cross-contract calls are used; each contract operates on its own data.
- Off-chain systems handle payments integration and detailed financial reporting.

## Getting started

From the project root:

1. Install dependencies (if needed):
   - `npm install`
2. Run checks:
   - `clarinet check`
3. Run tests (once implemented):
   - `npm test`

