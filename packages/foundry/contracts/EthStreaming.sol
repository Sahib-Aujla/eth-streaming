//SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import { console2 } from "../lib/forge-std/src/console2.sol";
import { Ownable } from "../lib/openzeppelin-contracts/contracts/access/Ownable.sol";

// Good luck!

contract EthStreaming is Ownable {
    // Events
    event AddStream(address recipient, uint256 cap);
    event Withdraw(address recipient, uint256 amount);

    uint256 private immutable i_unlockTime;

    // Constructor
    constructor(uint256 _unlockTime) Ownable(msg.sender) {
        i_unlockTime = _unlockTime;
    }

    // Function to receive ETH
    receive() external payable { }

    // Function to add a stream
    function addStream(address recipient, uint256 cap) external { }

    // Function to withdraw ETH
    function withdraw(uint256 amount) external { }
}
