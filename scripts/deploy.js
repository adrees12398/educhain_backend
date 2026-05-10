const { ethers } = require("ethers");
const fs = require("fs");
const path = require("path");
require("dotenv").config();

async function main() {
  console.log("🚀 Deploying DegreeVerification contract to Polygon Amoy...");

  // RPC connection
  const provider = new ethers.JsonRpcProvider("https://rpc-amoy.polygon.technology");

  // Wallet from private key
  const privateKey = process.env.PRIVATE_KEY;
  if (!privateKey) {
    console.error("❌ PRIVATE_KEY not found in .env file!");
    process.exit(1);
  }

  const wallet = new ethers.Wallet(privateKey, provider);
  console.log("📮 Deploying with account:", wallet.address);

  const balance = await provider.getBalance(wallet.address);
  console.log("💰 Account balance:", ethers.formatEther(balance), "MATIC");

  if (balance === 0n) {
    console.error("❌ Account has no MATIC! Get test MATIC from: https://faucet.polygon.technology");
    process.exit(1);
  }

  // Load compiled contract
  const artifactPath = path.join(
    __dirname,
    "../artifacts/contracts/DegreeVerification.sol/DegreeVerification.json"
  );

  if (!fs.existsSync(artifactPath)) {
    console.error("❌ Compiled artifact not found. Run: npx hardhat compile");
    process.exit(1);
  }

  const artifact = JSON.parse(fs.readFileSync(artifactPath, "utf8"));

  // Deploy
  const factory = new ethers.ContractFactory(artifact.abi, artifact.bytecode, wallet);
  console.log("⏳ Deploying... (1-2 minute lag sakta hai)");

  const contract = await factory.deploy();
  console.log("⏳ Transaction sent! Waiting for confirmation...");
  console.log("🔗 Tx Hash:", contract.deploymentTransaction()?.hash);

  await contract.waitForDeployment();
  const address = await contract.getAddress();

  console.log("");
  console.log("✅ DegreeVerification deployed successfully!");
  console.log("📍 Contract Address:", address);
  console.log("🔍 Explorer: https://amoy.polygonscan.com/address/" + address);
  console.log("");
  console.log("══════════════════════════════════════════════════════════════");
  console.log("  blockchain_constants.dart mein yeh line update karo:");
  console.log("");
  console.log(`  static const String degreeVerificationContract = '${address}';`);
  console.log("══════════════════════════════════════════════════════════════");
}

main().catch((error) => {
  console.error("❌ Deployment failed:", error.message);
  process.exitCode = 1;
});
