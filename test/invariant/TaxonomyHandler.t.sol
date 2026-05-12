// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../../src/interfaces/IOwnershipSystem.sol";

/// @notice Fuzz action handler for ownership invariant tests.
/// @dev Reverts are swallowed so the fuzzer keeps exploring reachable states.
contract TaxonomyHandler is Test {
    IOwnershipSystem internal immutable sys;

    constructor(IOwnershipSystem _sys) {
        sys = _sys;
    }

    function actSetSourceOwner(uint256 seed, address owner) external {
        try sys.setSourceOwner(_boundedToken(seed), owner) {} catch {}
    }

    function actSetWrappedOwner(uint256 seed, address owner) external {
        try sys.setWrappedOwner(_boundedToken(seed), owner) {} catch {}
    }

    function actSetOffchainOwner(uint256 seed, address owner) external {
        try sys.setOffchainOwner(_boundedToken(seed), owner) {} catch {}
    }

    function actLock(uint256 seed, address owner, uint256 amount) external {
        try sys.lock(_tid(seed), _boundedClass(seed), owner, bound(amount, 1, 1_000_000)) {} catch {}
    }

    function actSend(uint256 seed) external {
        try sys.sendMsg(_tid(seed)) {} catch {}
    }

    function actMint(uint256 seed, address to) external {
        try sys.mint(_tid(seed), to) {} catch {}
    }

    function actConsume(uint256 seed) external {
        try sys.consume(_tid(seed)) {} catch {}
    }

    function actFinalize(uint256 seed, bytes32 obsHash, bytes32 interpHash) external {
        try sys.finalize(_tid(seed), obsHash, interpHash) {} catch {}
    }

    function _tid(uint256 seed) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked("tid", seed));
    }

    function _boundedToken(uint256 seed) internal pure returns (uint256) {
        return (seed % 10_000) + 1;
    }

    function _boundedClass(uint256 seed) internal pure returns (uint256) {
        return (seed % 1_000) + 1;
    }
}
