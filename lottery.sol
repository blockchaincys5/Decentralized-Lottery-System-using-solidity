// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;
contract Lottery
{
    address  manager;
    address payable[]  players;
    address payable  winner;

    mapping(address => string) participantName;
    
    uint startTime;
    uint endTime;

    constructor()
    {
        manager=msg.sender;
    }
     
    function startLottery(uint _startTime, uint _endTime) public 
    {
        require(manager==msg.sender,"You are not the Manager!");

        startTime=block.timestamp+_startTime;
        endTime=block.timestamp+_endTime;
    }

    function participate(string memory _name) public payable
    {
        uint currentTime=block.timestamp;
        require(currentTime>=startTime, "Lottery has not been started yet! ");
        require(currentTime<=endTime,"Lottery has Ended! ");
        require(msg.value==1 ether,"Please pay 1 ether only!");

        players.push(payable(msg.sender));
        participantName[msg.sender]=_name;
    }

    function getBalance() public view returns(uint)
    {
        require(manager==msg.sender,"You are not the Manager!");
        return address(this).balance;
    }

    function pickWinner() public returns(address)
    {
        require(manager==msg.sender,"You are not the manager!");
        require(players.length>=3,"Players are less than 3!");
        require(block.timestamp>endTime,"Lottery has not ended yet!");

        uint r=uint(keccak256(abi.encodePacked(block.timestamp, block.prevrandao, players.length)));
        uint index = r%players.length;
        winner=players[index];
        winner.transfer(getBalance());
        return winner;
    }

    function showWinner() public view returns(string memory,string memory,address)
    {
        require(winner != address(0),"Winner not chosen yet!");
        return ("Winner is: ",participantName[winner] ,winner);
    }
}