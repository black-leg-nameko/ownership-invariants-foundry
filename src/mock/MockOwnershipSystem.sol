// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "../interfaces/IOwnershipSystem.sol";

/// @notice Safe toy lock-and-mint model used to make the artifact runnable out of the box.
/// @dev This is not a bridge implementation. It is a small adapter-shaped model for smoke tests.
contract MockOwnershipSystem is IOwnershipSystem {
    struct Op {
        uint64 lockCount;
        uint64 sendCount;
        uint64 mintCount;
        bool consumed;
        uint256 classId;
        uint256 amount;
        uint64 lockSeq;
        uint64 sendSeq;
        uint64 mintSeq;
        uint64 finalSeq;
        uint64 interpSeq;
        uint64 lastOwnEventSeq;
    }

    uint64 internal seq;
    uint256 internal determinismViolations;

    uint256[] internal tokenUniverse;
    bytes32[] internal opUniverse;
    uint256[] internal classUniverse;

    mapping(uint256 => bool) internal knownToken;
    mapping(bytes32 => bool) internal knownOp;
    mapping(uint256 => bool) internal knownClass;

    mapping(uint256 => address) internal sourceOwner;
    mapping(uint256 => address) internal wrappedOwner;
    mapping(uint256 => address) internal offchainOwner;

    mapping(bytes32 => Op) internal ops;
    mapping(uint256 => uint256) internal lockedByClass;
    mapping(uint256 => uint256) internal mintedByClass;
    mapping(uint256 => uint256) internal inFlightByClass;

    mapping(bytes32 => bool) internal observationSeen;
    mapping(bytes32 => bytes32) internal interpretationByObservation;

    function tokenUniverseLength() external view override returns (uint256) {
        return tokenUniverse.length;
    }

    function tokenUniverseAt(uint256 index) external view override returns (uint256 tokenId) {
        return tokenUniverse[index];
    }

    function opUniverseLength() external view override returns (uint256) {
        return opUniverse.length;
    }

    function opUniverseAt(uint256 index) external view override returns (bytes32 tid) {
        return opUniverse[index];
    }

    function classUniverseLength() external view override returns (uint256) {
        return classUniverse.length;
    }

    function classUniverseAt(uint256 index) external view override returns (uint256 classId) {
        return classUniverse[index];
    }

    function candidateOwners(uint256 tokenId) external view override returns (address[] memory owners) {
        address[3] memory raw;
        raw[0] = sourceOwner[tokenId];
        raw[1] = wrappedOwner[tokenId];
        raw[2] = offchainOwner[tokenId];
        address[3] memory normalized;
        uint256 count;

        for (uint256 i = 0; i < raw.length; i++) {
            address candidate = raw[i];
            if (candidate == address(0)) {
                continue;
            }

            bool duplicate;
            for (uint256 j = 0; j < count; j++) {
                if (normalized[j] == candidate) {
                    duplicate = true;
                    break;
                }
            }
            if (!duplicate) {
                normalized[count++] = candidate;
            }
        }

        owners = new address[](count);
        for (uint256 i = 0; i < count; i++) {
            owners[i] = normalized[i];
        }
    }

    function opState(bytes32 tid)
        external
        view
        override
        returns (
            uint64 lockCount,
            uint64 sendCount,
            uint64 mintCount,
            bool consumed,
            uint256 classId,
            uint256 amount,
            uint64 lockSeq,
            uint64 sendSeq,
            uint64 mintSeq,
            uint64 finalSeq,
            uint64 interpSeq,
            uint64 lastOwnEventSeq
        )
    {
        Op storage o = ops[tid];
        return (
            o.lockCount,
            o.sendCount,
            o.mintCount,
            o.consumed,
            o.classId,
            o.amount,
            o.lockSeq,
            o.sendSeq,
            o.mintSeq,
            o.finalSeq,
            o.interpSeq,
            o.lastOwnEventSeq
        );
    }

    function amountState(uint256 classId)
        external
        view
        override
        returns (uint256 lockedAmount, uint256 mintedAmount, uint256 inFlightAmount)
    {
        return (lockedByClass[classId], mintedByClass[classId], inFlightByClass[classId]);
    }

    function determinismViolationCount() external view override returns (uint256) {
        return determinismViolations;
    }

    function setSourceOwner(uint256 tokenId, address owner) external override {
        _addToken(tokenId);
        sourceOwner[tokenId] = owner;
        wrappedOwner[tokenId] = address(0);
        offchainOwner[tokenId] = address(0);
    }

    function setWrappedOwner(uint256 tokenId, address owner) external override {
        _addToken(tokenId);
        sourceOwner[tokenId] = address(0);
        wrappedOwner[tokenId] = owner;
        offchainOwner[tokenId] = address(0);
    }

    function setOffchainOwner(uint256 tokenId, address owner) external override {
        _addToken(tokenId);
        sourceOwner[tokenId] = address(0);
        wrappedOwner[tokenId] = address(0);
        offchainOwner[tokenId] = owner;
    }

    function lock(bytes32 tid, uint256 classId, address owner, uint256 amount) external override {
        require(tid != bytes32(0), "tid=0");
        require(classId != 0, "class=0");
        require(owner != address(0), "owner=0");
        require(amount > 0, "amount=0");

        Op storage o = ops[tid];
        require(o.lockCount == 0, "already locked");

        _addOp(tid);
        _addClass(classId);

        o.lockCount = 1;
        o.sendCount = 1;
        o.classId = classId;
        o.amount = amount;
        o.lockSeq = _nextSeq();
        o.sendSeq = _nextSeq();
        o.lastOwnEventSeq = o.lockSeq;

        lockedByClass[classId] += amount;
        inFlightByClass[classId] += amount;
    }

    function sendMsg(bytes32 tid) external override {
        Op storage o = ops[tid];
        require(o.lockCount == 1, "no lock");
        require(o.sendCount == 0, "already sent");

        o.sendCount = 1;
        o.sendSeq = _nextSeq();
    }

    function mint(bytes32 tid, address to) external override {
        require(to != address(0), "to=0");

        Op storage o = ops[tid];
        require(o.lockCount == 1, "no lock");
        require(o.sendCount == 1, "no send");
        require(o.mintCount == 0, "already minted");

        o.mintCount = 1;
        o.consumed = true;
        o.mintSeq = _nextSeq();
        o.lastOwnEventSeq = o.mintSeq;

        mintedByClass[o.classId] += o.amount;
        inFlightByClass[o.classId] -= o.amount;
    }

    function consume(bytes32 tid) external override {
        Op storage o = ops[tid];
        require(o.mintCount == 1, "no mint");
        o.consumed = true;
    }

    function finalize(bytes32 tid, bytes32 observationHash, bytes32 interpretationHash) external override {
        Op storage o = ops[tid];
        require(o.lockCount == 1, "unknown op");

        if (observationSeen[observationHash]) {
            require(
                interpretationByObservation[observationHash] == interpretationHash,
                "same observation, different interpretation"
            );
        } else {
            observationSeen[observationHash] = true;
            interpretationByObservation[observationHash] = interpretationHash;
        }

        if (o.finalSeq == 0) {
            o.finalSeq = _nextSeq();
            o.interpSeq = o.finalSeq;
        } else if (o.lastOwnEventSeq > o.finalSeq) {
            o.interpSeq = _nextSeq();
        }
    }

    function _addToken(uint256 tokenId) internal {
        if (!knownToken[tokenId]) {
            knownToken[tokenId] = true;
            tokenUniverse.push(tokenId);
        }
    }

    function _addOp(bytes32 tid) internal {
        if (!knownOp[tid]) {
            knownOp[tid] = true;
            opUniverse.push(tid);
        }
    }

    function _addClass(uint256 classId) internal {
        if (!knownClass[classId]) {
            knownClass[classId] = true;
            classUniverse.push(classId);
        }
    }

    function _nextSeq() internal returns (uint64) {
        seq += 1;
        return seq;
    }
}
