// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "../interfaces/IOwnershipSystem.sol";

/// @notice Skeleton adapter for connecting production contracts or monitoring state to IOwnershipSystem.
/// @dev Replace TODOs with project-specific wiring. Keep this layer separate from production logic.
abstract contract OwnershipSystemAdapter is IOwnershipSystem {
    function tokenUniverseLength() public view virtual override returns (uint256) {
        revert("TODO");
    }

    function tokenUniverseAt(uint256) public view virtual override returns (uint256) {
        revert("TODO");
    }

    function opUniverseLength() public view virtual override returns (uint256) {
        revert("TODO");
    }

    function opUniverseAt(uint256) public view virtual override returns (bytes32) {
        revert("TODO");
    }

    function classUniverseLength() public view virtual override returns (uint256) {
        revert("TODO");
    }

    function classUniverseAt(uint256) public view virtual override returns (uint256) {
        revert("TODO");
    }

    function candidateOwners(uint256) public view virtual override returns (address[] memory) {
        revert("TODO");
    }

    function opState(bytes32)
        public
        view
        virtual
        override
        returns (uint64, uint64, uint64, bool, uint256, uint256, uint64, uint64, uint64, uint64, uint64, uint64)
    {
        revert("TODO");
    }

    function amountState(uint256)
        public
        view
        virtual
        override
        returns (uint256, uint256, uint256)
    {
        revert("TODO");
    }

    function determinismViolationCount() public view virtual override returns (uint256) {
        revert("TODO");
    }

    function setSourceOwner(uint256, address) public virtual override {
        revert("TODO");
    }

    function setWrappedOwner(uint256, address) public virtual override {
        revert("TODO");
    }

    function setOffchainOwner(uint256, address) public virtual override {
        revert("TODO");
    }

    function lock(bytes32, uint256, address, uint256) public virtual override {
        revert("TODO");
    }

    function sendMsg(bytes32) public virtual override {
        revert("TODO");
    }

    function mint(bytes32, address) public virtual override {
        revert("TODO");
    }

    function consume(bytes32) public virtual override {
        revert("TODO");
    }

    function finalize(bytes32, bytes32, bytes32) public virtual override {
        revert("TODO");
    }
}
