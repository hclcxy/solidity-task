const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("MemeToken", function () {
  let MemeToken;
  let memeToken;
  let owner;
  let addr1;
  let addr2;
  let addrs;
  let uniswapRouter;
  let uniswapFactory;
  const INITIAL_LIQUIDITY_ETH = ethers.parseEther("10"); // 10 ETH
  const INITIAL_LIQUIDITY_TOKENS = ethers.parseEther("1000000"); // 100万代币

  // 部署合约前的准备工作
  beforeEach(async function () {
    // Sepolia 测试网
    // 获取账户
    [owner, addr1, addr2, ...addrs] = await ethers.getSigners();

    //部署TestToken合约
    TestToken = await ethers.getContractFactory("TestToken");
    testToken = await TestToken.deploy(  
      "TestToken",
      "TTK",
      50000
    );
    await testToken.waitForDeployment();

    // 部署 MemeToken 合约
    MemeToken = await ethers.getContractFactory("MemeToken");
    memeToken = await MemeToken.deploy(
      "MemeToken",
      "MMT",
      1000000000, // 10亿总供应量
      addr1.address, // 营销钱包
      addr2.address  // 流动性钱包
    );
    await memeToken.waitForDeployment();

    //部署AMM合约
      // 部署 MemeToken 合约
    AMM = await ethers.getContractFactory("CPAMM");
    amm = await AMM.deploy(
      memeToken.getAddress(),
      testToken.getAddress()
    );
    await amm.waitForDeployment();

    //console.log("MemeToken合约地址:",(await memeToken.getAddress()).toString());
  });

  describe("部署", function () {
    it("应该正确设置代币名称和符号", async function () {
      expect(await memeToken.name()).to.equal("MemeToken");
      expect(await memeToken.symbol()).to.equal("MMT");
    });

    it("应该将全部代币分配给部署者", async function () {
      const ownerBalance = await memeToken.balanceOf(owner.address);
      expect(ownerBalance).to.equal(ethers.parseEther("1000000000"));
    });

    it("应该正确设置初始参数", async function () {
      expect(await memeToken.taxFee()).to.equal(5);
      expect(await memeToken.maxTxAmount()).to.equal(ethers.parseEther("10000000")); // 1% of 1B
      expect(await memeToken.maxHoldAmount()).to.equal(ethers.parseEther("20000000")); // 2% of 1B
    });
  });

  describe("交易限制", function () {
    it("应该禁止在交易开启前转账", async function () {
      await expect(
        memeToken.transfer(addr2.address, ethers.parseEther("100"))
      ).to.be.revertedWith("Trading is not enabled yet");
    });

    it("应该允许所有者开启交易", async function () {
      await memeToken.enableTrading();
      expect(await memeToken.tradingEnabled()).to.equal(true);
    });

    it("应该遵守最大交易量限制", async function () {
      await memeToken.enableTrading();
      
      // 尝试超过最大交易量
      await expect(
        memeToken.transfer(addr1.address, ethers.parseEther("10000001"))
      ).to.be.revertedWith("Transfer amount exceeds the maxTxAmount");
    });
  });

  describe("代币税", function () {
      it("应该允许所有者调整税率", async function () {
      await memeToken.setTaxFee(10);
      expect(await memeToken.taxFee()).to.equal(10);
      
      // 尝试设置超过最大税率
      await expect(memeToken.setTaxFee(11)).to.be.revertedWith("Tax fee too high");
    });

    });
      describe("流动性功能", function () {

        it("添加流动性", async function () {

          await testToken.approve(amm.getAddress(), 5000);
          await memeToken.approve(amm.getAddress(), 5000);

          await amm.addLiquidity(100, 400);
          const totalSupply = await amm.totalSupply();
          console.log("AMM合约总供应量:", totalSupply );


          //移除流动性
          await amm.removeLiquidity(200);
          const totalSupplyAfter = await amm.totalSupply();
          console.log("移除流动性后AMM合约总供应量:", totalSupplyAfter );

      });

  });
  
  });



