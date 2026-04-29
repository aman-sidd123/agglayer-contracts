// SPDX-License-Identifier: AGPL-3.0
pragma solidity 0.8.28;

import "../../lib/PolygonConsensusBase.sol";
import "../../interfaces/IPolygonPessimisticConsensus.sol";

contract PolygonPessimisticConsensus is
    PolygonConsensusBase,
    IPolygonPessimisticConsensus
{
    uint32 public constant CONSENSUS_TYPE = 0;

    // Legacy storage values from PolygonValidiumEtrog. There is no collision because `PolygonPessimisticConsensus` has no storage but is a good practice
    // to keep them here for caution in case of future upgrades or changes.
    /// @custom:oz-renamed-from dataAvailabilityProtocol
    address private _legacyDataAvailabilityProtocol;
    /// @custom:oz-renamed-from isSequenceWithDataAvailabilityAllowed
    bool private _legacyIsSequenceWithDataAvailabilityAllowed;

    /**
     * @param _globalExitRootManager Global exit root manager address
     * @param _pol POL token address
     * @param _bridgeAddress Bridge address
     * @param _rollupManager Rollup manager address
     */
    constructor(
        IAgglayerGER _globalExitRootManager,
        IERC20Upgradeable _pol,
        IAgglayerBridge _bridgeAddress,
        AgglayerManager _rollupManager
    )
        PolygonConsensusBase(
            _globalExitRootManager,
            _pol,
            _bridgeAddress,
            _rollupManager
        )
    {}

    /**
     * Note Return the necessary consensus information for the proof hashed.
     *
     * Implements the ConsensusType1 formula used by the agglayer SP1
     * pessimistic proof program (pessimistic-proof-core aggchain_data):
     *
     *   multisig_hash = keccak256(uint256(threshold=1) ++ bytes12(0) ++ trustedSequencer)
     *   aggchain_hash = keccak256(uint32(1) ++ bytes32(0) ++ bytes32(0) ++ multisig_hash)
     */
    function getConsensusHash() public view returns (bytes32) {
        // Step 1: multisig_hash of a 1-of-1 signer set (threshold=1, single signer=trustedSequencer)
        bytes32 multisigHash = keccak256(
            abi.encodePacked(
                uint256(1),       // threshold = 1, encoded as 32-byte big-endian
                uint96(0),        // 12 zero bytes to left-pad the address to 32 bytes
                trustedSequencer  // 20-byte address
            )
        );

        // Step 2: aggchain_hash with ConsensusType1, no aggchain vkey/params
        return keccak256(
            abi.encodePacked(
                uint32(1),   // ConsensusType1 (4 bytes big-endian)
                bytes32(0),  // empty aggchain_vkey_hash
                bytes32(0),  // empty aggchain_params
                multisigHash // 32 bytes
            )
        );
    }
}
