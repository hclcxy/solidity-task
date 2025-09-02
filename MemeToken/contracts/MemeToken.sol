// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@uniswap/v2-core/contracts/interfaces/IUniswapV2Factory.sol";
import "@uniswap/v2-core/contracts/interfaces/IUniswapV2Pair.sol";
import "@uniswap/v2-periphery/contracts/interfaces/IUniswapV2Router02.sol";
import "hardhat/console.sol";

contract MemeToken is ERC20, Ownable {
     // 添加LP代币接口
    // 代币税机制
    uint256 public taxFee = 5; // 5% 交易税
    uint256 public constant MAX_TAX_FEE = 10; // 最大税率10%
    
    // 税费分配比例
    uint256 public liquidityShare = 40; // 40%的税用于流动性
    uint256 public marketingShare = 40; // 40%的税用于营销
    uint256 public rewardShare = 20; // 20%的税用于持币者奖励
    
    address public marketingWallet;
    address public liquidityWallet;
    
    // 交易限制
    uint256 public maxTxAmount; // 最大交易金额
    uint256 public maxHoldAmount; // 最大持币金额
    bool public tradingEnabled = false; // 交易开关
    
    // 排除税费地址
    mapping(address => bool) private _isExcludedFromFee;
    
    bool inSwapAndLiquify;
    uint256 public minTokensBeforeSwap = 10000 * 10**18; // 最低触发swap的代币数量
    
    event SwapAndLiquify(
        uint256 tokensSwapped,
        uint256 ethReceived,
        uint256 tokensIntoLiquidity
    );
    
    modifier lockTheSwap {
        inSwapAndLiquify = true;
        _;
        inSwapAndLiquify = false;
    }
     // 添加移除流动性相关事件
    event LiquidityRemoved(
        uint256 amountToken,
        uint256 amountETH,
        address indexed to
    );
        event LiquidityAdded(
        uint256 tokenAmount,
        uint256 ethAmount,
        uint256 liquidity
    );
    
    constructor(
        string memory name,
        string memory symbol,
        uint256 totalSupply,
        address _marketingWallet,
        address _liquidityWallet
    ) ERC20(name, symbol)  Ownable(msg.sender){
        _mint(msg.sender, totalSupply*10**18);
        
        // 设置初始参数
        maxTxAmount = totalSupply *10**18 / 100; // 最大交易量为总供应量的1%
        maxHoldAmount = totalSupply *10**18 / 50; // 最大持币量为总供应量的1%
        
        marketingWallet = _marketingWallet;
        liquidityWallet = _liquidityWallet;
       

        //console.log("this address:",   address(this));
  
     
        
        // 排除税费地址
       _isExcludedFromFee[owner()] = true;
       _isExcludedFromFee[address(this)] = true;
        _isExcludedFromFee[marketingWallet] = true;
        _isExcludedFromFee[liquidityWallet] = true;
    }
    
    // 设置交易开关
    function enableTrading() external onlyOwner {
        tradingEnabled = true;
    }
    
    // 设置税率
    function setTaxFee(uint256 _taxFee) external onlyOwner {
        require(_taxFee <= MAX_TAX_FEE, "Tax fee too high");
        taxFee = _taxFee;
    }
    
    // 设置税费分配
    function setFeeDistribution(
        uint256 _liquidityShare,
        uint256 _marketingShare,
        uint256 _rewardShare
    ) external onlyOwner {
        require(_liquidityShare + _marketingShare + _rewardShare == 100, "Total share must be 100%");
        liquidityShare = _liquidityShare;
        marketingShare = _marketingShare;
        rewardShare = _rewardShare;
    }
    
    // 设置交易限制
    function setMaxTxAmount(uint256 _maxTxAmount) external onlyOwner {
        maxTxAmount = _maxTxAmount;
    }
    
    function setMaxHoldAmount(uint256 _maxHoldAmount) external onlyOwner {
        maxHoldAmount = _maxHoldAmount;
    }
    
    // 排除/包含税费地址
    function excludeFromFee(address account) external onlyOwner {
        _isExcludedFromFee[account] = true;
    }
    
    function includeInFee(address account) external onlyOwner {
        _isExcludedFromFee[account] = false;
    }
    
    // 重写转账函数，加入代币税和交易限制
    function transfer(
        address to,
        uint256 amount
    ) public override returns (bool) {
        require(msg.sender != address(0), "ERC20: transfer from the zero address");
        require(to != address(0), "ERC20: transfer to the zero address");
        require(amount > 0, "Transfer amount must be greater than zero");
        // 检查交易是S否开启
        if (!tradingEnabled) {
            require(to == owner(), "Trading is not enabled yet");
        }
     
        
        // 检查交易限制
        if (to != owner()) {
        

            require(amount <= maxTxAmount, "Transfer amount exceeds the maxTxAmount");
        }
        
        // 判断是否收取手续费
        bool takeFee = true;
        if (_isExcludedFromFee[msg.sender] || _isExcludedFromFee[to]) {

            //console.log("1",takeFee);   
            takeFee = false;
        }
        
        // 转账金额
        uint256 transferAmount = amount;
        if (takeFee) {
            // 计算税费
   
            uint256 taxAmount = amount * taxFee / 100;
            transferAmount = amount - taxAmount;
            
            // 收取税费
            super._transfer(msg.sender, address(this), taxAmount);
            
            // 如果积累的代币达到阈值，进行分配
            uint256 contractTokenBalance = balanceOf(address(this));
            if (contractTokenBalance >= minTokensBeforeSwap && 
                !inSwapAndLiquify) {
                distributeFee(contractTokenBalance);
            }
        }
        
        // 执行转账
        super._transfer(msg.sender, to, transferAmount);
        return true;
    }
    
    // 分配税费
    function distributeFee(uint256 contractTokenBalance) private lockTheSwap {
        uint256 totalShare = liquidityShare + marketingShare + rewardShare;
        uint256 liquidityTokens = contractTokenBalance * liquidityShare / totalShare;
        uint256 marketingTokens = contractTokenBalance * marketingShare / totalShare;
        uint256 rewardTokens = contractTokenBalance * rewardShare / totalShare;
        
        // 将部分代币兑换成ETH用于添加流动性
        uint256 half = liquidityTokens / 2;
        uint256 otherHalf = liquidityTokens - half;
        
        uint256 initialBalance = address(this).balance;
    
        
        uint256 newBalance = address(this).balance - initialBalance;
        
        // 计算用于添加流动性的ETH数量
        uint256 ethForLiquidity = newBalance * half / (half + marketingTokens);

        // 添加流动性
        //addLiquidity(otherHalf, ethForLiquidity);

        // 发送营销ETH
        uint256 marketingEth = newBalance - ethForLiquidity;
        payable(marketingWallet).transfer(marketingEth);
        
        // 分发持币奖励（简化版，实际应使用更复杂的分红机制）
        super._transfer(address(this), liquidityWallet, rewardTokens);
        
        emit SwapAndLiquify(half, ethForLiquidity, otherHalf);
    }
    
 
    // 提取意外发送的ETH
    function withdrawStuckETH() external onlyOwner {
        payable(owner()).transfer(address(this).balance);
    }
    
    // 提取意外发送的代币
    function withdrawStuckTokens(address tokenAddress) external onlyOwner {
        IERC20 token = IERC20(tokenAddress);
        uint256 balance = token.balanceOf(address(this));
        token.transfer(owner(), balance);
    }
    
    
    receive() external payable {}
 
}