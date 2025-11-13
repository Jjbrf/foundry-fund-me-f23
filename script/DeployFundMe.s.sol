// script/DeployFundMe.s.sol
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {FundMe} from "../src/FundMe.sol";
// ---> PASO 1: IMPORTA LA CONFIGURACIÓN <---
import {HelperConfig} from "./HelperConfig.s.sol";

contract DeployFundMe is Script {
    function run() external returns (FundMe) {
        // ---> PASO 2: OBTÉN LA CONFIGURACIÓN ACTIVA <---
        HelperConfig helperConfig = new HelperConfig();
        address priceFeed = helperConfig.activeNetworkConfig();

        vm.startBroadcast();
        // ---> PASO 3: PASA LA DIRECCIÓN AL CONSTRUCTOR <---
        FundMe fundMe = new FundMe(priceFeed);
        vm.stopBroadcast();
        return fundMe;
    }
}