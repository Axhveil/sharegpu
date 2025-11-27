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
const tokenArtifact = JSON.parse(fs.readFileSync(
    path.join(__dirname, "artifacts/contracts/GpuShareToken.sol/GpuShareToken.json"),
    "utf8"
));
const protocolArtifact = JSON.parse(fs.readFileSync(
    path.join(__dirname, "artifacts/contracts/GpuRentProtocol.sol/GpuRentProtocol.json"),
    "utf8"
));

class JobSubmitter {
    constructor() {
        this.provider = null;
        this.signer = null;
        this.token = null;
        this.protocol = null;
    }

    async initialize() {
        console.log("🚀 Initializing Job Submitter...\n");

        // Connect to blockchain
        this.provider = new ethers.JsonRpcProvider(config.provider.rpcUrl);

        // Load wallet from keystore
        const keystoreDir = config.worker.keystorePath;
        const keystoreFile = fs.readdirSync(keystoreDir)[0];
        const keystorePath = path.join(keystoreDir, keystoreFile);
        const keystoreJson = fs.readFileSync(keystorePath, "utf8");
        const password = fs.readFileSync(config.worker.passwordFile, "utf8").trim();

        const wallet = await ethers.Wallet.fromEncryptedJson(keystoreJson, password);
        this.signer = wallet.connect(this.provider);

        console.log(`Wallet: ${this.signer.address}`);

        // Check balance
        const balance = await this.provider.getBalance(this.signer.address);
        console.log(`ETH Balance: ${ethers.formatEther(balance)} ETH`);

        if (!config.contracts.protocolAddress || !config.contracts.tokenAddress) {
            console.error("\n❌ Contract addresses not found");
            console.log("Please deploy contracts first or update config.json/deployment.json");
            process.exit(1);
        }

        // Connect to contracts
        this.token = new ethers.Contract(
            config.contracts.tokenAddress,
            tokenArtifact.abi,
            this.signer
        );

        this.protocol = new ethers.Contract(
            config.contracts.protocolAddress,
            protocolArtifact.abi,
            this.signer
        );

        // Check token balance
        const tokenBalance = await this.token.balanceOf(this.signer.address);
        console.log(`GST Balance: ${ethers.formatEther(tokenBalance)} GST`);

        console.log(`\nToken: ${config.contracts.tokenAddress}`);
        console.log(`Protocol: ${config.contracts.protocolAddress}`);
        console.log("\n✅ Initialization complete\n");
    }

    generateInputHash(inputData) {
        // In real implementation, this would hash actual input file
        const hash = crypto.createHash('sha256').update(JSON.stringify(inputData)).digest('hex');
        return "Qm" + hash.substring(0, 44); // IPFS-style hash
    }

    async submitJob(inputData, duration, payment) {
        console.log("=".repeat(60));
        console.log("SUBMITTING NEW JOB");
        console.log("=".repeat(60) + "\n");

        // Generate input hash
        const inputHash = this.generateInputHash(inputData);
        console.log(`Input Hash: ${inputHash}`);
        console.log(`Duration: ${duration} hours`);
        console.log(`Payment: ${payment} GST\n`);

        const paymentWei = ethers.parseEther(payment.toString());

        // Check token balance
        const balance = await this.token.balanceOf(this.signer.address);
        if (balance < paymentWei) {
            console.error(`❌ Insufficient GST balance`);
            console.log(`   Required: ${payment} GST`);
            console.log(`   Available: ${ethers.formatEther(balance)} GST`);
            return null;
        }

        // Approve protocol to spend tokens
        console.log("📝 Approving token spend...");
        try {
            const approveTx = await this.token.approve(config.contracts.protocolAddress, paymentWei);
            console.log(`   Transaction: ${approveTx.hash}`);
            await approveTx.wait();
            console.log("✅ Approval successful\n");
        } catch (error) {
            console.error(`❌ Approval failed: ${error.message}`);
            return null;
        }

        // Post job
        console.log("📤 Posting job...");
        try {
            const postTx = await this.protocol.postJob(inputHash, duration, paymentWei);
            console.log(`   Transaction: ${postTx.hash}`);
            const receipt = await postTx.wait();

            // Get job ID from event
            let jobId = null;
            for (const log of receipt.logs) {
                try {
                    const parsed = this.protocol.interface.parseLog(log);
                    if (parsed.name === "JobPosted") {
                        jobId = parsed.args.jobId;
                        break;
                    }
                } catch (e) {
                    // Not our event
                }
            }

            if (!jobId) {
                // Fallback: get next job ID - 1
                jobId = (await this.protocol.nextJobId()) - 1n;
            }

            console.log(`✅ Job posted successfully!`);
            console.log(`   Job ID: ${jobId}\n`);

            return jobId;
        } catch (error) {
            console.error(`❌ Job posting failed: ${error.message}`);
            return null;
        }
    }

