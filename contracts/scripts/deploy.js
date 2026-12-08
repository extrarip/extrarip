// Deploys the Press Pass and the Front Page.
//   TOKEN_CA=0x... EDITOR_ADDRESS=0x... MIN_BID=4000 npx hardhat run scripts/deploy.js --network bsc
// On bscTestnet without TOKEN_CA it first deploys a test token (MockExtra) with a public faucet.
const { ethers, network } = require("hardhat");

async function main() {
  const [me] = await ethers.getSigners();
  console.log(`network ${network.name}, deployer ${me.address}, balance ${ethers.formatEther(await ethers.provider.getBalance(me))} BNB`);
  let token = process.env.TOKEN_CA;
  if (!token) {
    if (network.name === "bsc") throw new Error("Set TOKEN_CA to the real $XRA address (0x4230d81dcE4A3Cc06f991051539b0256C1DFD6D8) for mainnet");
    const t = await (await ethers.getContractFactory("MockExtra")).deploy();
    await t.waitForDeployment();
    token = await t.getAddress();
    console.log("MockExtra (test token)", token);
  }
  const editor = process.env.EDITOR_ADDRESS || me.address;
  const minBid = ethers.parseEther(process.env.MIN_BID || "4000");

  const pass = await (await ethers.getContractFactory("ExtraPressPass")).deploy(token);
  await pass.waitForDeployment();
  const passAddr = await pass.getAddress();
  const front = await (await ethers.getContractFactory("ExtraFrontPage")).deploy(token, passAddr, editor, minBid);
  await front.waitForDeployment();
  const frontAddr = await front.getAddress();

  console.log(`\nDeployed addresses:\nTOKEN_CA=${token}\nPRESS_CA=${passAddr}\nFRONT_CA=${frontAddr}\nCHAIN_ID=${network.config.chainId || 31337}`);
  console.log(`\nVerify on BscScan:\nnpx hardhat verify --network ${network.name} ${passAddr} ${token}\nnpx hardhat verify --network ${network.name} ${frontAddr} ${token} ${passAddr} ${editor} ${minBid}`);
}

main().catch((e) => { console.error(e); process.exit(1); });
