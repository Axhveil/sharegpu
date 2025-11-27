// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title GpuRentProtocol
 * @dev Decentralized GPU rental marketplace with escrow and proof verification
 */
contract GpuRentProtocol is Ownable {
    IERC20 public paymentToken;

    struct Provider {
        address providerAddress;
        string gpuSpecs;
        uint256 pricePerHour;
        bool isActive;
        uint256 totalJobsCompleted;
    }

    struct Job {
        uint256 jobId;
        address requester;
        address provider;
        string inputDataHash;
        uint256 payment;
        uint256 startTime;
        uint256 duration;
        JobStatus status;
        string resultHash;
    }

    enum JobStatus {
        Posted,
        Accepted,
        ProofSubmitted,
        Completed,
        Disputed,
        Cancelled
    }

    // State variables
    uint256 public nextJobId;
    mapping(address => Provider) public providers;
    mapping(uint256 => Job) public jobs;
    mapping(address => uint256[]) public providerJobs;
    mapping(address => uint256[]) public requesterJobs;

    // Events
    event ProviderRegistered(address indexed provider, string gpuSpecs, uint256 pricePerHour);
    event ProviderUpdated(address indexed provider, string gpuSpecs, uint256 pricePerHour);
    event JobPosted(uint256 indexed jobId, address indexed requester, uint256 payment);
    event JobAccepted(uint256 indexed jobId, address indexed provider);
    event ProofSubmitted(uint256 indexed jobId, string resultHash);
    event JobCompleted(uint256 indexed jobId);
    event JobCancelled(uint256 indexed jobId);

    constructor(address _paymentToken) Ownable(msg.sender) {
        paymentToken = IERC20(_paymentToken);
        nextJobId = 1;
    }

    /**
     * @dev Register as a GPU provider
     * @param _gpuSpecs GPU specifications (JSON string)
     * @param _pricePerHour Price per hour in payment tokens
     */
    function registerProvider(string memory _gpuSpecs, uint256 _pricePerHour) external {
        require(_pricePerHour > 0, "Price must be greater than 0");
        require(bytes(_gpuSpecs).length > 0, "GPU specs required");

        providers[msg.sender] = Provider({
            providerAddress: msg.sender,
            gpuSpecs: _gpuSpecs,
            pricePerHour: _pricePerHour,
            isActive: true,
            totalJobsCompleted: 0
        });

        emit ProviderRegistered(msg.sender, _gpuSpecs, _pricePerHour);
    }

    /**
     * @dev Update provider information
     * @param _gpuSpecs Updated GPU specifications
     * @param _pricePerHour Updated price per hour
     */
    function updateProvider(string memory _gpuSpecs, uint256 _pricePerHour) external {
        require(providers[msg.sender].providerAddress != address(0), "Provider not registered");
        require(_pricePerHour > 0, "Price must be greater than 0");

        providers[msg.sender].gpuSpecs = _gpuSpecs;
        providers[msg.sender].pricePerHour = _pricePerHour;

        emit ProviderUpdated(msg.sender, _gpuSpecs, _pricePerHour);
    }

    /**
     * @dev Deactivate provider
     */
    function deactivateProvider() external {
        require(providers[msg.sender].providerAddress != address(0), "Provider not registered");
        providers[msg.sender].isActive = false;
    }

    /**
     * @dev Activate provider
     */
    function activateProvider() external {
        require(providers[msg.sender].providerAddress != address(0), "Provider not registered");
        providers[msg.sender].isActive = true;
    }

    /**
     * @dev Post a new job
     * @param _inputDataHash Hash of the input data
     * @param _duration Job duration in hours
     * @param _payment Total payment amount
     */
    function postJob(string memory _inputDataHash, uint256 _duration, uint256 _payment) external returns (uint256) {
        require(_duration > 0, "Duration must be greater than 0");
        require(_payment > 0, "Payment must be greater than 0");
        require(bytes(_inputDataHash).length > 0, "Input data hash required");

        // Transfer payment to contract (escrow)
        require(paymentToken.transferFrom(msg.sender, address(this), _payment), "Payment transfer failed");

        uint256 jobId = nextJobId++;

        jobs[jobId] = Job({
            jobId: jobId,
            requester: msg.sender,
            provider: address(0),
            inputDataHash: _inputDataHash,
            payment: _payment,
            startTime: 0,
            duration: _duration,
            status: JobStatus.Posted,
            resultHash: ""
        });

        requesterJobs[msg.sender].push(jobId);

        emit JobPosted(jobId, msg.sender, _payment);

        return jobId;
    }

    /**
     * @dev Accept a job as a provider
     * @param _jobId Job ID to accept
     */
    function acceptJob(uint256 _jobId) external {
        Job storage job = jobs[_jobId];
        require(job.status == JobStatus.Posted, "Job not available");
        require(providers[msg.sender].isActive, "Provider not active");
        require(providers[msg.sender].providerAddress != address(0), "Provider not registered");

        job.provider = msg.sender;
        job.status = JobStatus.Accepted;
        job.startTime = block.timestamp;

        providerJobs[msg.sender].push(_jobId);

        emit JobAccepted(_jobId, msg.sender);
    }

    /**
     * @dev Submit proof of work completion
     * @param _jobId Job ID
     * @param _resultHash Hash of the result data
     */
    function submitProof(uint256 _jobId, string memory _resultHash) external {
        Job storage job = jobs[_jobId];
        require(job.status == JobStatus.Accepted, "Job not in accepted state");
        require(job.provider == msg.sender, "Only assigned provider can submit proof");
        require(bytes(_resultHash).length > 0, "Result hash required");

        job.resultHash = _resultHash;
        job.status = JobStatus.ProofSubmitted;

        emit ProofSubmitted(_jobId, _resultHash);
    }

    /**
     * @dev Complete job and release payment
     * @param _jobId Job ID
     */
    function completeJob(uint256 _jobId) external {
        Job storage job = jobs[_jobId];
        require(job.status == JobStatus.ProofSubmitted, "Proof not submitted");
        require(job.requester == msg.sender, "Only requester can complete job");

        job.status = JobStatus.Completed;

        // Release payment to provider
        require(paymentToken.transfer(job.provider, job.payment), "Payment transfer failed");

        // Update provider stats
        providers[job.provider].totalJobsCompleted++;

        emit JobCompleted(_jobId);
    }

    /**
     * @dev Cancel a job (only if not accepted)
     * @param _jobId Job ID
     */
    function cancelJob(uint256 _jobId) external {
        Job storage job = jobs[_jobId];
        require(job.requester == msg.sender, "Only requester can cancel");
        require(job.status == JobStatus.Posted, "Job already accepted");

        job.status = JobStatus.Cancelled;

        // Refund payment to requester
        require(paymentToken.transfer(job.requester, job.payment), "Refund transfer failed");

        emit JobCancelled(_jobId);
    }

    /**
     * @dev Get provider details
     * @param _provider Provider address
     */
    function getProvider(address _provider) external view returns (Provider memory) {
        return providers[_provider];
    }

    /**
     * @dev Get job details
     * @param _jobId Job ID
     */
    function getJob(uint256 _jobId) external view returns (Job memory) {
        return jobs[_jobId];
    }

    /**
     * @dev Get jobs for a provider
     * @param _provider Provider address
     */
    function getProviderJobs(address _provider) external view returns (uint256[] memory) {
        return providerJobs[_provider];
    }

    /**
     * @dev Get jobs for a requester
     * @param _requester Requester address
     */
    function getRequesterJobs(address _requester) external view returns (uint256[] memory) {
        return requesterJobs[_requester];
    }
}
