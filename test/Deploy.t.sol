// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Test} from "forge-std/Test.sol";
import {ERC20} from "openzeppelin-contracts/contracts/token/ERC20/ERC20.sol";
import {ShipEscrow} from "../src/ShipEscrow.sol";
import {Deploy} from "../script/Deploy.s.sol";

contract DeployMockToken is ERC20 {
    constructor() ERC20("Mock", "MOCK") {}
}

/// The deploy script: Robinhood Chain as before, Base only with every address named, any other chain refused.
/// One test function, because the script reads process-wide environment variables.
contract DeployScriptTest is Test {
    address constant WIF = 0x5173b8eA6923c2d40267890D45C46a3480954773;
    address constant ATTESTER = 0x2b309b352Ff49d04912Ca34984B27a5481325760;
    address constant GUARDIAN = address(0x6A2D);

    function testDeployScriptChains() public {
        Deploy script = new Deploy();
        address token = address(new DeployMockToken());
        vm.setEnv("ATTESTER", vm.toString(ATTESTER));

        // Any chain but 4663 and 8453 is refused.
        vm.chainId(1);
        vm.expectRevert(bytes("Robinhood Chain (4663) or Base (8453) only"));
        script.run();

        // Base: TOKEN, ATTESTER and GUARDIAN are each required; none has a default.
        vm.chainId(8453);
        vm.setEnv("TOKEN", vm.toString(token));
        vm.setEnv("GUARDIAN", vm.toString(address(0)));
        vm.expectRevert(bytes("Base: GUARDIAN must be set"));
        script.run();
        vm.setEnv("GUARDIAN", "");
        vm.expectRevert();
        script.run();
        vm.setEnv("GUARDIAN", vm.toString(GUARDIAN));
        vm.setEnv("TOKEN", vm.toString(address(0)));
        vm.expectRevert(bytes("Base: TOKEN must be set"));
        script.run();
        vm.setEnv("TOKEN", "");
        vm.expectRevert();
        script.run();
        vm.setEnv("TOKEN", vm.toString(token));
        vm.setEnv("ATTESTER", vm.toString(address(0)));
        vm.expectRevert(bytes("ATTESTER must be set"));
        script.run();
        vm.setEnv("ATTESTER", vm.toString(ATTESTER));
        ShipEscrow onBase = script.run();
        assertEq(onBase.attester(), ATTESTER);
        assertEq(onBase.token(), token);
        assertEq(onBase.guardian(), GUARDIAN);

        // Robinhood Chain: unchanged; a zero GUARDIAN means none, as before.
        vm.chainId(4663);
        vm.etch(WIF, address(token).code);
        vm.setEnv("TOKEN", vm.toString(WIF));
        vm.setEnv("GUARDIAN", vm.toString(address(0)));
        ShipEscrow onRobinhood = script.run();
        assertEq(onRobinhood.attester(), ATTESTER);
        assertEq(onRobinhood.token(), WIF);
        assertEq(onRobinhood.guardian(), address(0));
    }
}
