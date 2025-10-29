const { expect } = require('chai')
const { ethers , upgrades } = require('hardhat');
require("dotenv").config();

describe("Moguls" , function () {

    let moguls;
    let owner;
    let user;
    let player1;
    let player2;
    let player3;
    let player4;

    beforeEach(async () => {
        const Moguls = await ethers.getContractFactory("Moguls");
        moguls = await upgrades.deployProxy(Moguls , [3] , {initializer: "initializer_fun"});
        await moguls.waitForDeployment();
        const Contest = await ethers.getContractFactory("Contest");
        contestContract = await upgrades.deployProxy(Contest , [moguls.target] , {initializer: "initializer_fun"});

        await contestContract.waitForDeployment();

        [owner , user , player1 , player2 , player3 , player4] = await ethers.getSigners();
    })
    it("should create contest" , async () => {
        const block = await ethers.provider.getBlock('latest');
        const contestExpect = [
            ethers.toBigInt(0),
            [],
            ethers.toBigInt(10),
            ethers.parseEther("10"),
            ethers.toBigInt(1),
            ethers.toBigInt(block.timestamp + 26400),
            ethers.toBigInt(block.timestamp + 86400),
            "slug",
            ethers.toBigInt(0)
        ]

        await contestContract.createContest(10 ,  ethers.parseEther("10") , 1 , block.timestamp + 26400 ,  block.timestamp + 86400 , "slug");
        const contest = await moguls.getContestData(0);

        expect(contest).to.eql(contestExpect);
    })

    it("should change platform fee" , async () => {
        await moguls.changePlatformFee(5 , contestContract.target);
        const platformFee = await moguls.getPlatformFee();
        expect(platformFee).to.eql(ethers.toBigInt(5));
    })

})
