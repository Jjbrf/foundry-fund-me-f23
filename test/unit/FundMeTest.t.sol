// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

// Importaciones necesarias para las pruebas en Foundry
import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {MockV3Aggregator} from "../mocks/MockV3Aggregator.sol"; // Asegúrate de que esta ruta es correcta

contract FundMeTest is Test {
    // Declaramos la variable del contrato que vamos a probar
    FundMe fundMe;

    // --- Constantes y variables de utilidad para las pruebas ---
    address USER = makeAddr("user");
    uint256 constant SEND_VALUE = 0.1 * 1e18; // 0.1 ETH
    uint256 constant STARTING_BALANCE = 10 * 1e18; // 10 ETH
    uint256 constant GAS_PRICE = 1;

    // La función 'setUp' se ejecuta automáticamente ANTES de cada función de prueba.
    function setUp() public {
        // 1. Desplegamos un Mock para el Price Feed
        MockV3Aggregator mockPriceFeed = new MockV3Aggregator();
        // 2. Desplegamos nuestro contrato FundMe
        fundMe = new FundMe(address(mockPriceFeed));

        // 3. Le damos al usuario de prueba ETH para que pueda fondear
        vm.deal(USER, STARTING_BALANCE);
    }

    // Función para poder recibir Ether en el contrato de prueba durante los retiros
    receive() external payable {}

    // =============================================================
    // ===================== PRUEBAS UNITARIAS =====================
    // =============================================================

    function testMinimumDollarIsFive() public view {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testOwnerIsDeployer() public view {
        assertEq(fundMe.getOwner(), address(this));
    }

    function testPriceFeedVersionIsAccurate() public view {
        uint256 version = fundMe.getVersion();
        assertEq(version, 1);
    }

    function testFundFailsWithoutEnoughEth() public {
        vm.expectRevert(); // Esperamos que la siguiente llamada falle
        fundMe.fund();
    }

    function testFundUpdatesFundedDataStructure() public {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();

        uint256 amountFunded = fundMe.getAddressToAmountFunded(USER);
        assertEq(amountFunded, SEND_VALUE);
    }

    function testAddsFunderToArrayOfFunders() public {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();

        address funder = fundMe.getFunder(0);
        assertEq(funder, USER);
    }

    // Modifier para simplificar pruebas que necesitan un fondo inicial.
    modifier funded() {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        _;
    }

    // =========================================================
    // ===================== PRUEBAS DE RETIRO =====================
    // =========================================================

    function testWithdrawRevertsIfNotOwner() public funded {
        vm.expectRevert();
        vm.prank(USER); // Un usuario que no es el dueño intenta retirar
        fundMe.withdraw();
    }

    function testWithdrawFromASingleFunder() public funded {
        // Arrange
        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // Act
        address owner = fundMe.getOwner();
        vm.prank(owner);
        fundMe.withdraw();

        // Assert
        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        assertEq(address(fundMe).balance, 0);
        assertEq(
            endingOwnerBalance,
            startingOwnerBalance + startingFundMeBalance
        );
    }

    function testWithdrawFromMultipleFunders() public funded {
        // Arrange
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;

        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            hoax(address(i), SEND_VALUE);
            fundMe.fund{value: SEND_VALUE}();
        }

        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // Act
        address owner = fundMe.getOwner();
        vm.prank(owner);
        fundMe.withdraw();

        // Assert
        assertEq(address(fundMe).balance, 0);
        assertEq(
            fundMe.getOwner().balance,
            startingOwnerBalance + startingFundMeBalance
        );
    }

    function testCheaperWithdrawFromMultipleFunders() public funded {
        // Arrange
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;

        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            hoax(address(i), SEND_VALUE);
            fundMe.fund{value: SEND_VALUE}();
        }

        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // Act
        address owner = fundMe.getOwner();
        vm.prank(owner);
        fundMe.cheaperWithdraw();

        // Assert
        assertEq(address(fundMe).balance, 0);
        assertEq(
            fundMe.getOwner().balance,
            startingOwnerBalance + startingFundMeBalance
        );
    }

    // =============================================================
    // =============== PRUEBA DE COMPARACIÓN DE GAS ================
    // =============================================================
    // Este test demuestra que 'cheaperWithdraw' es más eficiente.

    function testCompareWithdrawGasCosts() public funded {
        // Arrange: Preparamos un escenario con múltiples funders.
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1; // USER ya fondeó

        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            hoax(address(i), SEND_VALUE);
            fundMe.fund{value: SEND_VALUE}();
        }

        address owner = fundMe.getOwner();

        // --- Medimos el gas de la función 'cheaperWithdraw' (la optimizada) ---
        vm.prank(owner);
        uint256 gasStartCheap = gasleft();
        fundMe.cheaperWithdraw();
        uint256 gasEndCheap = gasleft();
        uint256 gasUsedCheap = gasStartCheap - gasEndCheap;
        console.log("Gas usado por cheaperWithdraw():", gasUsedCheap);

        // --- Medimos el gas de la función 'withdraw' (la no optimizada) ---
        // Para esto, necesitamos desplegar una segunda instancia del contrato
        // para tener el mismo estado inicial (con fondos) que antes.
        MockV3Aggregator mock = new MockV3Aggregator();
        FundMe fundMeExpensive = new FundMe(address(mock));

        // Volvemos a fondear la nueva instancia de la misma manera
        vm.prank(USER);
        fundMeExpensive.fund{value: SEND_VALUE}();
        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            hoax(address(i), SEND_VALUE);
            fundMeExpensive.fund{value: SEND_VALUE}();
        }

        vm.prank(owner);
        uint256 gasStartExpensive = gasleft();
        fundMeExpensive.withdraw();
        uint256 gasEndExpensive = gasleft();
        uint256 gasUsedExpensive = gasStartExpensive - gasEndExpensive;
        console.log("Gas usado por withdraw():", gasUsedExpensive);

        // Assert: El gas de la versión optimizada DEBE ser menor.
        assertLt(gasUsedCheap, gasUsedExpensive);
    }
}
