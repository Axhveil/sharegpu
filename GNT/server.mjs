import express from 'express';
import path from 'path';
import { fileURLToPath } from 'url';
import { GPUWorker } from './worker.mjs';
import { JobSubmitter } from './submit_job.mjs';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
const port = 3000;

// Serve static files
app.use(express.static('public'));
app.use(express.json());

// Worker instance
const worker = new GPUWorker();
let workerStatus = 'stopped'; // stopped, starting, running, stopping

// Job Submitter instance (for requester API)
const submitter = new JobSubmitter();
let submitterInitialized = false;

async function getSubmitter() {
    if (!submitterInitialized) {
        await submitter.initialize();
        submitterInitialized = true;
    }
    return submitter;
}

// API Endpoints

// Get status
app.get('/api/status', async (req, res) => {
    const status = {
        status: workerStatus,
        isRegistered: worker.isRegistered,
        activeJobs: Array.from(worker.activeJobs.entries()),
        wallet: worker.signer ? worker.signer.address : null,
        balance: worker.signer ? await worker.provider.getBalance(worker.signer.address).then(b => b.toString()) : '0'
    };
    res.json(status);
});

// Start worker
app.post('/api/start', async (req, res) => {
    if (workerStatus === 'running' || workerStatus === 'starting') {
        return res.status(400).json({ error: 'Worker already running' });
    }

    workerStatus = 'starting';
    try {
        // Run in background
        worker.start().then(() => {
            workerStatus = 'running';
        }).catch(err => {
            console.error("Worker failed:", err);
            workerStatus = 'stopped';
        });

        res.json({ message: 'Worker starting...' });
    } catch (error) {
        workerStatus = 'stopped';
        res.status(500).json({ error: error.message });
    }
});

// Stop worker
app.post('/api/stop', (req, res) => {
    if (workerStatus === 'stopped') {
        return res.status(400).json({ error: 'Worker already stopped' });
    }

    workerStatus = 'stopping';
    worker.stop();
    workerStatus = 'stopped';
    res.json({ message: 'Worker stopped' });
});

// --- Requester API ---

app.post('/api/job', async (req, res) => {
    try {
        const { prompt, duration, payment } = req.body;
        const sub = await getSubmitter();

        // Submit job
        const jobId = await sub.submitJob({ data: prompt, timestamp: Date.now() }, parseInt(duration), parseFloat(payment));

        if (jobId === null) throw new Error("Failed to submit job");

        res.json({ jobId: jobId.toString() });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

app.get('/api/job/:id', async (req, res) => {
    try {
        const jobId = req.params.id;
        const sub = await getSubmitter();

        const job = await sub.protocol.getJob(jobId);

        res.json({
            status: Number(job.status),
            resultHash: job.resultHash,
            provider: job.provider,
            prompt: "AI Task" // In a real app, we'd fetch the input data from IPFS
        });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

app.listen(port, () => {
    console.log(`Dashboard running at http://localhost:${port}`);
});
