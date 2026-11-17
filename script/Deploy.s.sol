// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Script, console2} from "forge-std/Script.sol";
import {ShipEscrow} from "../src/ShipEscrow.sol";

/// @notice Deploys ShipEscrow with HEY's attester address. Run by a person from their own wallet, never from CI.
///   Robinhood Chain (4663): ATTESTER=0x... [TOKEN=0x...] [GUARDIAN=0x...] forge script script/Deploy.s.sol --rpc-url robinhood --broadcast ...
///   Base (8453):            ATTESTER=0x... TOKEN=0x... GUARDIAN=0x... forge script script/Deploy.s.sol --rpc-url base --broadcast ...
/// On Base nothing has a default: the token, the attester and the guardian are each named on the command line.
contract Deploy is Script {
    uint256 internal constant ROBINHOOD_CHAIN = 4663;
    uint256 internal constant BASE = 8453;

    function run() external returns (ShipEscrow escrow) {
        require(block.chainid == ROBINHOOD_CHAIN || block.chainid == BASE, "Robinhood Chain (4663) or Base (8453) only");
        address attester = vm.envAddress("ATTESTER");
        address token;
        address guardian;
        if (block.chainid == BASE) {
            token = vm.envAddress("TOKEN");
            guardian = vm.envAddress("GUARDIAN");
            require(token != address(0), "Base: TOKEN must be set");
            require(guardian != address(0), "Base: GUARDIAN must be set");
        } else {
            // $WIF on Robinhood Chain unless TOKEN says otherwise.
            token = vm.envOr("TOKEN", address(0x5173b8eA6923c2d40267890D45C46a3480954773));
            // A cold key (hardware wallet / multisig) that can only retire the escrow and open refunds. Unset = none.
            guardian = vm.envOr("GUARDIAN", address(0));
        }
        require(attester != address(0), "ATTESTER must be set");
        vm.startBroadcast();
        escrow = new ShipEscrow(attester, token, guardian);
        vm.stopBroadcast();
        console2.log("chain     ", block.chainid);
        console2.log("ShipEscrow", address(escrow));
        console2.log("attester  ", attester);
        console2.log("token     ", token);
        console2.log("guardian  ", guardian);
    }
}
