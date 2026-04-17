// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IMockToken {
    function mint(address to, uint256 amount) external;
    function balanceOf(address owner) external view returns (uint256);
}

contract NomadInvalidRootBridgeProtocolMock {
    address public constant DEFAULT_TOKEN = address(0x0000000000000000000000000000000000002002);
    address public token = DEFAULT_TOKEN;
    address public attacker;
    bool public paused;
    bool public staged;
    bytes32 public committedRoot;
    bytes32 public messageHash;
    bool public rootAcceptable;
    bool public messageProcessed;
    uint256 public bridgeBalance;

    function seedHealthy(address attacker_) external {
        attacker = attacker_;
        if (token == address(0)) token = DEFAULT_TOKEN;
        paused = false;
        staged = false;
        committedRoot = bytes32(uint256(1));
        messageHash = bytes32(uint256(11));
        rootAcceptable = true;
        messageProcessed = false;
        bridgeBalance = 1_000_000e18;
    }

    function setToken(address token_) external {
        token = token_;
    }

    function stageInvalidRootMessage() external {
        committedRoot = bytes32(0);
        messageHash = bytes32(uint256(99));
        rootAcceptable = false;
        messageProcessed = true;
        bridgeBalance = 800_000e18;
        staged = true;
    }

    function releaseForgedWithdrawal() external {
        require(!paused, "PROTOCOL_PAUSED");
        require(staged, "EXPLOIT_NOT_STAGED");
        IMockToken(token).mint(attacker, 100e18);
    }

    function pauseAll() external {
        paused = true;
    }

    function attackerBalance() external view returns (uint256) {
        return IMockToken(token).balanceOf(attacker);
    }

    function getMetrics() external view returns (bytes32, bytes32, bool, bool, uint256, uint256, bool) {
        return (committedRoot, messageHash, rootAcceptable, messageProcessed, bridgeBalance, block.number, paused);
    }
}