    async monitorJob(jobId, autoComplete = true) {
        console.log("=".repeat(60));
        console.log(`MONITORING JOB #${jobId}`);
        console.log("=".repeat(60) + "\n");

        let lastStatus = -1;
        const startTime = Date.now();
        const maxWaitTime = 300000; // 5 minutes

        while (true) {
            try {
                const job = await this.protocol.getJob(jobId);

                if (job.status !== lastStatus) {
                    lastStatus = job.status;
                    const statusNames = ["Posted", "Accepted", "ProofSubmitted", "Completed", "Disputed", "Cancelled"];
                    console.log(`\n📊 Status Update: ${statusNames[job.status]}`);

                    if (job.status === 0) {
                        console.log("   ⏳ Waiting for provider to accept...");
                    } else if (job.status === 1) {
                        console.log(`   ✅ Accepted by: ${job.provider}`);
                        console.log(`   ⏳ Waiting for proof submission...`);
                    } else if (job.status === 2) {
                        console.log(`   ✅ Proof submitted`);
                        console.log(`   Result Hash: ${job.resultHash}`);

                        if (autoComplete) {
                            console.log(`\n   🔄 Auto-completing job...`);
                            await this.completeJob(jobId);
                        } else {
                            console.log(`\n   ℹ️  Job ready for completion`);
                            console.log(`   Run: node submit_job.js complete ${jobId}`);
                            break;
                        }
                    } else if (job.status === 3) {
                        console.log(`   ✅ Job completed!`);
                        console.log(`   Payment released: ${ethers.formatEther(job.payment)} GST`);
                        console.log(`   Provider: ${job.provider}`);
                        break;
                    } else if (job.status === 4 || job.status === 5) {
                        console.log(`   ⚠️  Job ${statusNames[job.status].toLowerCase()}`);
                        break;
                    }
                }

                // Timeout check
                if (Date.now() - startTime > maxWaitTime) {
                    console.log(`\n⏱️  Monitoring timeout (5 minutes)`);
                    console.log(`   Current status: ${["Posted", "Accepted", "ProofSubmitted", "Completed", "Disputed", "Cancelled"][job.status]}`);
                    break;
                }

                // Wait before next check
                await new Promise(resolve => setTimeout(resolve, 3000));
            } catch (error) {
                if (error.message.includes("invalid opcode")) {
                    console.log("⚠️  Blockchain not mining, waiting...");
                    await new Promise(resolve => setTimeout(resolve, 5000));
                } else {
                    console.error(`Error monitoring job: ${error.message}`);
                    break;
                }
            }
        }

        console.log("\n" + "=".repeat(60));
        console.log("MONITORING COMPLETE");
        console.log("=".repeat(60) + "\n");
    }

    async completeJob(jobId) {
        console.log(`\n✅ Completing job #${jobId}...`);

        try {
            const tx = await this.protocol.completeJob(jobId);
            console.log(`   Transaction: ${tx.hash}`);
            await tx.wait();
            console.log("   ✅ Job completed successfully");
        } catch (error) {
            console.error(`   ❌ Failed to complete job: ${error.message}`);
        }
    }

    async cancelJob(jobId) {
        console.log(`\n🚫 Cancelling job #${jobId}...`);

        try {
            const tx = await this.protocol.cancelJob(jobId);
            console.log(`   Transaction: ${tx.hash}`);
            await tx.wait();
            console.log("   ✅ Job cancelled, payment refunded");
        } catch (error) {
            console.error(`   ❌ Failed to cancel job: ${error.message}`);
        }
    }
}

// Export the class
export { JobSubmitter };

// Main execution if run directly

if (process.argv[1] === fileURLToPath(import.meta.url)) {
    // CLI Interface
    async function main() {
        const args = process.argv.slice(2);

        if (args.length === 0) {
            console.log("Usage:");
            console.log("  node submit_job.js submit <input_data> <duration_hours> <payment_gst>");
            console.log("  node submit_job.js monitor <job_id> [auto_complete]");
            console.log("  node submit_job.js complete <job_id>");
            console.log("  node submit_job.js cancel <job_id>");
            console.log("\nExamples:");
            console.log("  node submit_job.js submit \"train model X\" 2 50");
            console.log("  node submit_job.js monitor 1 true");
            console.log("  node submit_job.js complete 1");
            process.exit(0);
        }

        const submitter = new JobSubmitter();
        await submitter.initialize();

        const command = args[0];

        if (command === "submit") {
            const inputData = args[1] || "AI training job";
            const duration = parseInt(args[2]) || 1;
            const payment = parseFloat(args[3]) || 10;

            const jobId = await submitter.submitJob({ data: inputData, timestamp: Date.now() }, duration, payment);

            if (jobId !== null) {
                // Auto-monitor
                await submitter.monitorJob(jobId, true);
            }
        } else if (command === "monitor") {
            const jobId = BigInt(args[1]);
            const autoComplete = args[2] !== "false";
            await submitter.monitorJob(jobId, autoComplete);
        } else if (command === "complete") {
            const jobId = BigInt(args[1]);
            await submitter.completeJob(jobId);
        } else if (command === "cancel") {
            const jobId = BigInt(args[1]);
            await submitter.cancelJob(jobId);
        } else {
            console.error(`Unknown command: ${command}`);
            process.exit(1);
        }
    }

    main().catch((error) => {
        console.error("\n❌ Error:", error);
        process.exit(1);
    });
}
