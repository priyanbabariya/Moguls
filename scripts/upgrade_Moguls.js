const { ethers, upgrades } = require("hardhat");
require("dotenv").config();

async function main() {
    const proxyAddress = process.env.MOGULS_CONTRACT_ADDRESS;
    const Moguls = await ethers.getContractFactory("Moguls");
    const moguls = await upgrades.upgradeProxy(proxyAddress, Moguls);

    await moguls.waitForDeployment();

    console.log("Contract deployed at:", moguls.target);
}

main().catch((error) => {
    console.error(error);
    process.exit(1);
});
