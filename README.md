# NarrativeChain

A decentralized platform for collaborative storytelling on the Stacks blockchain where community members can create stories, contribute chapters, vote on contributions, and build narratives together.

## Overview

NarrativeChain is a community-driven narrative framework that enables fiction creators to collaboratively build stories in a decentralized manner. The platform leverages blockchain technology to ensure transparency, immutability, and fair attribution of contributions while fostering creative collaboration.

## Features

- **Story Creation**: Users can initiate new narrative projects with title, description, and genre
- **Collaborative Chapters**: Community members can contribute chapters to open stories
- **Decentralized Storage**: Chapter content stored via IPFS hashes for permanent, distributed access
- **Voting System**: Community voting mechanism to validate and promote quality contributions
- **Chapter Approval**: Story creators can approve chapters to maintain narrative quality
- **Contributor Tracking**: Comprehensive statistics tracking for authors and contributors
- **Story Management**: Creators can open or close stories to control contribution flow
- **Transparent Attribution**: All contributions are permanently recorded on-chain with proper attribution

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Clarity Version**: 3
- **Contract Name**: NarrativeChain
- **Version**: 1.0.0

### Data Structures

The contract maintains several key data structures:

- **Stories**: Narrative projects with metadata (title, creator, description, genre, status)
- **Chapters**: Individual contributions with content hashes, votes, and approval status
- **Story Contributors**: Tracking contributor participation per story
- **Chapter Votes**: Recording voting activity to prevent double-voting
- **Story Authors**: Global statistics for story creators

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js and npm (optional, for additional tooling)

### Setup

1. Clone the repository:
```bash
git clone https://github.com/yourusername/NarrativeChain.git
cd NarrativeChain
```

2. Navigate to the contract directory:
```bash
cd NarrativeChain_contract
```

3. Verify the contract:
```bash
clarinet check
```

4. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Creating a Story

```clarity
(contract-call? .NarrativeChain create-story
    "The Digital Odyssey"
    u"A science fiction saga about humanity's journey through virtual reality"
    "sci-fi"
)
```

### Adding a Chapter

```clarity
(contract-call? .NarrativeChain add-chapter
    u1  ;; story-id
    "Chapter 1: The Awakening"
    "QmX7G8K9... (IPFS hash)"
)
```

### Voting on a Chapter

```clarity
(contract-call? .NarrativeChain vote-chapter u1)
```

### Approving a Chapter (Story Creator Only)

```clarity
(contract-call? .NarrativeChain approve-chapter u1)
```

### Toggling Story Status

```clarity
(contract-call? .NarrativeChain toggle-story-status u1)
```

## Contract Functions Documentation

### Public Functions

#### create-story
Creates a new narrative project.

**Parameters:**
- `title` (string-ascii 100): Story title
- `description` (string-utf8 500): Story description
- `genre` (string-ascii 50): Story genre

**Returns:** `(response uint uint)` - Story ID on success

**Errors:**
- `err-invalid-input (u104)`: Empty title or description

#### add-chapter
Adds a chapter to an existing story.

**Parameters:**
- `story-id` (uint): Target story identifier
- `title` (string-ascii 100): Chapter title
- `content-hash` (string-ascii 64): IPFS hash or content identifier

**Returns:** `(response uint uint)` - Chapter ID on success

**Errors:**
- `err-not-found (u101)`: Story doesn't exist
- `err-story-locked (u105)`: Story is closed for contributions
- `err-invalid-input (u104)`: Empty title or content hash

#### vote-chapter
Vote on a chapter contribution.

**Parameters:**
- `chapter-id` (uint): Chapter identifier

**Returns:** `(response bool uint)` - True on success

**Errors:**
- `err-not-found (u101)`: Chapter doesn't exist
- `err-already-voted (u106)`: User has already voted on this chapter

#### approve-chapter
Approve a chapter (story creator only).

**Parameters:**
- `chapter-id` (uint): Chapter identifier

