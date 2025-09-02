const { expect } = require("chai");
const { ethers } = require("hardhat");

//部署TestToken合约
describe("TestToken", function () {
  let TestToken;
  let testToken;
  let owner;
  let addr1;
  let addr2;
  let addrs;

  beforeEach(async function () {
    [owner, addr1, addr2, ...addrs] = await ethers.getSigners();

    TestToken = await ethers.getContractFactory("TestToken");
    testToken = await TestToken.deploy("TestToken", "TTK", 50000);
    await testToken.waitForDeployment();

    TestToken1 = await ethers.getContractFactory("TestToken");
    testToken1 = await TestToken1.deploy("TestToken2", "TTK2", 50000);
    await testToken1.waitForDeployment();

   //部署AMM合约
   const AMM = await ethers.getContractFactory("CPAMM");
   amm = await AMM.deploy(testToken.getAddress(), testToken1.getAddress());
   await amm.waitForDeployment();
  });

  it("应该正确设置代币名称和符号", async function () {

    await testToken.approve(amm.getAddress(), 5000);
    await testToken1.approve(amm.getAddress(), 5000);

    await amm.addLiquidity(100, 400);
    const totalSupply = await amm.getTotalSupply();
    console.log("AMM合约总供应量:", totalSupply)

  });

});
