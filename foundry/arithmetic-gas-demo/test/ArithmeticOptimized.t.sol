// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "forge-std/Test.sol";
import "../src/ArithmeticOptimized.sol";

contract ArithmeticOptimizedTest is Test {
    ArithmeticOptimized public arithmetic;

    function setUp() public {
        arithmetic = new ArithmeticOptimized();
    }

    function testAdd() public {
        uint256 result = arithmetic.add(10, 5);
        assertEq(result, 15);
    }

    function testSubtract() public {
        uint256 result = arithmetic.subtract(10, 5);
        assertEq(result, 5);
    }

    function testMultiply() public {
        uint256 result = arithmetic.multiply(10, 5);
        assertEq(result, 50);
    }

    function testDivide() public {
        uint256 result = arithmetic.divide(10, 5);
        assertEq(result, 2);
    }

    // The optimized subtract function uses unchecked, so it will NOT revert on underflow.
    // This test demonstrates the behavioral change and potential risk of optimization.
    // In a real project, you MUST ensure the inputs are safe before using `unchecked`.
    function testSubtractUnderflow() public {
        // This will now return a very large number (2^256 - 5) instead of reverting.
        uint256 result = arithmetic.subtract(5, 10);
        assertEq(result, 2**256 - 5); // Underflow result
    }

    function testDivideByZero() public {
        vm.expectRevert("Cannot divide by zero");
        arithmetic.divide(10, 0);
    }
}