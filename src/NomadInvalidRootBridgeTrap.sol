// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ITrap} from "./ITrap.sol";
import {TrapAlert} from "./TrapTypes.sol";

interface INomadInvalidRootBridgeTarget {
    function getMetrics() external view returns (bytes32 committedRoot, bytes32 messageHash, bool rootAcceptable, bool messageProcessed, uint256 bridgeBalance, uint256 blockNumber, bool paused);
}

contract NomadInvalidRootBridgeTrap is ITrap {
    address public constant TARGET = address(0x0000000000000000000000000000000000001001);
    bytes32 public constant INVARIANT_ID = keccak256("NOMAD_INVALID_ROOT_ACCEPTANCE");
    uint256 public constant REQUIRED_SAMPLES = 3;

    struct CollectOutput {
    address target;
    bytes32 committedRoot;
    bytes32 messageHash;
    bool rootAcceptable;
    bool messageProcessed;
    uint256 bridgeBalance;
    uint256 blockNumber;
    bool paused;
    }

    function collect() external view returns (bytes memory) {
        if (TARGET.code.length == 0) {
            return abi.encode(CollectOutput({
                target: TARGET,
                committedRoot: bytes32(uint256(1)),
            messageHash: bytes32(uint256(11)),
            rootAcceptable: true,
            messageProcessed: false,
            bridgeBalance: 1_000_000e18,
                blockNumber: block.number,
                paused: false
            }));
        }
        try INomadInvalidRootBridgeTarget(TARGET).getMetrics() returns (bytes32 committedRoot, bytes32 messageHash, bool rootAcceptable, bool messageProcessed, uint256 bridgeBalance, uint256 blockNumber, bool paused) {
            return abi.encode(CollectOutput({
                target: TARGET,
                committedRoot: committedRoot,
                messageHash: messageHash,
                rootAcceptable: rootAcceptable,
                messageProcessed: messageProcessed,
                bridgeBalance: bridgeBalance,
                blockNumber: blockNumber,
                paused: paused
            }));
        } catch {
            return abi.encode(CollectOutput({
                target: TARGET,
                committedRoot: bytes32(uint256(1)),
            messageHash: bytes32(uint256(11)),
            rootAcceptable: true,
            messageProcessed: false,
            bridgeBalance: 1_000_000e18,
                blockNumber: block.number,
                paused: false
            }));
        }
    }

    function shouldRespond(bytes[] calldata data) external pure returns (bool, bytes memory) {
        if (data.length < REQUIRED_SAMPLES) return (false, bytes(""));
        CollectOutput memory latest = abi.decode(data[0], (CollectOutput));
        CollectOutput memory oldest = abi.decode(data[data.length - 1], (CollectOutput));
        if ((latest.messageProcessed && !latest.rootAcceptable) || latest.bridgeBalance + 100e18 < oldest.bridgeBalance) {
            TrapAlert memory alert = TrapAlert({
                invariantId: INVARIANT_ID,
                target: latest.target,
                observed: latest.bridgeBalance,
                expected: oldest.bridgeBalance,
                blockNumber: latest.blockNumber,
                context: abi.encode(latest.committedRoot, latest.messageHash, latest.rootAcceptable, latest.messageProcessed, latest.bridgeBalance)
            });
            return (true, abi.encode(alert));
        }
        return (false, bytes(""));
    }

}
