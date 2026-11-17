// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Test, console2} from "forge-std/Test.sol";
import {ERC20} from "openzeppelin-contracts/contracts/token/ERC20/ERC20.sol";
import {ShipEscrow} from "../src/ShipEscrow.sol";

contract BaseMockToken is ERC20 {
    constructor() ERC20("Mock", "MOCK") {}

    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }
}

contract BaseVectorTest is Test {
    uint256 constant KEY = 0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d;
    address constant ESCROW = address(0xe5c0);
    address constant BUILDER = address(0x0b0b);

    function _att() internal pure returns (ShipEscrow.Ships memory) {
        return ShipEscrow.Ships({
            project: keccak256(bytes("loom")),
            builder: BUILDER,
            since: 1_790_812_800,
            until: 1_792_497_600,
            ships: 2,
            evidence: keccak256(
                bytes("ship:00000000-0000-4000-8000-000000000001,ship:00000000-0000-4000-8000-000000000002")
            ),
            issuedAt: 1_792_497_605
        });
    }

    function _deploy(uint256 chain) internal returns (ShipEscrow escrow, BaseMockToken token) {
        vm.chainId(chain);
        vm.warp(1_790_812_800);
        token = new BaseMockToken();
        deployCodeTo("ShipEscrow.sol:ShipEscrow", abi.encode(vm.addr(KEY), address(token), address(0)), ESCROW);
        escrow = ShipEscrow(ESCROW);
        token.mint(address(this), 1000 ether);
        token.approve(ESCROW, type(uint256).max);
    }

    function _vector(uint256 chain) internal {
        (ShipEscrow escrow, BaseMockToken token) = _deploy(chain);
        uint256 id = escrow.create(address(token), BUILDER, "loom", 2, 1_792_497_600, 0, 1000 ether);
        ShipEscrow.Ships memory att = _att();
        bytes32 d = escrow.digest(att);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(KEY, d);
        console2.log("chain", chain);
        console2.logBytes32(escrow.domainSeparator());
        console2.logBytes32(d);
        console2.logBytes(abi.encodePacked(r, s, v));
        vm.warp(1_792_497_605);
        escrow.claim(id, att, abi.encodePacked(r, s, v));
        assertEq(token.balanceOf(BUILDER), 1000 ether);
    }

    function testBase() public {
        _vector(8453);
    }

    function testRobinhood() public {
        _vector(4663);
    }

    /// A signature for the Robinhood Chain escrow never releases the Base escrow's bounty at the same address.
    function testRobinhoodSignatureRefusedOnBase() public {
        (ShipEscrow escrow, BaseMockToken token) = _deploy(4663);
        ShipEscrow.Ships memory att = _att();
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(KEY, escrow.digest(att));
        vm.chainId(8453);
        uint256 id = escrow.create(address(token), BUILDER, "loom", 2, 1_792_497_600, 0, 1000 ether);
        vm.warp(1_792_497_605);
        vm.expectRevert(ShipEscrow.BadSignature.selector);
        escrow.claim(id, att, abi.encodePacked(r, s, v));
    }

    /// And the reverse.
    function testBaseSignatureRefusedOnRobinhood() public {
        (ShipEscrow escrow, BaseMockToken token) = _deploy(8453);
        ShipEscrow.Ships memory att = _att();
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(KEY, escrow.digest(att));
        vm.chainId(4663);
        uint256 id = escrow.create(address(token), BUILDER, "loom", 2, 1_792_497_600, 0, 1000 ether);
        vm.warp(1_792_497_605);
        vm.expectRevert(ShipEscrow.BadSignature.selector);
        escrow.claim(id, att, abi.encodePacked(r, s, v));
    }
}
