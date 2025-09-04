//SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import { console2 } from "../lib/forge-std/src/console2.sol";
import { Ownable } from "../lib/openzeppelin-contracts/contracts/access/Ownable.sol";

// Good luck!

contract EthStreaming is Ownable {
    error EthStreaming__InvalidAccount(address);
    error EthStreaming__InsufficientFunds();
    error EthStreaming__CannotWithdrawMoreThanCap();
    error EthStreaming__EthTransferFailure(address);
    error EthStreaming__InsufficientAmountUnlocked();
    error EthStreaming__FundsLocked();
    // Events

    event AddStream(address recipient, uint256 cap);
    event Withdraw(address recipient, uint256 amount);

    struct Stream {
        uint256 cap;
        uint256 lastWithdrawnTime;
        uint256 withdrawn;
        bool activeStream;
    }

    uint256 private immutable i_unlockTime;
    mapping(address => Stream) private streams;

    constructor(uint256 _unlockTime) Ownable(msg.sender) {
        i_unlockTime = _unlockTime;
    }

    // Function to receive ETH and anyone can pay
    receive() external payable { }

    // Function to add a stream
    function addStream(address recipient, uint256 cap) external onlyOwner {
        if (!streams[recipient].activeStream) {
            streams[recipient] = Stream(cap, 0, 0, true);
        }
        streams[recipient].cap = cap;
        emit AddStream(recipient, cap);
    }

    function withdraw(uint256 amount) external {
        Stream storage s = streams[msg.sender];
        if (!s.activeStream) revert EthStreaming__InvalidAccount(msg.sender);
        if (address(this).balance < amount) {
            revert EthStreaming__InsufficientFunds();
        }
        if (s.cap < amount) revert EthStreaming__CannotWithdrawMoreThanCap();

        // compute unlocked in this cycle
        uint256 timeElapsed = block.timestamp - s.lastWithdrawnTime;
        // money unlocked till now
        uint256 unlocked = (timeElapsed * s.cap) / i_unlockTime;
        // add any leftover (cap - withdrawn) if previous unlocked was not used fully
        //money available after previous withdrawls
        uint256 available = unlocked - s.withdrawn;
        if (available + s.withdrawn > s.cap) {
            available = s.cap - s.withdrawn;
        } else {
            available = unlocked - s.withdrawn;
        }

        if (amount > available) {
            revert EthStreaming__InsufficientAmountUnlocked();
        }

        // update withdrawn
        s.withdrawn += amount;

        // reset when all the money is withdrawn during the cycle and next cycle starts then
        if (s.withdrawn >= s.cap) {
            s.lastWithdrawnTime = block.timestamp;
            s.withdrawn = 0;
        }

        (bool success,) = payable(msg.sender).call{ value: amount }("");
        if (!success) revert EthStreaming__EthTransferFailure(msg.sender);

        emit Withdraw(msg.sender, amount);
    }
}
