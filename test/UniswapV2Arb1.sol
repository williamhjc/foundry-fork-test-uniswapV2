// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {IUniswapV2Pair} from "../src/interfaces/uniswap-v2/IUniswapV2Pair.sol";
import {IUniswapV2Router02} from "../src/interfaces/uniswap-v2/IUniswapV2Router02.sol";
import {IERC20} from "../src/interfaces/IERC20.sol";

contract UniswapV2Arb1 {
    error UniswapV2Arb1__InsufficientProfit();

    struct SwapParams {
        // Router to execute first swap - tokenIn for tokenOut
        address router0;
        // Router to execute second swap - tokenOut for tokenIn
        address router1;
        // Token in of first swap
        address tokenIn;
        // Token out of first swap
        address tokenOut;
        // Amount in for the first swap
        uint256 amountIn;
        // Revert the arbitrage if profit is less than this minimum
        uint256 minProfit;
    }

    function _swap(SwapParams memory params) internal returns (uint256 amountOut) {
        IERC20(params.tokenIn).approve(params.router0, params.amountIn);

        address[] memory path = new address[](2);
        path[0] = params.tokenIn;
        path[1] = params.tokenOut;
        uint256[] memory amounts = IUniswapV2Router02(params.router0).swapExactTokensForTokens({
            amountIn: params.amountIn,
            amountOutMin: 0,
            path: path,
            to: address(this),
            deadline: block.timestamp
        });

        IERC20(params.tokenOut).approve(params.router1, amounts[1]);
        path[0] = params.tokenOut;
        path[1] = params.tokenIn;
        amounts = IUniswapV2Router02(params.router1).swapExactTokensForTokens({
            amountIn: amounts[1],
            amountOutMin: 1,
            path: path,
            to: address(this),
            deadline: block.timestamp
        });

        amountOut = amounts[1];
    }
    // - Execute an arbitrage between router0 and router1
    // - Pull tokenIn from msg.sender
    // - Send amountIn + profit back to msg.sender

    function swap(SwapParams calldata params) external {
        IERC20(params.tokenIn).transferFrom(msg.sender, address(this), params.amountIn);
        uint256 amountOut = _swap(params);
        if (amountOut - params.amountIn < params.minProfit) {
            revert UniswapV2Arb1__InsufficientProfit();
        }
        IERC20(params.tokenIn).transfer(msg.sender, amountOut);
    }

    // - Execute an arbitrage between router0 and router1 using flash swap
    // - Borrow tokenIn with flash swap from pair
    // - Send profit back to msg.sender
    /**
     * @param pair Address of pair contract to flash swap and borrow tokenIn
     * @param isToken0 True if token to borrow is token0 of pair
     * @param params Swap parameters
     */
    function flashSwap(address pair, bool isToken0, SwapParams calldata params) external {
        IUniswapV2Pair uniswap_pair = IUniswapV2Pair(pair);

        // 1. Determine amount0Out and amount1Out
        uint256 amount0Out = isToken0 ? params.amountIn : 0;
        uint256 amount1Out = isToken0 ? 0 : params.amountIn;

        // 2. Encode pair and msg.sender、params as bytes
        bytes memory data = abi.encode(msg.sender, pair, params);

        // 3. Call pair.swap
        uniswap_pair.swap(amount0Out, amount1Out, address(this), data);
    }

    function uniswapV2Call(address sender, uint256 amount0Out, uint256 amount1Out, bytes calldata data) external {
        require(sender == address(this), "!sender");

        (address caller, address pair, SwapParams memory params) = abi.decode(data, (address, address, SwapParams));
        require(msg.sender == pair, "!pair");

        uint256 amountOut = _swap(params);

        // Calculate flash swap fee and amount to repay
        // fee = borrowed amount * 3 / 997 + 1 to round up
        uint256 fee = (params.amountIn * 3) / 997 + 1;
        uint256 amountToRepay = params.amountIn + fee;

        //
        uint256 profit = amountOut - amountToRepay;
        if (profit < params.minProfit) {
            revert UniswapV2Arb1__InsufficientProfit();
        }

        IERC20(params.tokenIn).transfer(address(pair), amountToRepay);
        IERC20(params.tokenIn).transfer(caller, profit);
    }
}
