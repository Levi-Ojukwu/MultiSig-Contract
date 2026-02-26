// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SimpleMultiSig {

    error NotOwner();
    error InvalidOwners();
    error InvalidRequiredConfirmations();
    error DuplicateOwner();
    error InvalidOwnerAddress();
    error TransactionAlreadyExecuted();
    error AlreadyConfirmed();
    error NotEnoughConfirmations();

    address[] public owners;
    mapping(address => bool) public isOwner;
    uint public required;

    struct Transaction {
        address to;
        uint amount;
        bool executed;
        uint confirmations;
    }

    Transaction[] public transactions;

    mapping(uint => mapping(address => bool)) public confirmed;

    constructor(address[] memory _owners, uint _required) {

        if (_owners.length == 0) revert InvalidOwners();
        if (_required == 0 || _required > _owners.length)
            revert InvalidRequiredConfirmations();

        for (uint i = 0; i < _owners.length; i++) {
            address owner = _owners[i];

            if (owner == address(0)) revert InvalidOwnerAddress();
            if (isOwner[owner]) revert DuplicateOwner();

            isOwner[owner] = true;
            owners.push(owner);
        }

        required = _required;
    }

    function submitTransaction(address _to, uint _amount) public {

        if (!isOwner[msg.sender]) revert NotOwner();

        transactions.push(
            Transaction({
                to: _to,
                amount: _amount,
                executed: false,
                confirmations: 0
            })
        );
    }

    function confirmTransaction(uint _txId) public {

        if (!isOwner[msg.sender]) revert NotOwner();

        Transaction storage txn = transactions[_txId];

        if (txn.executed) revert TransactionAlreadyExecuted();
        if (confirmed[_txId][msg.sender]) revert AlreadyConfirmed();

        txn.confirmations += 1;
        confirmed[_txId][msg.sender] = true;
    }

    function executeTransaction(uint _txId) public {

        if (!isOwner[msg.sender]) revert NotOwner();

        Transaction storage txn = transactions[_txId];

        if (txn.executed) revert TransactionAlreadyExecuted();
        if (txn.confirmations < required)
            revert NotEnoughConfirmations();

        txn.executed = true;

        payable(txn.to).transfer(txn.amount);
    }

    function getTransactionCount() public view returns (uint) {
        return transactions.length;
    }

    receive() external payable {}
}