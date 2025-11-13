// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script, console} from "forge-std/Script.sol";
import {FundMe} from "src/FundMe.sol";
import {DevOpsTools} from "foundry-devops/src/DevOpsTools.sol";

/**
 * @title FundFundMe
 * @notice Script para fondear el contrato FundMe.
 */
contract FundFundMe is Script {
    uint256 constant SEND_VALUE = 0.1 * 1e18;

    // Esta función es para ejecutar el script desde la LÍNEA DE COMANDOS.
    function run() external {
        address fundMeAddress = DevOpsTools.get_most_recent_deployment(
            "FundMe",
            block.chainid
        );
        vm.startBroadcast();
        // Llama a la función de lógica pura, envolviéndola en un broadcast.
        fundFundMe(payable(fundMeAddress));
        vm.stopBroadcast();
    }

    // Esta función contiene solo la LÓGICA. Es la que llamaremos desde nuestros TESTS.
    function fundFundMe(address payable contractAddress) public {
        FundMe(contractAddress).fund{value: SEND_VALUE}();
        console.log("Funded FundMe with %s ETH", SEND_VALUE);
    }
}

/**
 * @title WithdrawFundMe
 * @notice Script para retirar fondos del contrato FundMe.
 */
contract WithdrawFundMe is Script {
    // Para la línea de comandos.
    function run() external {
        address fundMeAddress = DevOpsTools.get_most_recent_deployment(
            "FundMe",
            block.chainid
        );
        vm.startBroadcast();
        withdrawFundMe(payable(fundMeAddress));
        vm.stopBroadcast();
    }

    // Para los tests.
    function withdrawFundMe(address payable contractAddress) public {
        FundMe(contractAddress).withdraw();
    }
}
