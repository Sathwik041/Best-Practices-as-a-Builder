// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title GasOptimization
 * @dev Demonstrates common gas optimization techniques.
 */
contract GasOptimization {
    // 1. STORAGE PACKING:
    // Variables that fit in a single 32-byte slot should be declared together.
    // Unoptimized:
    // uint256 a; uint8 b; uint256 c; uint8 d; // Uses 4 slots
    
    // Optimized:
    uint256 public a; // Slot 0
    uint256 public c; // Slot 1
    uint8 public b;   // Slot 2
    uint8 public d;   // Slot 2 (packed with b)

    // 2. CONSTANTS AND IMMUTABLES:
    // These do not use storage slots and are cheaper to read.
    uint256 public constant MAX_SUPPLY = 10000;
    address public immutable owner;

    constructor() {
        owner = msg.sender;
    }

    // 3. EFFICIENT LOOPS:
    function unoptimizedSum(uint256[] memory data) public pure returns (uint256) {
        uint256 sum = 0;
        for (uint256 i = 0; i < data.length; i++) {
            sum += data[i];
        }
        return sum;
    }

    function optimizedSum(uint256[] calldata data) public pure returns (uint256) {
        uint256 sum = 0;
        // Cache array length to avoid repeated MLOAD/SLOAD
        uint256 len = data.length;
        
        for (uint256 i = 0; i < len; ) {
            sum += data[i];
            
            // Unchecked increment saves gas by skipping overflow checks (safe here)
            unchecked {
                ++i;
            }
        }
        return sum;
    }
}
