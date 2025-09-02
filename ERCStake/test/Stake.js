const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("MemeToken", function () {

  // 部署合约前的准备工作
  beforeEach(async function () {
    // Sepolia 测试网
    // 获取账户
    [owner, addr1, addr2, ...addrs] = await ethers.getSigners();

    //部署TestToken1---stateToken合约
    TestToken1 = await ethers.getContractFactory("TestToken");
    testToken1 = await TestToken1.deploy(  
      "TestToken1",
      "TTK",
      50000
    );
    await testToken1.waitForDeployment();
    //部署TestToken2---rewardToken合约
    TestToken2 = await ethers.getContractFactory("TestToken");
    testToken2 = await TestToken2.deploy(  
      "TestToken2",
      "TTK2",
      50000
    );
    await testToken2.waitForDeployment();

    //部署质押合约
    Stake = await ethers.getContractFactory("StakingRewards");
    stake = await Stake.deploy(testToken1.getAddress(), testToken2.getAddress());
    await stake.waitForDeployment();

    //console.log("MemeToken合约地址:",(await memeToken.getAddress()).toString());
  });

  describe("验证", function () {
    it("验证质押", async function () {

      //token1  账户1  mint500
      await testToken1.mint(addr1.address, 500);
      expect(await testToken1.balanceOf(addr1.address)).to.equal(500);

      //设置挖矿时间
      await stake.setRewardsDuration(500); // 500S

      //转入rewardToken
      await testToken2.mint(stake.getAddress(), ethers.parseEther("1000"));
      expect(await testToken2.balanceOf(stake.getAddress())).to.equal(ethers.parseEther("1000"));

      //设置rewardToken总数量
      await stake.notifyRewardAmount(ethers.parseEther("1000"));

      //用户token质押到合约
      await testToken1.connect(owner).approve(stake.getAddress(), 500);
      await testToken1.connect(addr1).approve(stake.getAddress(), 500);
      console.log("账户1质押前token1余额:", (await testToken1.balanceOf(addr1.address)).toString());

      //质押120token
      await stake.connect(addr1).stake(120);
      //打印token1账户1
      console.log("账户1质押后token1余额:", (await testToken1.balanceOf(addr1.address)).toString());
    
      expect(await stake.balanceOf(addr1.address)).to.equal(120);
      //等待20S
      await new Promise((resolve) => setTimeout(resolve, 21000));
    
      //用户提取奖励
      await stake.connect(addr1).getReward();
      const addr1Balance = await testToken2.balanceOf(addr1.address);
      console.log("账户1奖励:", addr1Balance.toString());

    });


  });
  
 });



