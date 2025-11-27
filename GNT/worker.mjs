import { ethers } from "ethers";
import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";
import crypto from "crypto";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

// Load configuration
const config = JSON.parse(fs.readFileSync(path.join(__dirname, "config.json"), "utf8"));

// Load deployment info
let deployment = {};
const deploymentPath = path.join(__dirname, "deployment.json");
if (fs.existsSync(deploymentPath)) {
    deployment = JSON.parse(fs.readFileSync(deploymentPath, "utf8"));
    config.contracts.tokenAddress = deployment.tokenAddress;
    config.contracts.protocolAddress = deployment.protocolAddress;
}

// Load contract ABIs
const protocolArtifact = JSON.parse(fs.readFileSync(
    path.join(__dirname, "artifacts/contracts/GpuRentProtocol.sol/GpuRentProtocol.json"),
    "utf8"
));

class GPUWorker {
    constructor() {
        this.provider = null;
        this.signer = null;
        this.protocol = null;
        this.isRegistered = false;
        this.activeJobs = new Map();
        this.running = false;
    }

    async initialize() {
        console.log("🚀 Initializing GPU Worker...");
        console.log(`   Provider: ${config.provider.name}`);
        console.log(`   GPU: ${config.provider.gpuSpecs.gpu}`);
        console.log(`   VRAM: ${config.provider.gpuSpecs.vram}`);

        // Connect to blockchain
        this.provider = new ethers.JsonRpcProvider(config.provider.rpcUrl);

        // Load wallet
        if (config.worker.privateKey) {
            console.log("   Using configured private key");
            this.signer = new ethers.Wallet(config.worker.privateKey, this.provider);
        } else {
            // Load wallet from keystore
            const keystoreDir = config.worker.keystorePath;
            const keystoreFile = fs.readdirSync(keystoreDir)[0];
            const keystorePath = path.join(keystoreDir, keystoreFile);
            const keystoreJson = fs.readFileSync(keystorePath, "utf8");
            const password = fs.readFileSync(config.worker.passwordFile, "utf8").trim();

            const wallet = await ethers.Wallet.fromEncryptedJson(keystoreJson, password);
            this.signer = wallet.connect(this.provider);
        }

        console.log(`   Wallet: ${this.signer.address}`);

        // Check balance
        const balance = await this.provider.getBalance(this.signer.address);
        console.log(`   Balance: ${ethers.formatEther(balance)} ETH`);

        if (!config.contracts.protocolAddress) {
            console.error("❌ Protocol contract address not found in config or deployment.json");
            console.log("   Please deploy contracts first or update config.json");
            process.exit(1);
        }

        // Connect to protocol contract
        this.protocol = new ethers.Contract(
            config.contracts.protocolAddress,
            protocolArtifact.abi,
            this.signer
        );

        console.log(`   Protocol: ${config.contracts.protocolAddress}`);
        console.log("✅ Initialization complete\n");
    }

    async register() {
        if (this.isRegistered) {
            console.log("ℹ️  Already registered");
            return;
        }

        console.log("📝 Registering as GPU provider...");

        try {
            // Check if already registered
            const providerInfo = await this.protocol.getProvider(this.signer.address);
            if (providerInfo.providerAddress !== ethers.ZeroAddress) {
                console.log("✅ Already registered on-chain");
                this.isRegistered = true;
                return;
            }
        } catch (error) {
            // Not registered, continue
        }

        const gpuSpecs = JSON.stringify(config.provider.gpuSpecs);
        const pricePerHour = ethers.parseEther(config.provider.pricePerHour);

        try {
            const tx = await this.protocol.registerProvider(gpuSpecs, pricePerHour);
            console.log(`   Transaction: ${tx.hash}`);
            await tx.wait();
            console.log("✅ Registration successful\n");
            this.isRegistered = true;
        } catch (error) {
            console.error("❌ Registration failed:", error.message);
            throw error;
        }
    }

    async pollJobs() {
        try {
            // Get next job ID to check
            const nextJobId = await this.protocol.nextJobId();

            // Check recent jobs (last 10)
            const startId = nextJobId > 10n ? nextJobId - 10n : 1n;

            for (let i = startId; i < nextJobId; i++) {
                const job = await this.protocol.getJob(i);

                // Check if job is available (Posted status = 0)
                if (job.status === 0 && !this.activeJobs.has(i)) {
                    console.log(`\n🔔 New job found: #${i}`);
                    console.log(`   Requester: ${job.requester}`);
                    console.log(`   Payment: ${ethers.formatEther(job.payment)} GST`);
                    console.log(`   Duration: ${job.duration} hours`);
                    console.log(`   Input Hash: ${job.inputDataHash}`);

                    // Accept job if we have capacity
                    if (this.activeJobs.size < config.provider.maxConcurrentJobs) {
                        await this.acceptJob(i);
                    } else {
                        console.log("   ⚠️  Max concurrent jobs reached, skipping");
                    }
                }
            }
        } catch (error) {
            if (error.message.includes("invalid opcode")) {
                // Ignore - mining not active
            } else {
                console.error("Error polling jobs:", error.message);
            }
        }
    }

