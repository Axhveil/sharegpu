import { ethers } from "ethers";
import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

async function main() {
    const provider = new ethers.JsonRpcProvider("http://127.0.0.1:8545");
    // Unlock account
    const passwordPath = path.join(__dirname, "../password_clean.txt");
    const password = fs.readFileSync(passwordPath, "utf8").trim();

    // We need to use send method for personal_unlockAccount
    const accounts = await provider.listAccounts();
    if (accounts.length === 0) throw new Error("No accounts found");

    const account = accounts[0].address;
    console.log("Unlocking account:", account);

    const unlocked = await provider.send("personal_unlockAccount", [account, password, 3600]);
    console.log("Account unlocked:", unlocked);
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
