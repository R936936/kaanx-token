// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/// @title KaanXSale — Public sale of KAANX land equity tokens at 1 USDC each
/// @notice Raises up to $3,600,000 USDC by selling 3,600,000 KAANX (30% of supply).
///         Proceeds used to acquire dominio pleno (full title) for the Cenote Land.
contract KaanXSale is Ownable {
    using SafeERC20 for IERC20;

    IERC20 public immutable kaanxToken;
    IERC20 public immutable usdcToken;

    uint256 public constant MAX_FOR_SALE = 3_600_000 * 1e18;  // 30% of supply
    uint256 public constant PRICE        = 1e6;                // 1 USDC per KAANX

    uint256 public totalSold;
    bool    public saleActive;
    bool    public whitelistEnabled;

    mapping(address => bool) public whitelisted;

    event TokensPurchased(address indexed buyer, uint256 kaanxAmount, uint256 usdcPaid);

    constructor(address _kaanx, address _usdc, address _owner) Ownable(_owner) {
        kaanxToken = IERC20(_kaanx);
        usdcToken  = IERC20(_usdc);
    }

    /// @notice Buy KAANX tokens — 1 USDC per KAANX. Buyer must approve USDC first.
    function buyKaanX(uint256 kaanxAmount) external {
        require(saleActive,  "Sale not active");
        require(kaanxAmount > 0, "Zero amount");
        require(totalSold + kaanxAmount <= MAX_FOR_SALE, "Exceeds sale cap");

        if (whitelistEnabled) {
            require(whitelisted[msg.sender], "Not whitelisted");
        }

        uint256 usdcCost = (kaanxAmount * PRICE) / 1e18;
        require(usdcCost > 0, "Amount too small");

        usdcToken.safeTransferFrom(msg.sender, address(this), usdcCost);
        kaanxToken.safeTransfer(msg.sender, kaanxAmount);

        totalSold += kaanxAmount;

        emit TokensPurchased(msg.sender, kaanxAmount, usdcCost);
    }

    /// @notice Owner withdraws raised USDC (for dominio pleno legal process)
    function withdrawUSDC() external onlyOwner {
        uint256 balance = usdcToken.balanceOf(address(this));
        require(balance > 0, "No USDC to withdraw");
        usdcToken.safeTransfer(owner(), balance);
    }

    function setSaleActive(bool _active)       external onlyOwner { saleActive = _active; }
    function setWhitelistEnabled(bool _enabled) external onlyOwner { whitelistEnabled = _enabled; }
    function addToWhitelist(address account)    external onlyOwner { whitelisted[account] = true; }
    function removeFromWhitelist(address account) external onlyOwner { whitelisted[account] = false; }
}