    async acceptJob(jobId) {
        console.log(`\n📥 Accepting job #${jobId}...`);

        try {
            const tx = await this.protocol.acceptJob(jobId);
            console.log(`   Transaction: ${tx.hash}`);
            await tx.wait();
            console.log("✅ Job accepted");

            this.activeJobs.set(jobId, {
                startTime: Date.now(),
                status: "accepted"
            });

            // Start processing
            await this.processJob(jobId);
        } catch (error) {
            console.error(`❌ Failed to accept job: ${error.message}`);
        }
    }

    async processJob(jobId) {
        console.log(`\n⚙️  Processing job #${jobId}...`);

        const job = await this.protocol.getJob(jobId);

        // Simulate GPU work
        console.log("   Simulating GPU computation...");
        console.log(`   Input: ${job.inputDataHash}`);

        // Simulate work time (2-5 seconds)
        const workTime = 2000 + Math.random() * 3000;
        await new Promise(resolve => setTimeout(resolve, workTime));

        // Generate result hash (in real implementation, this would be actual computation result)
        const resultData = {
            jobId: jobId.toString(),
            inputHash: job.inputDataHash,
            timestamp: Date.now(),
            provider: this.signer.address,
            computeTime: workTime
        };

        const resultHash = "Qm" + crypto.createHash('sha256')
            .update(JSON.stringify(resultData))
            .digest('hex').substring(0, 44);

        console.log(`   Result Hash: ${resultHash}`);
        console.log(`   Compute Time: ${(workTime / 1000).toFixed(2)}s`);

        // Submit proof
        await this.submitProof(jobId, resultHash);
    }

    async submitProof(jobId, resultHash) {
        console.log(`\n📤 Submitting proof for job #${jobId}...`);

        try {
            const tx = await this.protocol.submitProof(jobId, resultHash);
            console.log(`   Transaction: ${tx.hash}`);
            await tx.wait();
            console.log("✅ Proof submitted");

            this.activeJobs.get(jobId).status = "proof_submitted";

            // Wait for requester to complete
            console.log("   ⏳ Waiting for requester to complete job...");
        } catch (error) {
            console.error(`❌ Failed to submit proof: ${error.message}`);
        }
    }

    async checkJobCompletion() {
        for (const [jobId, jobData] of this.activeJobs.entries()) {
            try {
                const job = await this.protocol.getJob(jobId);

                // Status 3 = Completed
                if (job.status === 3) {
                    console.log(`\n✅ Job #${jobId} completed!`);
                    console.log(`   Payment received: ${ethers.formatEther(job.payment)} GST`);
                    this.activeJobs.delete(jobId);

                    // Update stats
                    const providerInfo = await this.protocol.getProvider(this.signer.address);
                    console.log(`   Total jobs completed: ${providerInfo.totalJobsCompleted}`);
                }
            } catch (error) {
                // Ignore errors
            }
        }
    }

    async start() {
        console.log("=".repeat(60));
        console.log("GPU WORKER STARTED");
        console.log("=".repeat(60) + "\n");

        await this.initialize();

        if (config.worker.autoRegister) {
            await this.register();
        }

        this.running = true;

        console.log("🔄 Starting job polling...");
        console.log(`   Interval: ${config.provider.pollingInterval}ms\n`);

        // Main loop
        while (this.running) {
            await this.pollJobs();
            await this.checkJobCompletion();
            await new Promise(resolve => setTimeout(resolve, config.provider.pollingInterval));
        }
    }

    stop() {
        console.log("\n🛑 Stopping worker...");
        this.running = false;
    }
}

// Export the class
export { GPUWorker };

// Main execution if run directly

if (process.argv[1] === fileURLToPath(import.meta.url)) {
    const worker = new GPUWorker();

    // Handle graceful shutdown
    process.on('SIGINT', () => {
        worker.stop();
        process.exit(0);
    });

    process.on('SIGTERM', () => {
        worker.stop();
        process.exit(0);
    });

    // Start worker
    worker.start().catch((error) => {
        console.error("\n❌ Worker error:", error);
        process.exit(1);
    });
}
