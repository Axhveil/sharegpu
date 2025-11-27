# NexusGrid - Decentralized Compute Platform

A browser-based decentralized compute network that allows users to earn cryptocurrency by sharing their device's computing power to run AI models.

## 🌟 Features

- **Browser-Based Mining**: Works on iPhone, Android, and desktop browsers
- **No App Required**: Fully web-based, no installation needed
- **AI Processing**: Uses lightweight LLMs (LaMini-Flan-T5-78M) via transformers.js
- **Blockchain Integration**: Smart contracts on Ethereum-compatible network
- **Auto Wallet**: Automatic wallet generation, no MetaMask required
- **Real-time Jobs**: Workers listen for jobs and process them automatically

## 🏗️ Architecture

### Components

1. **Web App** (`/web-app`): Next.js 16 frontend
   - Auto wallet generation
   - Worker node (AI model in browser)
   - Job submission interface

2. **Blockchain** (`/GNT`): Geth private network
   - GpuRentProtocol smart contract
   - GpuShareToken (ERC20)
   - Local development blockchain

3. **Legacy Python** (`/`): Original Python implementation
   - Compute node
   - Orchestrator
   - P2P bridge

## 🚀 Quick Start

### Prerequisites

- Node.js 18+ 
- Go Ethereum (Geth)
- Git

### 1. Clone Repository

```bash
git clone https://github.com/YOUR_USERNAME/nexusgrid.git
cd nexusgrid
```

### 2. Start Blockchain

```powershell
cd GNT
./start_node.ps1
```

This starts a Geth node in dev mode on `localhost:8545`.

### 3. Deploy Smart Contracts

```bash
cd GNT
node scripts/deploy_manual.js
```

### 4. Start Web App

```bash
cd web-app
npm install
npm run dev
```

Open `http://localhost:3000` in your browser.

### 5. Test on Mobile

1. Find your local IP: `ipconfig` (Windows) or `ifconfig` (Mac/Linux)
2. Open `http://YOUR_IP:3000` on your phone (same Wi-Fi)
3. Click "Start Earning" to become a compute node

## 📱 Usage

### As a Worker (Earn Crypto)

1. Open the web app
2. Click "Start Earning"
3. Wait for AI model to download (~200MB)
4. Your device is now processing jobs!

### As a Requester (Use AI)

1. Scroll to "Request AI Task"
2. Enter a prompt (e.g., "Translate to German: Hello world")
3. Click "Submit Job"
4. Wait for a worker to process it

## 🔧 Configuration

### Contract Addresses

Update in `web-app/src/utils/constants.ts`:

```typescript
export const CONTRACT_ADDRESS = "0x..."; // GpuRentProtocol address
```

### Network Settings

Update in `web-app/src/utils/walletManager.ts`:

```typescript
this.provider = new ethers.JsonRpcProvider('http://127.0.0.1:8545');
```

## 📁 Project Structure

```
nexusgrid/
├── web-app/              # Next.js frontend
│   ├── src/
│   │   ├── app/          # Pages
│   │   ├── components/   # React components
│   │   └── utils/        # Utilities (wallet, constants)
│   └── package.json
├── GNT/                  # Blockchain
│   ├── contracts/        # Solidity contracts
│   ├── scripts/          # Deployment scripts
│   └── start_node.ps1    # Geth startup script
├── node.py               # Python compute node (legacy)
├── orchestrator.py       # Job orchestrator (legacy)
└── README.md
```

## 🧪 Testing

### Local Test (Single Device)

1. Open two browser tabs
2. Tab 1: Click "Start Earning"
3. Tab 2: Submit a job
4. Watch Tab 1 process the job

### Multi-Device Test (Laptop + Phone)

1. Laptop: Start worker
2. Phone: Open `http://LAPTOP_IP:3000`
3. Phone: Submit job
4. Laptop processes it!

## 🔐 Security Notes

**⚠️ Development Only**

- Wallets stored in localStorage (not secure for production)
- Private keys visible in browser console
- No encryption on private network
- Auto-funding from dev account

**For Production:**
- Use proper key management (hardware wallets, KMS)
- Deploy to public testnet/mainnet
- Implement proper authentication
- Add rate limiting and DDoS protection

## 🛠️ Tech Stack

- **Frontend**: Next.js 16, TypeScript, TailwindCSS
- **AI**: transformers.js (WebAssembly)
- **Blockchain**: Solidity, ethers.js, Geth
- **Smart Contracts**: OpenZeppelin

## 📝 Smart Contract Functions

### GpuRentProtocol

- `registerProvider(gpuSpecs, pricePerHour)`: Register as compute provider
- `postJob(inputDataHash, duration, payment)`: Submit AI task
- `acceptJob(jobId)`: Worker accepts job
- `submitProof(jobId, resultHash)`: Submit computation result
- `completeJob(jobId)`: Requester confirms completion

## 🤝 Contributing

Contributions welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## 📄 License

MIT License - see LICENSE file for details

## 🙏 Acknowledgments

- [transformers.js](https://github.com/xenova/transformers.js) - Browser AI
- [OpenZeppelin](https://openzeppelin.com/) - Smart contract libraries
- [Next.js](https://nextjs.org/) - React framework

## 📧 Contact

For questions or support, open an issue on GitHub.

---

**Built with ❤️ for the decentralized future**
