// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {SentinelGuardedBadge, ISentinelRegistry} from "../contracts/SentinelGuardedBadge.sol";

contract MockRegistry is ISentinelRegistry {
    mapping(address => bool) public agentId;
    mapping(address => Policy) public policies;

    function setAgentId(address wallet, bool yes) external {
        agentId[wallet] = yes;
    }

    function setPolicyExists(address wallet, bool yes) external {
        policies[wallet].exists = yes;
    }

    function getPolicy(address wallet) external view returns (Policy memory) {
        return policies[wallet];
    }

    function hasAgentId(address wallet) external view returns (bool) {
        return agentId[wallet];
    }
}

contract SentinelGuardedBadgeTest is Test {
    MockRegistry internal registry;
    SentinelGuardedBadge internal badge;

    address internal alice = address(0xA11CE);
    address internal bob = address(0xB0B);
    address internal carol = address(0xCA401);

    function setUp() public {
        registry = new MockRegistry();
        badge = new SentinelGuardedBadge(address(registry));
    }

    function _arm(address wallet) internal {
        registry.setAgentId(wallet, true);
        registry.setPolicyExists(wallet, true);
    }

    function test_claim_happyPath() public {
        _arm(alice);
        assertTrue(badge.canClaim(alice));
        vm.prank(alice);
        uint256 id = badge.claim();
        assertEq(id, 1);
        assertEq(badge.ownerOf(1), alice);
        assertEq(badge.balanceOf(alice), 1);
        assertEq(badge.totalSupply(), 1);
        assertTrue(badge.claimed(alice));
        assertFalse(badge.canClaim(alice));
    }

    function test_claim_sequentialIds() public {
        _arm(alice);
        _arm(bob);
        vm.prank(alice);
        badge.claim();
        vm.prank(bob);
        uint256 id2 = badge.claim();
        assertEq(id2, 2);
        assertEq(badge.totalSupply(), 2);
    }

    function test_claim_revertsWithoutAgentId() public {
        registry.setPolicyExists(carol, true);
        vm.prank(carol);
        vm.expectRevert("Agent ID required");
        badge.claim();
    }

    function test_claim_revertsWithoutPolicy() public {
        registry.setAgentId(carol, true);
        vm.prank(carol);
        vm.expectRevert("no Sentinel policy");
        badge.claim();
    }

    function test_claim_revertsOnSecondClaim() public {
        _arm(alice);
        vm.prank(alice);
        badge.claim();
        vm.prank(alice);
        vm.expectRevert("already claimed");
        badge.claim();
    }

    function test_soulbound_transfersRevert() public {
        _arm(alice);
        vm.prank(alice);
        badge.claim();
        vm.prank(alice);
        vm.expectRevert("soulbound");
        badge.transferFrom(alice, bob, 1);
        vm.prank(alice);
        vm.expectRevert("soulbound");
        badge.safeTransferFrom(alice, bob, 1);
        vm.prank(alice);
        vm.expectRevert("soulbound");
        badge.approve(bob, 1);
        vm.prank(alice);
        vm.expectRevert("soulbound");
        badge.setApprovalForAll(bob, true);
    }

    function test_tokenURI_onChainSvg() public {
        _arm(alice);
        vm.prank(alice);
        badge.claim();
        string memory uri = badge.tokenURI(1);
        assertTrue(bytes(uri).length > 100);
        vm.expectRevert("nonexistent token");
        badge.tokenURI(99);
    }

    function test_supportsInterface() public view {
        assertTrue(badge.supportsInterface(0x80ac58cd)); // ERC721
        assertTrue(badge.supportsInterface(0x5b5e139f)); // ERC721Metadata
        assertTrue(badge.supportsInterface(0x01ffc9a7)); // ERC165
        assertFalse(badge.supportsInterface(0xffffffff));
    }

    function test_constructor_revertsZeroRegistry() public {
        vm.expectRevert("registry required");
        new SentinelGuardedBadge(address(0));
    }
}
