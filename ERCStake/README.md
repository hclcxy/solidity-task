# Sample Hardhat Project

This project demonstrates a basic Hardhat use case. It comes with a sample contract, a test for that contract, and a Hardhat Ignition module that deploys that contract.

Try running some of the following tasks:

```shell
npx hardhat help
npx hardhat test
REPORT_GAS=true npx hardhat test
npx hardhat node
npx hardhat test test/Memetoken.js
```

MemeToken 合约 — 部署与使用指南（简体中文）

1. 准备
 - 推荐使用 Hardhat 或 Truffle 进行部署。
 - 编译器 Solidity >=0.8.0。
 - 需要 UniswapV2 风格的路由器地址（以太坊主网/测试网或其他链对应的路由器）。

2. 部署参数（构造函数）
 - _initialSupply: 初始总供给（注意单位：wei，即 decimals=18）
 - _router: UniswapV2Router02 合约地址（例如以太坊主网：0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D）
 - _treasury: 收税金库地址（接收 treasuryTax 的地址）
 - _maxTxAmount: 单笔最大交易数量（单位：最小单位）
 - _numTokensSellToAddToLiquidity: 合约持有达到该值时触发自动 addLiquidity 阈值

3. 常用管理函数（owner）
 - setTaxes(liquidityBP, treasuryBP, burnBP)
   * 以 basis points (BP) 设定税率，例如 300 = 3.00%
 - setTreasury(address)
 - setMaxTxAmount(uint256)
 - setDailyTxLimit(uint16)
 - setNumTokensSellToAddToLiquidity(uint256)
 - setRouter(address) — 如果需要替换路由器
 - excludeFromFees(address, bool)
 - excludeFromLimits(address, bool)

4. 流动性管理
 - 自动：合约在收到足够的流动性税代币（numTokensSellToAddToLiquidity）时，会自动执行 swapAndLiquify：
   * 将一半代币换为 ETH，再与另一半代币一起添加到交易对中。
 - 手动添加流动性（owner）：
   * 调用 addLiquidityManual(tokenAmount) 并同时发送 ETH，合约会把 token 从 owner 转入合约并调用 router.addLiquidityETH。
 - 手动移除流动性：
   * 将 LP token 转入到合约并 approve 给合约后，调用 removeLiquidityManual(lpToken, liquidity)（注意：实现需满足 LP token 与 router 的兼容性）。

5. 交易限制
 - 单笔交易超过 maxTxAmount 会被拒绝（除非地址被排除）。
 - 每个地址每日交易次数上限为 dailyTxLimit（除非地址被排除）。
 - 排除地址示例：合约自身、owner、treasury 等默认被排除。

6. 使用注意事项
 - 部署后请立即确认 router 与 treasury 地址是否正确。
 - 在主网部署前，先在测试网（Ropsten/Goerli）充分测试自动 addLiquidity、手动 add/remove 流动性、税收分配与交易限制逻辑。
 - 合约中有自动 swapAndLiquify，会消耗 gas；请确保在高频交易时观察合约行为。
 - 销毁税会直接减少 totalSupply 并发送到 0 地址（在合约中以减少 totalSupply 的方式实现）。

7. 调试与安全
 - 推荐使用 Hardhat 的本地节点 + forking 测试路由器交互。
 - 在真实资产投入前建议做安全审计。
 - 注意重入风险点：swapAndLiquify 使用 lockTheSwap 防止递归。

如需示例部署脚本或 Hardhat 配置，可在进一步请求中提供。
