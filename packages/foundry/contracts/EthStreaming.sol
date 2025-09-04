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
    // Events

    event AddStream(address recipient, uint256 cap);
    event Withdraw(address recipient, uint256 amount);

    struct Stream {
        uint256 cap;
        uint256 lastWithdrawnTime;
        bool activeStream;
    }

    uint256 private immutable i_unlockTime;
    mapping(address => Stream) private streams;

    // A Struct required to track an address with timestamp, the amount they can withdraw total withdrawn amount till now
    // Constructor

    constructor(uint256 _unlockTime) Ownable(msg.sender) {
        i_unlockTime = _unlockTime;
    }

    // Function to receive ETH and anyone can pay
    receive() external payable { }

    // Function to add a stream
    function addStream(address recipient, uint256 cap) external onlyOwner {
        if (!streams[recipient].activeStream) {
            streams[recipient] = Stream(cap, block.timestamp, true);
        }
        Stream storage s = streams[recipient];
        s.cap = cap;
        emit AddStream(recipient, cap);
    }

    // Function to withdraw ETH
    function withdraw(uint256 amount) external {
        if (address(this).balance < amount) {
            revert EthStreaming__InsufficientFunds();
        }
        if (!streams[msg.sender].activeStream) {
            revert EthStreaming__InvalidAccount(msg.sender);
        }
        Stream storage s = streams[msg.sender];
        if (s.cap < amount) {
            revert EthStreaming__CannotWithdrawMoreThanCap();
        }
        //happy path scenario
        //calculate if they can withdraw amount
        uint256 unlockTime = s.lastWithdrawnTime + i_unlockTime;
        uint256 timeElapsed = unlockTime - s.lastWithdrawnTime;
        // uint amountToWithdraw=(timeElapsed*s.cap)/unlockTime;
        // if(amount>amountToWithdraw){
        //     revert EthStreaming__InsufficientAmountUnlocked();
        // }
        s.lastWithdrawnTime = block.timestamp;
        (bool success,) = payable(msg.sender).call{ value: amount }("");
        if (!success) {
            revert EthStreaming__EthTransferFailure(msg.sender);
        }

        emit Withdraw(msg.sender, amount);
    }
}
