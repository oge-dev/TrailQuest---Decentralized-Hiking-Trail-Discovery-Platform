# TrailQuest - Decentralized Hiking & Trail Discovery Platform

## Overview

TrailQuest is a blockchain-powered community platform built on the Stacks blockchain that incentivizes outdoor enthusiasts to discover, document, and share hiking trails and expedition experiences. By leveraging smart contract technology, TrailQuest creates a transparent and rewarding ecosystem for the hiking community.

## Features

### 🏔️ Trail Discovery & Registration
- Register new hiking trails and outdoor locations
- Earn 2.5 TQE tokens for each trail location contributed
- Document terrain types, difficulty levels, and seasonal information
- Share amenities and geographic data with the community

### 📝 Expedition Logging
- Record your hiking experiences and discoveries
- Log verified or unverified expeditions
- Earn 1.8 TQE tokens for verified expeditions
- Track activity types, quantities, and detailed observations

### ⭐ Trail Assessments & Reviews
- Write comprehensive reviews for trails you've explored
- Rate trails on a 1-10 scale
- Document discoveries made during your visits
- Community members can mark reviews as helpful

### 🏆 Achievement System
- Unlock achievements based on your hiking milestones
- **Explorer-40**: Discover 40 unique trails
- **Pathfinder-7**: Contribute 7 new trail locations
- Earn 8.9 TQE tokens for each achievement unlocked

### 👤 Explorer Profiles
- Create and customize your explorer profile
- Track your reputation score and experience tier
- Monitor your statistics: trails discovered, expeditions logged, locations contributed
- Progress through experience tiers: Novice → Intermediate → Advanced → Expert → Lifelong

### 🪙 TrailQuest Explorer Token (TQE)
- Native platform token with 6 decimal precision
- Maximum supply: 39,000 TQE tokens
- Earned through platform participation and contributions
- Transparent token distribution via smart contract

## Smart Contract Architecture

### Data Structures

#### Explorer Accounts
```clarity
{
  display-name: string (max 24 chars)
  experience-tier: string (12 chars)
  trails-discovered: uint
  locations-contributed: uint
  expeditions-logged: uint
  reputation-score: uint (1-5)
  registration-height: uint
}
```

#### Trail Registry
```clarity
{
  trail-designation: string (max 38 chars)
  terrain-category: string (16 chars)
  geographic-data: string (28 chars)
  optimal-period: string (8 chars)
  challenge-level: string (8 chars)
  amenities-info: string (24 chars)
  contributor: principal
  expedition-tally: uint
  community-score: uint
}
```

#### Expedition Logs
```clarity
{
  trail-reference: uint
  explorer: principal
  discovery-type: string (32 chars)
  quantity-observed: uint
  activity-descriptor: string (16 chars)
  detailed-remarks: string (120 chars)
  timestamp-recorded: uint
  verification-status: bool
}
```

### Public Functions

#### `register-trail-location`
Register a new hiking trail location and earn trail discovery tokens.

**Parameters:**
- `trail-designation`: Name of the trail
- `terrain-category`: Type of terrain (forest, wetland, grassland, urban, coastal)
- `geographic-data`: Location information
- `optimal-period`: Best season to visit
- `challenge-level`: Difficulty rating
- `amenities-info`: Available facilities

**Returns:** Trail ID

---

#### `record-expedition`
Log an expedition or hiking experience at a registered trail.

**Parameters:**
- `trail-reference`: ID of the trail
- `discovery-type`: Type of discovery made
- `quantity-observed`: Number of items/species observed
- `activity-descriptor`: Activity type observed
- `detailed-remarks`: Detailed notes
- `verification-status`: Whether the expedition is verified

**Returns:** Expedition ID

---

#### `submit-trail-assessment`
Write a review and assessment for a trail you've explored.

**Parameters:**
- `trail-reference`: ID of the trail
- `quality-rating`: Rating from 1-10
- `written-feedback`: Review text
- `discoveries-made`: Number of discoveries

**Returns:** Success boolean

---

#### `mark-assessment-helpful`
Mark another user's trail assessment as helpful.

