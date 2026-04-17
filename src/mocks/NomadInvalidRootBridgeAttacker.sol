// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./NomadInvalidRootBridgeProtocolMock.sol";

contract NomadInvalidRootBridgeAttacker {
    NomadInvalidRootBridgeProtocolMock public immutable protocol;

    constructor(address target) {
        protocol = NomadInvalidRootBridgeProtocolMock(target);
    }

    function stageExploit() external {
        protocol.stageInvalidRootMessage();
    }

    function completeExploit() external {
        protocol.releaseForgedWithdrawal();
    }
}
