import { network } from "hardhat";

async function main() {
  const { ethers } = await network.connect();
  const [deployer] = await ethers.getSigners();
  
  const saleAddress = "0xf92eea523B39f65fa775DDFd4a67643D403d06CA";
  const KaanXSale = await ethers.getContractFactory("KaanXSale");
  const sale = KaanXSale.attach(saleAddress);
  
  const tx = await sale.setSaleActive(true);
  await tx.wait();
  console.log("✅ KAANX Sale activated! Tx:", tx.hash);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
