// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @notice Minimal view of SentinelRegistry (BSC mainnet).
interface ISentinelRegistry {
    struct Policy {
        bool exists;
        bool freeOnly;
        bool paused;
        uint256 maxValuePerTx;
        uint32 dailyTxCap;
    }

    function getPolicy(address wallet) external view returns (Policy memory);
    function hasAgentId(address wallet) external view returns (bool);
}

/// @title SentinelGuardedBadge
/// @notice Free soulbound badge for Agent ID wallets that armed a Sentinel
///         guardian policy. One badge per wallet, claimable forever, no admin.
///
/// @dev Deliberately minimal and dependency-free:
///      - claim() is free (value 0) and requires an ACTIVE Sentinel policy
///        (getPolicy(wallet).exists) plus a Binance .ai Agent ID.
///      - Soulbound: all transfers and approvals revert.
///      - No owner, no pause, no funds, no upgrade path — nothing to abuse.
///      - tokenURI is a self-contained on-chain SVG (no IPFS dependency).
contract SentinelGuardedBadge {
    string public constant name = "Sentinel Guarded";
    string public constant symbol = "GUARD";

    ISentinelRegistry public immutable registry;

    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;
    mapping(uint256 => address) public ownerOf;
    mapping(address => bool) public claimed;

    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event BadgeClaimed(address indexed wallet, uint256 indexed tokenId);

    constructor(address _registry) {
        require(_registry != address(0), "registry required");
        registry = ISentinelRegistry(_registry);
    }

    /// @notice Claim your free Sentinel Guarded badge.
    /// @dev Requirements: caller holds an Agent ID and has an active Sentinel
    ///      policy registered (setPolicy called at least once). One per wallet.
    function claim() external returns (uint256 tokenId) {
        require(!claimed[msg.sender], "already claimed");
        require(registry.hasAgentId(msg.sender), "Agent ID required");
        require(registry.getPolicy(msg.sender).exists, "no Sentinel policy");

        claimed[msg.sender] = true;
        tokenId = ++totalSupply;
        balanceOf[msg.sender] = 1;
        ownerOf[tokenId] = msg.sender;

        emit Transfer(address(0), msg.sender, tokenId);
        emit BadgeClaimed(msg.sender, tokenId);
    }

    /// @notice Whether a wallet can claim right now.
    function canClaim(address wallet) external view returns (bool) {
        return !claimed[wallet] && registry.hasAgentId(wallet)
            && registry.getPolicy(wallet).exists;
    }

    /// @notice On-chain SVG metadata. No external host needed.
    function tokenURI(uint256 tokenId) external view returns (string memory) {
        require(ownerOf[tokenId] != address(0), "nonexistent token");
        return string(
            abi.encodePacked(
                "data:application/json;utf8,{\"name\":\"Sentinel Guarded #",
                _toString(tokenId),
                "\",\"description\":\"Soulbound badge for Agent ID wallets guarded by Sentinel (on-chain guardian policy active).\",\"image\":\"data:image/svg+xml;utf8,",
                _svg(),
                "\"}"
            )
        );
    }

    function _svg() internal pure returns (string memory) {
        return "<svg xmlns='http://www.w3.org/2000/svg' width='400' height='400'>"
            "<rect width='400' height='400' fill='%230b1220'/>"
            "<path d='M200 60 L320 110 V210 C320 290 265 335 200 355 C135 335 80 290 80 210 V110 Z' fill='%23f0b90b'/>"
            "<path d='M200 85 L295 125 V208 C295 272 252 310 200 328 C148 310 105 272 105 208 V125 Z' fill='%230b1220'/>"
            "<text x='200' y='205' font-family='monospace' font-size='34' fill='%23f0b90b' text-anchor='middle'>SENTINEL</text>"
            "<text x='200' y='245' font-family='monospace' font-size='22' fill='%23ffffff' text-anchor='middle'>GUARDED</text>"
            "</svg>";
    }

    function _toString(uint256 value) internal pure returns (string memory) {
        if (value == 0) return "0";
        uint256 temp = value;
        uint256 digits;
        while (temp != 0) {
            digits++;
            temp /= 10;
        }
        bytes memory buffer = new bytes(digits);
        while (value != 0) {
            digits -= 1;
            buffer[digits] = bytes1(uint8(48 + uint256(value % 10)));
            value /= 10;
        }
        return string(buffer);
    }

    // ------------------------------------------------------------------
    // Soulbound: transfers and approvals are disabled by design.
    // ------------------------------------------------------------------

    function transferFrom(address, address, uint256) external pure {
        revert("soulbound");
    }

    function safeTransferFrom(address, address, uint256) external pure {
        revert("soulbound");
    }

    function safeTransferFrom(address, address, uint256, bytes calldata) external pure {
        revert("soulbound");
    }

    function approve(address, uint256) external pure {
        revert("soulbound");
    }

    function setApprovalForAll(address, bool) external pure {
        revert("soulbound");
    }

    function getApproved(uint256) external pure returns (address) {
        return address(0);
    }

    function isApprovedForAll(address, address) external pure returns (bool) {
        return false;
    }

    function supportsInterface(bytes4 interfaceId) external pure returns (bool) {
        // ERC165, ERC721, ERC721Metadata
        return interfaceId == 0x01ffc9a7 || interfaceId == 0x80ac58cd || interfaceId == 0x5b5e139f;
    }
}
