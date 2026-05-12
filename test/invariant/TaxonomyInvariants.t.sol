// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../../src/interfaces/IOwnershipSystem.sol";
import "../../src/mock/MockOwnershipSystem.sol";
import "./TaxonomyHandler.t.sol";

/// @notice Invariant test suite mapped from ownership invariants (a-f).
/// @dev Replace MockOwnershipSystem in setUp() with a concrete adapter to test another system.
contract TaxonomyInvariants is Test {
    IOwnershipSystem internal sys;
    TaxonomyHandler internal handler;

    function setUp() public {
        sys = IOwnershipSystem(address(new MockOwnershipSystem()));
        handler = new TaxonomyHandler(sys);
        targetContract(address(handler));
    }

    /// (a) Unique legitimate owner across all adapter-exposed representations.
    function invariant_A_uniqueLegitimateOwner() public view {
        uint256 n = sys.tokenUniverseLength();
        for (uint256 i = 0; i < n; i++) {
            uint256 tokenId = sys.tokenUniverseAt(i);
            address[] memory owners = sys.candidateOwners(tokenId);
            _assertNormalizedCandidateSet(owners);
            assertLe(owners.length, 1, "Invariant (a): multiple owner candidates");
        }
    }

    /// (b) Safety fragment only: no destination-side mint without a source-side lock.
    function invariant_B_noOrphanMint() public view {
        uint256 n = sys.opUniverseLength();
        for (uint256 i = 0; i < n; i++) {
            bytes32 tid = sys.opUniverseAt(i);
            (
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
            ) = sys.opState(tid);
            sendCount;
            consumed;
            classId;
            amount;
            lockSeq;
            sendSeq;
            mintSeq;
            finalSeq;
            interpSeq;
            lastOwnEventSeq;
            if (mintCount > 0) {
                assertGt(lockCount, 0, "Invariant (b): orphan mint");
            }
        }
    }

    /// (c) Temporal consistency approximation:
    /// after finalization, interpretation changes require a new ownership-relevant event.
    function invariant_C_finalizedChangesAreExplained() public view {
        uint256 n = sys.opUniverseLength();
        for (uint256 i = 0; i < n; i++) {
            bytes32 tid = sys.opUniverseAt(i);
            (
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
            ) = sys.opState(tid);
            lockCount;
            sendCount;
            mintCount;
            consumed;
            classId;
            amount;
            lockSeq;
            sendSeq;
            mintSeq;
            if (finalSeq > 0 && interpSeq > finalSeq) {
                assertGt(lastOwnEventSeq, finalSeq, "Invariant (c): unexplained interpretation change");
            }
        }
    }

    /// (d) Determinism under same observations, via adapter instrumentation.
    function invariant_D_noDeterminismConflict() public view {
        assertEq(sys.determinismViolationCount(), 0, "Invariant (d): non-deterministic interpretation");
    }

    /// (e) Causal closure and consume-once constraints.
    function invariant_E_causalClosureAndConsumeOnce() public view {
        uint256 n = sys.opUniverseLength();
        for (uint256 i = 0; i < n; i++) {
            bytes32 tid = sys.opUniverseAt(i);
            (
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
            ) = sys.opState(tid);
            classId;
            amount;
            finalSeq;
            interpSeq;
            lastOwnEventSeq;

            if (mintCount > 0) {
                assertEq(lockCount, 1, "Invariant (e): mint without unique lock");
                assertEq(sendCount, 1, "Invariant (e): mint without unique send");
                assertLe(mintCount, 1, "Invariant (e): replay/double mint");
                assertGt(lockSeq, 0, "Invariant (e): missing lock order");
                assertGt(sendSeq, 0, "Invariant (e): missing send order");
                assertGt(mintSeq, 0, "Invariant (e): missing mint order");
                assertLe(lockSeq, sendSeq, "Invariant (e): send before lock");
                assertLt(sendSeq, mintSeq, "Invariant (e): mint before send");
            }

            if (consumed) {
                assertEq(mintCount, 1, "Invariant (e): consumed without single mint");
            }
        }
    }

    /// (f) Supply conservation with adapter-exposed in-flight accounting.
    function invariant_F_supplyConservation() public view {
        uint256 n = sys.classUniverseLength();
        for (uint256 i = 0; i < n; i++) {
            uint256 classId = sys.classUniverseAt(i);
            (uint256 locked, uint256 minted, uint256 inFlight) = sys.amountState(classId);
            assertEq(locked, minted + inFlight, "Invariant (f): locked != minted + inFlight");
        }
    }

    function _assertNormalizedCandidateSet(address[] memory owners) internal pure {
        for (uint256 i = 0; i < owners.length; i++) {
            assertTrue(owners[i] != address(0), "candidate owner set contains zero");
            for (uint256 j = i + 1; j < owners.length; j++) {
                assertTrue(owners[i] != owners[j], "candidate owner set contains duplicate");
            }
        }
    }
}
