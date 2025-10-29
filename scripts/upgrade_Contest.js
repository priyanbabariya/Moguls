const { ethers, upgrades } = require("hardhat");
require("dotenv").config();

async function main() {
    const PROXY_CONTRACT_ADDRESS = process.env.CONTEST_CONTRACT_ADDRESS;
    const NewContract = await ethers.getContractFactory("Contest");
    const contest = await upgrades.upgradeProxy(PROXY_CONTRACT_ADDRESS, NewContract);
    await contest.waitForDeployment();

    console.log("Contest deployed at:", contest.target);
}

main().catch((error) => {
    console.error(error);
    process.exit(1);
});
