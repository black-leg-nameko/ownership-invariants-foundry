// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @notice Adapter/probe interface for mapping ownership invariants (a-f) to Foundry checks.
/// @dev Production contracts can remain unchanged; implement this interface in an adapter layer.
interface IOwnershipSystem {
    // ===== Universe iteration =====
    function tokenUniverseLength() external view returns (uint256);
    function tokenUniverseAt(uint256 index) external view returns (uint256 tokenId);

    function opUniverseLength() external view returns (uint256);
    function opUniverseAt(uint256 index) external view returns (bytes32 tid);

    function classUniverseLength() external view returns (uint256);
    function classUniverseAt(uint256 index) external view returns (uint256 classId);

    // ===== Read model for invariant checks =====

    /// @notice Normalized nonzero owner-candidate set for the global asset represented by tokenId.
    /// @dev This corresponds to Cand(g,t) in the paper. The adapter should remove duplicates.
    function candidateOwners(uint256 tokenId) external view returns (address[] memory owners);

    /// @notice Aggregated state for one operation instance.
    /// @dev Sequence values are monotone logical event-order counters; zero means absent.
    function opState(bytes32 tid)
        external
        view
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
        );

    /// @notice Quantity accounting for a token class.
    function amountState(uint256 classId)
        external
        view
        returns (uint256 lockedAmount, uint256 mintedAmount, uint256 inFlightAmount);

    /// @notice Count of same-normalized-observation/different-interpretation conflicts.
    function determinismViolationCount() external view returns (uint256);

    // ===== Actions for fuzz handler =====
    function setSourceOwner(uint256 tokenId, address owner) external;
    function setWrappedOwner(uint256 tokenId, address owner) external;
    function setOffchainOwner(uint256 tokenId, address owner) external;

    function lock(bytes32 tid, uint256 classId, address owner, uint256 amount) external;
    function sendMsg(bytes32 tid) external;
    function mint(bytes32 tid, address to) external;
    function consume(bytes32 tid) external;
    function finalize(bytes32 tid, bytes32 observationHash, bytes32 interpretationHash) external;
}
