import solc from "solc";
import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const contractPath = path.join(__dirname, "../contracts/GpuRentProtocol.sol");
const source = fs.readFileSync(contractPath, "utf8");

const input = {
    language: "Solidity",
    sources: {
        "GpuRentProtocol.sol": {
            content: source,
        },
    },
    settings: {
        evmVersion: "paris",
        outputSelection: {
            "*": {
                "*": ["*"],
            },
        },
    },
};

function findImports(importPath) {
    if (importPath.startsWith("@openzeppelin")) {
        const nodeModulesPath = path.join(__dirname, "../node_modules", importPath);
        if (fs.existsSync(nodeModulesPath)) {
            return { contents: fs.readFileSync(nodeModulesPath, "utf8") };
        }
    }
    return { error: "File not found" };
}

const output = JSON.parse(solc.compile(JSON.stringify(input), { import: findImports }));

if (output.errors) {
    output.errors.forEach((err) => {
        console.error(err.formattedMessage);
    });
    if (output.errors.some(e => e.severity === 'error')) {
        process.exit(1);
    }
}

const contract = output.contracts["GpuRentProtocol.sol"]["GpuRentProtocol"];
const artifact = {
    abi: contract.abi,
    bytecode: contract.evm.bytecode.object,
};

const artifactDir = path.join(__dirname, "../artifacts/contracts/GpuRentProtocol.sol");
if (!fs.existsSync(artifactDir)) {
    fs.mkdirSync(artifactDir, { recursive: true });
}

fs.writeFileSync(
    path.join(artifactDir, "GpuRentProtocol.json"),
    JSON.stringify(artifact, null, 2)
);

console.log("Compilation successful!");
