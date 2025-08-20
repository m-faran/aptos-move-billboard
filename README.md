# Billboard Smart Contract

A simple on-chain message board built with Move on the Aptos blockchain. Users can post messages that are stored in a circular buffer with a maximum capacity of 5 messages.

## 🚀 Features

- **Public Message Board**: Anyone can post messages
- **Fixed Capacity**: Maintains exactly 5 messages using a circular buffer
- **Chronological Ordering**: Messages are returned in proper time order (oldest first)
- **Event Emissions**: Logs message additions for off-chain monitoring
- **Owner Controls**: Contract owner can clear all messages
- **Automatic Cleanup**: Old messages are automatically replaced when capacity is reached

## 📋 Contract Overview

### Data Structures

- **`Billboard`**: Main resource storing messages and tracking the oldest message index
- **`Message`**: Individual message containing sender address, content, and timestamp
- **`MessageAdded`**: Event emitted when a new message is posted

### Key Functions

| Function | Visibility | Description |
|----------|------------|-------------|
| `add_message` | Public Entry | Post a new message to the billboard |
| `get_messages` | Public View | Retrieve all messages in chronological order |
| `clear` | Public Entry | Clear all messages (owner only) |

## 🛠 Prerequisites

- [Aptos CLI](https://aptos.dev/tools/aptos-cli/install-cli/) installed
- Aptos testnet account with test APT for gas fees

## 📦 Installation & Deployment

### 1. Clone and Setup

```bash
mkdir billboard_project
cd billboard_project
```

### 2. Create Project Structure

```
billboard_project/
├── Move.toml
└── sources/
    └── billboard.move
```

### 3. Configure Move.toml

```toml
[package]
name = "billboard"
version = "1.0.0"
authors = ["your-name"]

[addresses]
billboard_address = "_"

[dependencies.AptosFramework]
git = "https://github.com/aptos-labs/aptos-core.git"
rev = "mainnet"
subdir = "aptos-move/framework/aptos-framework"

```

### 4. Initialize Aptos Account

```bash
aptos init --profile testnet --network testnet
```

Fund your account when prompted (required for gas fees).

### 5. Update Address

After initialization, update `Move.toml` with your account address:

```toml
[addresses]
billboard_address = "0xYOUR_ACCOUNT_ADDRESS_HERE"
```

### 6. Deploy

```bash
# Compile first to check for errors
aptos move compile --profile testnet

# Deploy to testnet
aptos move publish --profile testnet
```

## 🎯 Usage Examples

### Post a Message

```bash
aptos move run \
  --function-id 0xYOUR_ADDRESS::billboard::add_message \
  --args string:"Hello, Aptos community!" \
  --profile testnet
```

### Read All Messages

```bash
aptos move run \
  --function-id 0xYOUR_ADDRESS::billboard::get_messages \
  --profile testnet
```

### Clear Messages (Owner Only)

```bash
aptos move run \
  --function-id 0xYOUR_ADDRESS::billboard::clear \
  --profile testnet
```

## 🏗 Architecture Details

### Circular Buffer Implementation

The Billboard uses a circular buffer to maintain exactly 5 messages:

1. **Under Capacity**: New messages are simply appended
2. **At Capacity**: New messages overwrite the oldest message
3. **Index Tracking**: `oldest_index` tracks which message to overwrite next

```
Initial: []
Add 3:   [msg1, msg2, msg3]
Add 2:   [msg1, msg2, msg3, msg4, msg5] (full)
Add 1:   [msg6, msg2, msg3, msg4, msg5] (overwrote msg1)
         ↑ oldest_index = 1
```

### Message Ordering

When reading messages, the contract:
1. Copies all messages to a new vector
2. Rotates the vector based on `oldest_index`
3. Returns messages in chronological order (oldest → newest)

## 🔒 Security Features

- **Access Control**: Only the contract owner can clear messages
- **Input Validation**: Proper error handling for unauthorized access
- **Resource Safety**: Uses Move's resource model to prevent double-spending and ensure data integrity

## ⚠️ Important Notes

- **Maximum Capacity**: Only 5 messages are stored at any time
- **No Message Persistence**: Old messages are permanently lost when overwritten
- **Gas Costs**: Each message addition requires transaction fees
- **Public Visibility**: All messages are publicly readable

## 📊 Events

The contract emits `MessageAdded` events containing:
- `sender`: Address of the message poster
- `message`: The message content
- `added_at`: Timestamp when message was added

These events can be monitored off-chain for real-time notifications.

## 🔄 Upgrade Path

To upgrade the contract:
1. Modify the source code
2. Update the version in `Move.toml`
3. Redeploy using `aptos move publish --profile testnet`

Note: This will create a new contract instance. Existing data won't be migrated automatically.

## 🤝 Contributing

This is a learning project demonstrating Move fundamentals:
- Resource management with global storage
- Vector operations and circular buffers
- Event emissions
- Access control patterns
- View functions for data retrieval

## 📜 License

Open source - feel free to use this as a learning reference for Move development on Aptos!

---

**Built with ❤️ on Aptos** | **Move Language** | **Testnet Ready**
