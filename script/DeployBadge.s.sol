// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {SentinelGuardedBadge} from "../contracts/SentinelGuardedBadge.sol";

/// @notice Deploy SentinelGuardedBadge on BSC mainnet, wired to the live
///         SentinelRegistry. Run ONLY after explicit user go-ahead:
///         forge script script/DeployBadge.s.sol --rpc-url bsc --broadcast
///         (deployer key via --account / env, never in this file)
contract DeployBadge is Script {
    address internal constant REGISTRY = 0x641E21b0A53872f6D11534783cdA825C001bCa4a;

    function run() external {
        vm.startBroadcast();
        SentinelGuardedBadge badge = new SentinelGuardedBadge(REGISTRY);
        vm.stopBroadcast();
        console.log("SentinelGuardedBadge deployed:", address(badge));
        console.log("Registry:", REGISTRY);
    }
}
