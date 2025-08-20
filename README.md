# Documentary Film Production and Distribution System

A comprehensive smart contract system built on Stacks blockchain using Clarity for managing documentary film production, funding, rights management, and revenue distribution.

## System Overview

This system provides a complete solution for documentary filmmakers to manage their projects from conception to distribution, ensuring transparent funding allocation, proper rights management, and fair revenue sharing with all contributors.

### Core Features

- **Film Registry**: Central registry for documentary projects with metadata and production status
- **Funding Management**: Milestone-based funding allocation and tracking system
- **Rights Management**: Interview releases, archival footage licensing, and distribution rights
- **Revenue Distribution**: Transparent revenue sharing with subjects, contributors, and stakeholders
- **Educational Licensing**: Special licensing terms for educational institutions

## Smart Contracts

### 1. Film Registry Contract (`film-registry.clar`)
- Registers new documentary projects
- Manages film metadata and production status
- Tracks project ownership and permissions

### 2. Funding Manager Contract (`funding-manager.clar`)
- Handles funding allocation and milestone tracking
- Manages investor contributions and equity distribution
- Provides transparent funding status reporting

### 3. Rights Manager Contract (`rights-manager.clar`)
- Manages interview releases and consent forms
- Tracks archival footage licensing agreements
- Handles distribution rights across platforms

### 4. Revenue Distributor Contract (`revenue-distributor.clar`)
- Automates revenue sharing calculations
- Distributes payments to subjects and contributors
- Manages royalty payments and profit sharing

### 5. Educational Licensing Contract (`educational-licensing.clar`)
- Provides special licensing terms for educational use
- Manages institutional sales and bulk licensing
- Tracks educational distribution metrics

## Data Structures

### Film Project
- Project ID, title, director, production company
- Genre, target audience, estimated budget
- Production status and milestone tracking
- Rights and licensing information

### Funding Round
- Funding amount, investor details, equity percentage
- Milestone requirements and completion status
- Payment schedule and distribution terms

### Rights Agreement
- Subject/contributor information and consent status
- Usage rights, territorial restrictions, duration
- Compensation terms and revenue sharing percentage

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Stacks wallet for deployment

### Installation
\`\`\`bash
git clone <repository-url>
cd documentary-contracts
npm install
clarinet check
\`\`\`

### Testing
\`\`\`bash
npm test
\`\`\`

### Deployment
\`\`\`bash
clarinet deploy --testnet
\`\`\`

## Usage Examples

### Registering a New Documentary
```clarity
(contract-call? .film-registry register-film 
  "Climate Change Chronicles" 
  "Environmental documentary about climate impact" 
  u1000000 ;; estimated budget in microSTX
  "documentary" 
  "general-audience")
