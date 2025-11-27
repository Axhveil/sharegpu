import hre from "hardhat";

async function main() {
    console.log("Starting deployment...");
    if (!hre.ethers) {
        throw new Error("hre.ethers is undefined");
    }
    const [deployer] = await hre.ethers.getSigners();

    console.log("Deploying contracts with the account:", deployer.address);

    const GpuShareToken = await hre.ethers.getContractFactory("GpuShareToken");
    const token = await GpuShareToken.deploy();

    await token.waitForDeployment();

    console.log("GpuShareToken deployed to:", await token.getAddress());

    // Verify balance
    const balance = await token.balanceOf(deployer.address);
    console.log("Deployer balance:", balance.toString());
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
