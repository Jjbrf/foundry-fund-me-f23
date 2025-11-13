// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "src/FundMe.sol";
import {MockV3Aggregator} from "test/mocks/MockV3Aggregator.sol";

contract InteractionsTest is Test {
    FundMe fundMe;
    address USER = makeAddr("user");
    uint256 constant SEND_VALUE = 0.1 * 1e18;
    uint256 constant STARTING_BALANCE = 10 * 1e18;

    function setUp() public {
        // Desplegamos directamente para un control total
        MockV3Aggregator mock = new MockV3Aggregator();
        fundMe = new FundMe(address(mock)); // El dueño es address(this)

        vm.deal(USER, STARTING_BALANCE);
    }

    // Función para que este contrato de prueba pueda recibir el withdraw
    receive() external payable {}

    function testUserCanFundInteractions() public {
        // --- ACCIÓN DE FONDEO ---
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();

        // --- ACCIÓN DE RETIRO ---
        // El dueño es address(this) porque lo creamos en setUp
        address owner = fundMe.getOwner();
        assertEq(owner, address(this)); // Verificamos que el dueño es quien pensamos

        // No necesitamos un prank si la llamada ya la hace el dueño (el test)
        // Pero para ser explícitos, lo ponemos.
        vm.prank(owner);
        fundMe.withdraw();

        // --- ASSERT ---
        assertEq(address(fundMe).balance, 0);
    }
}
