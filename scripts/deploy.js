const { ethers, upgrades } = require("hardhat");

async function main() {
    
    const Moguls = await ethers.getContractFactory("Moguls");
    const moguls = await upgrades.deployProxy(Moguls , [3] , {initializer: "initializer_fun"});

    await moguls.waitForDeployment();

    console.log("Moguls Contract Deployed at : " , moguls.target);

    const Contest = await ethers.getContractFactory("Contest");
    const contest = await upgrades.deployProxy(Contest , [moguls.target] , {initializer: "initializer_fun"});

    await contest.waitForDeployment();

    console.log("Contest Contract Deployed at : "  , contest.target);
}

main().catch((err) => {
    console.log(err);
    process.exit(1);
})
