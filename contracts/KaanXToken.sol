// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";

/// @title KAANX — Tulum Cenote Land Equity Token
/// @notice ERC-20 token backed by 3.07 hectares of land in the coastal corridor
///         of Tulum, Mexico (Certificado Parcelario #8228), adjacent to Sian Ka'an
///         UNESCO Biosphere Reserve. 1 KAANX = $1 USD of land value.
///         Total valuation: $12,000,000 USD (ejidal-discounted appraisal).
contract KaanXToken is ERC20, ERC20Permit, Ownable, Pausable {
    uint256 public constant TOTAL_SUPPLY = 12_000_000 * 1e18;

    /// @notice Land valuation in USDC units (6 decimals). $12,000,000
    uint256 public landValue = 12_000_000 * 1e6;

    string public landAddress = "Coastal Corridor, Tulum, Quintana Roo, Mexico";
    string public landArea    = "3-07-91.840 hectares (30,791.84 m2)";
    string public landCert    = "Certificado Parcelario #8228";
    string public landFeature = "Private Cenote + Sian Ka'an UNESCO Reserve border";

    constructor(address initialOwner)
        ERC20(unicode"KAANX — Tulum Cenote Land", "KAANX")
        ERC20Permit(unicode"KAANX — Tulum Cenote Land")
        Ownable(initialOwner)
    {
        _mint(initialOwner, TOTAL_SUPPLY);
    }

    function pause() external onlyOwner { _pause(); }
    function unpause() external onlyOwner { _unpause(); }

    function _update(address from, address to, uint256 value)
        internal override whenNotPaused
    {
        super._update(from, to, value);
    }
}
