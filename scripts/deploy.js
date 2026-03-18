import { network } from "hardhat";

async function main() {
  const { ethers } = await network.connect();
  const [deployer] = await ethers.getSigners();
  console.log("\n🏗️  Deploying KAANX ecosystem with account:", deployer.address);
  console.log("Balance:", ethers.formatEther(await ethers.provider.getBalance(deployer.address)), "ETH\n");

  // 1. MockUSDC
  const MockUSDC = await ethers.getContractFactory("MockUSDC");
  const usdc = await MockUSDC.deploy();
  await usdc.waitForDeployment();
  console.log("✅ MockUSDC deployed to:", await usdc.getAddress());

  // 2. KaanXToken
  const KaanXToken = await ethers.getContractFactory("KaanXToken");
  const kaanx = await KaanXToken.deploy(deployer.address);
  await kaanx.waitForDeployment();
  const kaanxAddress = await kaanx.getAddress();
  console.log("✅ KaanXToken deployed to:", kaanxAddress);

  // 3. KaanXSale
  const KaanXSale = await ethers.getContractFactory("KaanXSale");
  const sale = await KaanXSale.deploy(
    kaanxAddress,
    await usdc.getAddress(),
    deployer.address
  );
  await sale.waitForDeployment();
  const saleAddress = await sale.getAddress();
  console.log("✅ KaanXSale deployed to:", saleAddress);

  // 4. Transfer 3,600,000 KAANX (30%) to sale contract
  const saleAllocation = ethers.parseEther("3600000");
  await kaanx.transfer(saleAddress, saleAllocation);
  console.log("✅ 3,600,000 KAANX transferred to KaanXSale");

  // 5. Activate sale
  await sale.setSaleActive(true);
  console.log("✅ Sale activated!");

  console.log("\n" + "═".repeat(60));
  console.log("  🌿 KAANX — Tulum Cenote Land — Deployment Summary");
  console.log("═".repeat(60));
  console.log(`  Property:        Coastal Corridor, Tulum, Mexico`);
  console.log(`  Area:            3.07 hectares (30,791.84 m²)`);
  console.log(`  Certificate:     Parcelario #8228`);
  console.log(`  Feature:         Private Cenote + Sian Ka'an UNESCO`);
  console.log(`  Land Value:      $12,000,000 USD (ejidal-discounted)`);
  console.log(`  Total Supply:    12,000,000 KAANX (1 KAANX = $1)`);
  console.log(`  Public Sale:     3,600,000 KAANX @ $1 USDC each`);
  console.log("─".repeat(60));
  console.log(`  MockUSDC:        ${await usdc.getAddress()}`);
  console.log(`  KaanXToken:      ${kaanxAddress}`);
  console.log(`  KaanXSale:       ${saleAddress}`);
  console.log("═".repeat(60));
  console.log(`  Etherscan: https://sepolia.etherscan.io/address/${kaanxAddress}`);
  console.log("═".repeat(60) + "\n");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
