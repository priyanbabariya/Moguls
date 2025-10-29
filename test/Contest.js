const {expect} = require("chai");
const { ethers , upgrades } = require('hardhat');
require("dotenv").config();

describe("Contest" , function() {

    let contestContract;
    beforeEach(async () => {
        const Moguls = await ethers.getContractFactory("Moguls");
        let moguls = await upgrades.deployProxy(Moguls , [3] , {initializer: "initializer_fun"});
        await moguls.waitForDeployment();

        const Contest = await ethers.getContractFactory("Contest");
        contestContract = await upgrades.deployProxy(Contest , [moguls.target] , {initializer: "initializer_fun"});

        await contestContract.waitForDeployment();

        console.log("contract deployed on : " , contestContract.target);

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
        const contest = await contestContract.getContest(0);

        expect(contest).to.eql(contestExpect);

    })

    it("should add user into contestant" , async () => {
        const block = await ethers.provider.getBlock('latest');
        await contestContract.createContest(10 ,  ethers.parseEther("10") , 1 , block.timestamp + 26400 ,  block.timestamp + 86400 , "slug");
        await contestContract.connect(user).addUser(user.address , 0 , {value: ethers.parseEther("10")});
        const contest = await contestContract.getContest(0);
        expect(contest[1][0]).to.eql(user.address);
    })


    it("should distribute winning fee" , async () => {

        const block = await ethers.provider.getBlock('latest');
        await contestContract.createContest(2 ,  ethers.parseEther("10") , 1 , block.timestamp + 10 ,  block.timestamp + 15 , "slug");

        await contestContract.connect(player1).addUser(player1.address , 0 , {value: ethers.parseEther("10")});
        await contestContract.connect(player2).addUser(player2.address , 0 , {value: ethers.parseEther("10")});
        await contestContract.connect(player3).addUser(player3.address , 0 , {value: ethers.parseEther("10")});
        await contestContract.connect(player4).addUser(player4.address , 0 , {value: ethers.parseEther("10")});

        const player1Balance = await ethers.provider.getBalance(player1.address);
        const player2Balance = await ethers.provider.getBalance(player2.address);

        await new Promise(resolve => setTimeout(resolve , 20100))
        await contestContract.contestEnded(0);

        await contestContract.distributeWinningFee(0 , [player1.address , player2.address]);

        const finalPlayer1Balance = await ethers.provider.getBalance(player1.address);
        const finalPlayer2Balance = await ethers.provider.getBalance(player2.address);
        
        expect(finalPlayer1Balance).to.eql(player1Balance + ethers.parseEther("19.4"))
        expect(finalPlayer2Balance).to.eql(player2Balance + ethers.parseEther("19.4"))
        
    })


    it("should refund entry fee" , async () => {        
        const block = await ethers.provider.getBlock('latest');
        await contestContract.createContest(2 ,  ethers.parseEther("10") , 1 , block.timestamp + 20 ,  block.timestamp + 86400 , "slug");
        await contestContract.connect(player1).addUser(player1.address , 0 , {value: ethers.parseEther("10")});
        await contestContract.connect(player2).addUser(player2.address , 0 , {value: ethers.parseEther("10")});
        await contestContract.connect(player3).addUser(player3.address , 0 , {value: ethers.parseEther("10")});
        await contestContract.connect(player4).addUser(player4.address , 0 , {value: ethers.parseEther("10")});

        const player1Balance = await ethers.provider.getBalance(player1.address);
        const player2Balance = await ethers.provider.getBalance(player2.address);
        const player3Balance = await ethers.provider.getBalance(player3.address);
        const player4Balance = await ethers.provider.getBalance(player4.address);

        await new Promise(resolve => setTimeout(resolve , 20100))

        await contestContract.refundMoney(0);

        const finalPlayer1Balance = await ethers.provider.getBalance(player1.address);
        const finalPlayer2Balance = await ethers.provider.getBalance(player2.address);
        const finalPlayer3Balance = await ethers.provider.getBalance(player3.address);
        const finalPlayer4Balance = await ethers.provider.getBalance(player4.address);

        expect(finalPlayer1Balance).to.eql(player1Balance + ethers.parseEther("10"))
        expect(finalPlayer2Balance).to.eql(player2Balance + ethers.parseEther("10"))
        expect(finalPlayer3Balance).to.eql(player3Balance + ethers.parseEther("10"))
        expect(finalPlayer4Balance).to.eql(player4Balance + ethers.parseEther("10"))
    })

      it("should update contest" , async () => {
        const block = await ethers.provider.getBlock('latest');
        await contestContract.createContest(2 ,  ethers.parseEther("10") , 1 , block.timestamp + 20 ,  block.timestamp + 86400 , "slug");

        await contestContract.connect(player1).addUser(player1.address , 0 , {value: ethers.parseEther("10")});
        await contestContract.connect(player2).addUser(player2.address , 0 , {value: ethers.parseEther("10")});
        await contestContract.connect(player3).addUser(player3.address , 0 , {value: ethers.parseEther("10")});
        await contestContract.connect(player4).addUser(player4.address , 0 , {value: ethers.parseEther("10")});

        const contestData = await contestContract.getContest(0);
        await contestContract.updateContest(0, 10 , ethers.parseEther("20") , 1 ,contestData.contestStartTime ,contestData.contestEndTime, "hello world");

        const contestUpdatedData = await contestContract.getContest(0);

        expect(contestUpdatedData[3]).to.eql(ethers.parseEther("20"));
        expect(contestUpdatedData[7]).to.eql("hello world");
        expect(contestUpdatedData[8]).to.eql(ethers.toBigInt(0));

    })

})
