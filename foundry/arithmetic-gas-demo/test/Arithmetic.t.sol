// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "forge-std/Test.sol";
import "../src/Arithmetic.sol";

contract ArithmeticTest is Test {
    Arithmetic public arithmetic;

    function setUp() public {
        arithmetic = new Arithmetic();
    }

    function testAdd() public {
        uint256 result = arithmetic.add(10, 5);
        assertEq(result, 15);
        assertEq(arithmetic.lastResult(), 15);
    }

    function testSubtract() public {
        uint256 result = arithmetic.subtract(10, 5);
        assertEq(result, 5);
        assertEq(arithmetic.lastResult(), 5);
    }

    function testMultiply() public {
        uint256 result = arithmetic.multiply(10, 5);
        assertEq(result, 50);
        assertEq(arithmetic.lastResult(), 50);
    }

    function testDivide() public {
        uint256 result = arithmetic.divide(10, 5);
        assertEq(result, 2);
        assertEq(arithmetic.lastResult(), 2);
    }

    // Test edge case for subtraction (would underflow without checked math)
    function testSubtractUnderflow() public {
        vm.expectRevert();
        arithmetic.subtract(5, 10);
    }

    // Test edge case for division
    function testDivideByZero() public {
        vm.expectRevert("Cannot divide by zero");
        arithmetic.divide(10, 0);
    }
}