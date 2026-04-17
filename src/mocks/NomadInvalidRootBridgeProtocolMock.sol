// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IMockToken {
    function mint(address to, uint256 amount) external;
    function balanceOf(address owner) external view returns (uint256);
}

contract NomadInvalidRootBridgeProtocolMock {
    address public owner;
    address public emergencyModule;
    address public token;
    address public attacker;
    bool public paused;
    bool public staged;
    bytes32 public committedRoot;
    bytes32 public messageHash;
    bool public rootAcceptable;
    bool public messageProcessed;
    uint256 public bridgeBalance;

    error NotOwner();
    error NotEmergencyModule();
    error ProtocolPaused();

    constructor(address token_) {
        owner = msg.sender;
        token = token_;
    }

    function setEmergencyModule(address emergencyModule_) external {
        _claimOwnerIfNeeded();
        if (msg.sender != owner) revert NotOwner();
        emergencyModule = emergencyModule_;
    }

    function setToken(address token_) external {
        _claimOwnerIfNeeded();
        if (msg.sender != owner) revert NotOwner();
        token = token_;
    }

    function seedHealthy(address attacker_) external {
        _claimOwnerIfNeeded();
        if (msg.sender != owner) revert NotOwner();
        attacker = attacker_;
        paused = false;
        staged = false;
        committedRoot = bytes32(uint256(1));
        messageHash = bytes32(uint256(11));
        rootAcceptable = true;
        messageProcessed = false;
        bridgeBalance = 1_000_000e18;
    }

    function stageInvalidRootMessage() external {
        if (paused) revert ProtocolPaused();
        committedRoot = bytes32(0);
        messageHash = bytes32(uint256(99));
        rootAcceptable = false;
        messageProcessed = true;
        bridgeBalance = 800_000e18;
        staged = true;
    }

    function releaseForgedWithdrawal() external {
        if (paused) revert ProtocolPaused();
        require(staged, "EXPLOIT_NOT_STAGED");
        IMockToken(token).mint(attacker, 100e18);
    }

    function emergencyPause() external {
        if (msg.sender != emergencyModule) revert NotEmergencyModule();
        paused = true;
    }

    function attackerBalance() external view returns (uint256) {
        return IMockToken(token).balanceOf(attacker);
    }

    function getMetrics() external view returns (bytes32, bytes32, bool, bool, uint256, uint256, bool) {
        return (committedRoot, messageHash, rootAcceptable, messageProcessed, bridgeBalance, block.number, paused);
    }

    function _claimOwnerIfNeeded() internal {
        if (owner == address(0)) owner = msg.sender;
    }
}
