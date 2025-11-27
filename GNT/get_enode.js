import { ethers } from "ethers";

async function main() {
    const provider = new ethers.JsonRpcProvider("http://127.0.0.1:8546");
    const nodeInfo = await provider.send("admin_nodeInfo", []);
    console.log(nodeInfo.enode);
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