**Returns:** `(response bool uint)` - True on success

**Errors:**
- `err-not-found (u101)`: Chapter doesn't exist
- `err-unauthorized (u102)`: Caller is not the story creator

#### toggle-story-status
Open or close a story for contributions (creator only).

**Parameters:**
- `story-id` (uint): Story identifier

**Returns:** `(response bool uint)` - True on success

**Errors:**
- `err-not-found (u101)`: Story doesn't exist
- `err-unauthorized (u102)`: Caller is not the story creator

### Read-Only Functions

#### get-story
Retrieves story details.

**Parameters:**
- `story-id` (uint): Story identifier

**Returns:** `(response (optional story-data) uint)`

#### get-chapter
Retrieves chapter details.

**Parameters:**
- `chapter-id` (uint): Chapter identifier

**Returns:** `(response (optional chapter-data) uint)`

#### get-contributor-stats
Gets contributor statistics for a specific story.

**Parameters:**
- `story-id` (uint): Story identifier
- `contributor` (principal): Contributor address

**Returns:** `(response (optional contributor-data) uint)`

#### get-author-stats
Gets global author statistics.

**Parameters:**
- `author` (principal): Author address

**Returns:** `(response (optional author-data) uint)`

#### has-voted
Checks if a user has voted on a chapter.

**Parameters:**
- `chapter-id` (uint): Chapter identifier
- `voter` (principal): Voter address

**Returns:** `(response bool uint)`

#### get-story-count
Returns the total number of stories created.

**Returns:** `(response uint uint)`

#### get-chapter-count
Returns the total number of chapters created.

**Returns:** `(response uint uint)`

#### is-story-open
Checks if a story is open for contributions.

**Parameters:**
- `story-id` (uint): Story identifier

**Returns:** `(response bool uint)`

#### is-chapter-approved
Checks if a chapter has been approved.

**Parameters:**
- `chapter-id` (uint): Chapter identifier

**Returns:** `(response bool uint)`

## Deployment Guide

### Local Development

1. Initialize Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .NarrativeChain ...)
```

### Testnet Deployment

1. Configure your deployment settings in `Clarinet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Configure mainnet deployment:
```bash
clarinet deployments generate --mainnet
```

3. Review generated deployment plan

4. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

## Security Notes

### Access Control
- Story creators have exclusive rights to approve chapters and toggle story status
- Only the contract owner is designated at deployment (though no owner-only functions currently exist)
- Voting is restricted to one vote per user per chapter

### Input Validation
- All user inputs are validated for non-empty values
- Story status is checked before allowing chapter additions
- Double-voting is prevented through vote tracking

### Considerations
- Chapter content is stored off-chain via IPFS hashes; ensure content availability
- Story creators have significant control over their narratives (approval, open/close)
- No mechanism currently exists to remove or edit chapters once added
- Vote counts are permanent and cannot be decreased
- No economic incentives are built into this version (consider token rewards in future iterations)

### Best Practices
- Store chapter content on IPFS or similar decentralized storage before recording hash
- Verify IPFS hashes are correct before submission (irreversible)
- Story creators should establish clear guidelines for their narratives
- Consider implementing additional governance mechanisms for large collaborative projects
- Test all interactions thoroughly on testnet before mainnet deployment

## Error Codes

- `u100`: Owner-only operation (reserved for future use)
- `u101`: Resource not found (story or chapter)
- `u102`: Unauthorized access
- `u103`: Resource already exists (reserved for future use)
- `u104`: Invalid input (empty or malformed data)
- `u105`: Story is locked/closed
- `u106`: User has already voted on the chapter

## Contributing

Contributions to the NarrativeChain project are welcome. Please ensure:

1. All code follows Clarity best practices
2. Changes are thoroughly tested
3. Documentation is updated accordingly
4. Security implications are considered

## License

This project is open source. Please refer to the LICENSE file for details.

## Support

For questions, issues, or contributions, please open an issue on the project repository.