**Parameters:**
- `trail-reference`: ID of the trail
- `assessor`: Principal of the reviewer

**Returns:** Success boolean

---

#### `unlock-achievement`
Claim an achievement milestone once requirements are met.

**Parameters:**
- `achievement-key`: Achievement identifier (e.g., "explorer-40", "pathfinder-7")

**Returns:** Success boolean

---

#### `modify-experience-tier`
Update your explorer experience tier.

**Parameters:**
- `updated-tier`: New experience level

**Returns:** Success boolean

---

#### `modify-display-name`
Change your explorer display name.

**Parameters:**
- `updated-name`: New display name

**Returns:** Success boolean

### Read-Only Functions

- `fetch-token-name`: Get the token name
- `fetch-token-symbol`: Get the token symbol (TQE)
- `fetch-token-precision`: Get decimal precision (6)
- `fetch-user-balance`: Get token balance for an address
- `fetch-explorer-account`: Get explorer profile data
- `fetch-trail-location`: Get trail information by ID
- `fetch-expedition-log`: Get expedition details by ID
- `fetch-trail-assessment`: Get a specific trail review
- `fetch-achievement-record`: Get achievement data for an explorer

## Token Economics

### Reward Structure
- **Trail Discovery**: 2.5 TQE per new trail location
- **Verified Expedition**: 1.8 TQE per verified log
- **Unverified Expedition**: 0.9 TQE per unverified log
- **Achievement Unlock**: 8.9 TQE per achievement

### Token Supply
- **Maximum Supply**: 39,000 TQE (39,000,000,000 micro-tokens)
- **Precision**: 6 decimals
- **Distribution**: Automated via smart contract based on contributions

## Error Codes

- `u100`: Admin access required
- `u101`: Resource not found
- `u102`: Duplicate entry exists
- `u103`: Permission denied
- `u104`: Validation failed

## Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX tokens for transaction fees
- Clarinet CLI for local development

### Local Development

1. **Install Clarinet**
```bash
curl -L https://github.com/hirosystems/clarinet/releases/download/v2.0.0/clarinet-linux-x64.tar.gz | tar xz
```

2. **Clone the Repository**
```bash
git clone <repository-url>
cd trailquest
```

3. **Run Tests**
```bash
clarinet test
```

4. **Deploy to Devnet**
```bash
clarinet integrate
```

### Deployment

Deploy to Stacks mainnet or testnet:

```bash
clarinet deployment generate --mainnet
clarinet deployment apply -p <deployment-plan>
```

## Usage Examples

### Register a New Trail
```clarity
(contract-call? .trailquest register-trail-location 
  "Mount Rainier Summit Trail"
  "mountain"
  "Washington State, USA"
  "summer"
  "hard"
  "parking,restrooms"
)
```

### Log an Expedition
```clarity
(contract-call? .trailquest record-expedition
  u1
  "Marmots and Mountain Goats"
  u5
  "grazing"
  "Spotted several marmots near Paradise area, clear weather, excellent visibility"
  true
)
```

### Submit a Review
```clarity
(contract-call? .trailquest submit-trail-assessment
  u1
  u9
  "Incredible views but challenging climb. Bring plenty of water and start early to avoid afternoon storms."
  u12
)
```

## Security Considerations

- All token minting operations include supply cap validation
- Profile updates are restricted to the account owner
- Review submissions are one-per-user-per-trail
- Achievement unlocks verify eligibility before token distribution

## Contributing

We welcome contributions from the community! Please see our [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

- **Documentation**: [docs.trailquest.io](https://docs.trailquest.io)
- **Discord**: [Join our community](https://discord.gg/trailquest)
- **Issues**: [GitHub Issues](https://github.com/trailquest/issues)

## Roadmap

- [ ] Mobile app integration
- [ ] Photo upload and IPFS storage
- [ ] Trail difficulty verification system
- [ ] Season-based trail recommendations
- [ ] Multi-signature trail verification
- [ ] NFT badges for rare achievements
- [ ] Cross-chain token bridge

---

**Built with ❤️ by the TrailQuest Community**
