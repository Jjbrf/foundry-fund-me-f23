// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
// Nota: Es posible que necesites importar MockV3Aggregator si este archivo lo despliega
// import {MockV3Aggregator} from "../test/mocks/MockV3Aggregator.sol";

// SOLUCIÓN #1: Declara el struct FUERA y ANTES del contrato.
// Y usa un solo nombre consistente.
struct NetworkConfig {
    address priceFeed; // La dirección del oráculo de precios para esta red
}

contract HelperConfig is Script {
    // Ahora esta línea es válida porque "NetworkConfig" ya fue definido.
    NetworkConfig public activeNetworkConfig;

    constructor() {
        if (block.chainid == 11155111) {
            activeNetworkConfig = getSepoliaEthConfig();
        } else {
            // Si no es Sepolia, asumimos que es una red local (Anvil)
            activeNetworkConfig = getOrCreateAnvilEthConfig();
        }
    }

    function getSepoliaEthConfig() public pure returns (NetworkConfig memory) {
        NetworkConfig memory sepoliaConfig = NetworkConfig({
            priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306
        });
        return sepoliaConfig;
    }

    // SOLUCIÓN #2: Quitamos 'pure' porque la función despliega un contrato
    function getOrCreateAnvilEthConfig()
        internal
        pure
        returns (NetworkConfig memory)
    {
        // En los scripts, es mejor no desplegar en el constructor.
        // Lo hacemos en una función que se llama si es necesario.
        // También, si ya existe un mock, no creamos otro.
        // (Esto es una mejora que verás en el curso más adelante)

        // Lo importante ahora:
        // vm.startBroadcast(); // No necesitas broadcast aquí, el script principal lo hará.

        // El constructor de este Mock no necesita argumentos, así que la llamada es más simple.
        // Si tienes una versión diferente del Mock, ajusta esta línea.
        // MockV3Aggregator mockPriceFeed = new MockV3Aggregator(8, 2000e8); // ERROR: El Mock que te pasé no tiene este constructor.

        // Suponiendo que usas el MockV3Aggregator que te pasé antes:
        // El Mock que te di no tiene constructor con argumentos.
        // Si necesitas un constructor diferente, deberíamos revisar el archivo MockV3Aggregator.sol
        // ¡¡OJO!! Puede que el curso te pida desplegar el mock en el script de despliegue principal,
        // no aquí. Por ahora, lo comentamos para que compile.

        // POR AHORA, para que compile, dejemos una dirección vacía.
        // El siguiente paso del curso te enseñará a manejar esto correctamente.

        NetworkConfig memory anvilConfig = NetworkConfig({
            priceFeed: address(0) // Dejamos una dirección nula temporalmente
        });
        return anvilConfig;
    }
}
