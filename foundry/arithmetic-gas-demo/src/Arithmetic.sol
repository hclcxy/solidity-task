// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

contract Arithmetic {
    uint256 public lastResult;

    function add(uint256 a, uint256 b) public returns (uint256) {
        lastResult = a + b;
        return lastResult;
    }

    function subtract(uint256 a, uint256 b) public returns (uint256) {
        lastResult = a - b;
        return lastResult;
    }

    function multiply(uint256 a, uint256 b) public returns (uint256) {
        lastResult = a * b;
        return lastResult;
    }

    function divide(uint256 a, uint256 b) public returns (uint256) {
        require(b > 0, "Cannot divide by zero");
        lastResult = a / b;
        return lastResult;
    }
}