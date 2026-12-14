// SPDX-License-Identifier: AGPL-3.0
pragma solidity ^0.8.24;

/// @notice Répartit chaque paiement reçu : 10 % fondateur, 90 % trésorerie communautaire (multisig).
/// Version testnet uniquement : audit humain obligatoire avant le mainnet.
contract RevenueSplitter {
    address public immutable founder;
    address public immutable communityTreasury;
    uint256 public constant FOUNDER_BPS = 1000; // 10 %
    bool public paused;
    address public immutable guardian; // multisig DAO

    mapping(address => uint256) public owed;

    event Received(address from, uint256 amount);

    constructor(address _founder, address _treasury, address _guardian) {
        founder = _founder;
        communityTreasury = _treasury;
        guardian = _guardian;
    }

    receive() external payable {
        require(!paused, "paused");
        uint256 f = (msg.value * FOUNDER_BPS) / 10_000;
        owed[founder] += f;
        owed[communityTreasury] += msg.value - f;
        emit Received(msg.sender, msg.value);
    }

    function withdraw() external {
        uint256 amount = owed[msg.sender];
        owed[msg.sender] = 0;
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "transfer failed");
    }

    function setPaused(bool p) external {
        require(msg.sender == guardian, "not guardian");
        paused = p;
    }
}
