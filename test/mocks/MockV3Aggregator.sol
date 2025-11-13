// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {AggregatorV3Interface} from "chainlink-brownie-contracts/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";

/**
 * @title MockV3Aggregator
 * @author Chainlink
 * @notice A mock contract for the V3 Aggregator interface
 * @dev This contract is used for testing purposes only and does not reflect a real V3 Aggregator
 */
contract MockV3Aggregator is AggregatorV3Interface {
    uint8 public constant DECIMALS = 8;
    int256 public constant INITIAL_PRICE = 2000e8; // 2000 * 10**8

    constructor() {}

    /**
     * @notice Returns the number of decimals for the aggregator
     * @return The number of decimals
     */
    function decimals() external pure override returns (uint8) {
        return DECIMALS;
    }

    /**
     * @notice Returns the description of the aggregator
     * @return The description
     */
    function description() external pure override returns (string memory) {
        return "Mock V3 Aggregator";
    }

    /**
     * @notice Returns the version of the aggregator
     * @return The version
     */
    function version() external pure override returns (uint256) {
        return 1;
    }

    /**
     * @notice Mocks the getRoundData function
     * @dev This function is not implemented and will revert if called
     */
    function getRoundData(uint80 /* _roundId */)
        external
        pure
        override
        returns (
            uint80, // roundId
            int256, // answer
            uint256, // startedAt
            uint256, // updatedAt
            uint80 // answeredInRound
        )
    {
        revert("getRoundData is not implemented in this mock");
    }

    /**
     * @notice Returns the latest round data
     * @return The latest round data
     * @dev roundId, startedAt, and answeredInRound are not used in this mock
     */
    function latestRoundData()
        external
        view
        override
        returns (
            uint80, // roundId
            int256, // answer
            uint256, // startedAt
            uint256, // updatedAt
            uint80 // answeredInRound
        )
    {
        return (
            1, // roundId
            INITIAL_PRICE, // answer
            block.timestamp, // startedAt
            block.timestamp, // updatedAt
            1 // answeredInRound
        );
    }
}