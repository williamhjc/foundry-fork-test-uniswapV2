# Uniswap V2 Testing Project

## Overview

This project focuses on testing and learning the core functionalities of Uniswap V2 through forking and implementing test contracts. It includes Solidity smart contracts designed to interact with Uniswap V2's key features, such as arbitrage, flash swaps, TWAP (Time-Weighted Average Price) oracles, and liquidity provision. The project uses Foundry for testing and development.

## Project Structure

The repository contains several smart contracts, each targeting specific Uniswap V2 functionalities:

### 1. UniswapV2Arb1

- **Purpose**: Implements an arbitrage contract that performs swaps between two Uniswap V2 routers to exploit price differences.
- Key Features
  - Executes arbitrage by swapping `tokenIn` for `tokenOut` on one router and back on another.
  - Supports flash swaps to borrow tokens from a Uniswap V2 pair.
  - Enforces a minimum profit threshold to ensure profitability.
- Files
  - `UniswapV2Arb1.sol`: Main arbitrage contract with swap and flash swap functionality.

### 2. UniswapV2Arb2

- **Purpose**: Another arbitrage contract focusing on flash swaps between two Uniswap V2 pairs.
- Key Features
  - Borrows tokens via flash swap from one pair and swaps on another pair.
  - Calculates the amount to borrow using Uniswap's `getAmountOut` formula.
  - Ensures profitability with a minimum profit check.
- Files
  - `UniswapV2Arb2.sol`: Arbitrage contract with flash swap logic.

### 3. UniswapV2FlashSwap

- **Purpose**: Demonstrates a basic flash swap implementation for borrowing tokens from a Uniswap V2 pair.
- Key Features
  - Borrows a specified amount of either `token0` or `token1` from a pair.
  - Handles repayment with the required flash swap fee (0.3%).
  - Includes safety checks to ensure the caller and pair are valid.
- Files
  - `UniswapV2FlashSwap.sol`: Flash swap contract.
  - `UniswapV2FlashSwapTest.sol`: Foundry test suite for flash swap functionality.

### 4. UniswapV2Twap

- **Purpose**: Implements a TWAP oracle based on Uniswap V2 pair prices.
- Key Features
  - Tracks cumulative prices for `token0` and `token1` to calculate TWAP.
  - Uses a minimum wait period (300 seconds) for updates to ensure meaningful averages.
  - Provides a `consult` function to get the TWAP price for a given token and amount.
- Files
  - `UniswapV2Twap.sol`: TWAP oracle contract.
  - `UniswapV2TwapTest.sol`: Foundry test suite for TWAP calculations.

### 5. UniswapV2LiquidityTest

- **Purpose**: Tests liquidity provision and removal on a Uniswap V2 pair.
- Key Features
  - Adds liquidity to a DAI/WETH pair using the Uniswap V2 router.
  - Removes liquidity and verifies token balances.
- Files
  - UniswapV2LiquidityTest.sol`: Foundry test suite for liquidity operations.

## Installation

To set up and run the project locally, follow these steps:

1. **Clone the Repository**:

   ```bash
   git clone https://github.com/williamhjc/foundry-fork-test-uniswapV2.git
   cd foundry-fork-test-uniswapV2
   ```

2. **Install Dependencies**:
   Ensure you have [Foundry](https://book.getfoundry.sh/) installed. Then run:

   ```bash
   forge install
   ```

3. **Compile Contracts**:

   ```bash
   forge build
   ```

4. **Run Tests**:
   Execute the test suite to verify contract functionality:

   ```bash
   forge test
   ```

## Testing

The project uses Foundry's testing framework to validate contract behavior. Key test files include:

- `UniswapV2FlashSwapTest.sol`: Tests flash swap functionality with DAI/WETH pair.
- `UniswapV2TwapTest.sol`: Verifies TWAP calculations under different conditions (e.g., stable and changing prices).
- `UniswapV2LiquidityTest.sol`: Ensures correct liquidity addition and removal.

To run specific tests, use:

```bash
forge test --match-path test/UniswapV2FlashSwapTest.sol
```

## Usage

This project is intended for educational purposes and should not be used in production. To interact with the contracts:

1. Deploy the contracts on a forked Ethereum mainnet or testnet using Foundry.
2. Use the provided test suites to simulate arbitrage, flash swaps, TWAP queries, or liquidity operations.
3. Modify the contract parameters (e.g., token addresses, amounts, or routers) to experiment with different scenarios.

## Dependencies

- **Solidity**: Version 0.8.24
- **Foundry**: For compiling, testing, and deploying contracts
- **Uniswap V2 Interfaces**: Imported for interacting with Uniswap V2 pairs and routers
- **OpenZeppelin IERC20**: For standard ERC20 token interactions

## Notes

- The contracts assume familiarity with Uniswap V2's architecture, including pairs, routers, and flash swaps.
- The TWAP implementation is a simplified version inspired by Uniswap's example oracle and is not suitable for production use.
- Ensure you have sufficient token balances (e.g., DAI, WETH) in tests, which are simulated using Foundry's `deal` cheatcode.
- Flash swaps require careful handling of fees (0.3% of borrowed amount) to avoid reverts.

## License

This project is licensed under the MIT License. See the `SPDX-License-Identifier` in each contract for details.
