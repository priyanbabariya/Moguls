// SPDX-License-Identifier: MIT

pragma solidity ^0.8.26;

import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/token/ERC20/ERC20Upgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "./Moguls.sol";

contract Contest is Initializable , ERC20Upgradeable , OwnableUpgradeable{

    address public owner1;
    uint public platformFee;
    uint public contestCount;
    address public mogulsAddress;

    enum ContestStatus {
        initiated,
        started,
        ended,
        distributed,
        refunded
    }

     struct ContestStruct { 
        uint contestId;
        address[] user_wallet_address;
        uint contestType;
        uint entryFee;
        uint pandaScoreMatchId;
        uint contestStartTime;
        uint contestEndTime;
        string slug;
        ContestStatus status;
    }

    mapping(uint => ContestStruct) public contestData;

    function initializer_fun(address _mogulsAddress) public initializer{
        require(_mogulsAddress != address(0) , "Error: Invalid address. Please enter a valid address.");
        __ERC20_init("Moguls", "MT");
        __Ownable_init(msg.sender);
        owner1 = owner();
        mogulsAddress = _mogulsAddress;
        platformFee = Moguls(mogulsAddress).getPlatformFee();
        contestCount = 0;
    }

    function updatePlatformFee(uint _platformFee) public {
        platformFee = _platformFee;
    }

    function createContest(uint _contestType , uint _entryFee , uint _pandaScoreMatchId , uint _contestStartTime , uint _contestEndTime , string memory _slug) onlyOwner public {
        require(_contestType > 0 , "Error: Invalid contest type. Please provide a valid contest type.");
        require(_entryFee > 0 , "Error: Invalid entry fee. Please enter a valid amount.");
        require(_pandaScoreMatchId >= 0 , "Error: Invalid pandaScoreMatchId. Please provide a valid match ID.");
        require(_contestStartTime > 0 , "invalid contestStartTime");
        require(_contestEndTime > 0 , "invalid endtime");
        require(keccak256(abi.encodePacked(_slug)) != keccak256(abi.encodePacked("")) , "Error: Invalid slug. Please provide a valid slug.");
        require(_contestEndTime > _contestStartTime , "Error: Contest end time must be greater than the contest start time.");
        require(_contestType == 2 || _contestType == 10 , "Error: Invalid contest type. Please enter a valid contest type.");
        contestData[contestCount] = ContestStruct(contestCount , new address[](0) , _contestType , _entryFee , _pandaScoreMatchId ,  _contestStartTime , _contestEndTime , _slug , ContestStatus.initiated); 

        Moguls(mogulsAddress).manageContestData(contestCount , _contestType , _entryFee , _pandaScoreMatchId , _contestStartTime , _contestEndTime , _slug);
        contestCount += 1;
        _mint(msg.sender, contestCount);
    }

    function addUser(address _userWallet, uint _contestId) public payable {
        require(msg.value >= contestData[_contestId].entryFee  , "Error: Insufficient payment detected. Please pay the required amount to enter the contest.");
        require(block.timestamp < contestData[_contestId].contestStartTime , "Error: Contest already started. Entry is no longer allowed.");
        require(_userWallet != address(0) , "Error: Invalid address. Please enter a valid address.");
        require(_contestId >= 0 && _contestId < contestCount , "Error: Invalid contestId. Please provide a valid contest ID.");
        (bool isSuccess , ) = payable(address(this)).call{value: msg.value}("");
        require(isSuccess , "Error: Payment failed. Please try again.");

        contestData[_contestId].user_wallet_address.push(_userWallet);
    }

    receive() external payable {}

    function distributeWinningFee(uint _contestId , address[] memory _winners) onlyOwner public payable {
        require(_winners.length <= contestData[_contestId].user_wallet_address.length / contestData[_contestId].contestType , "Error: Invalid winners data. Please check and provide correct information.");
        require(contestData[_contestId].status == ContestStatus.ended , "Error: Fee already distributed or refunded. Duplicate distribution or refund is not allowed.");
        require(_contestId >= 0 && _contestId < contestCount , "Error: Invalid contestId. Please provide a valid contest ID.");

        uint playerLength = _winners.length;
        uint totalDistributableAmount = (contestData[_contestId].entryFee * contestData[_contestId].user_wallet_address.length) - ((contestData[_contestId].entryFee * contestData[_contestId].user_wallet_address.length) * platformFee) / 100;
        uint playerPayableValue = totalDistributableAmount / _winners.length;
        
        for(uint i = 0 ; i < playerLength ; i++){
            payable(_winners[i]).transfer(playerPayableValue);
        }

        contestData[_contestId].status = ContestStatus.distributed;
    }

    function contestStarted(uint _contestId) public onlyOwner {
        require(_contestId >= 0 && _contestId < contestCount , "Error: Invalid contestId. Please provide a valid contest ID.");
        require(block.timestamp >= contestData[_contestId].contestStartTime , "Error: Invalid function call. Please check the function parameters and try again.");

        contestData[_contestId].status = ContestStatus.started;
    }

    function contestEnded(uint _contestId) public onlyOwner {
        require(_contestId >= 0 && _contestId < contestCount , "Error: Invalid contestId. Please provide a valid contest ID.");
        require(block.timestamp >= contestData[_contestId].contestEndTime , "Error: Invalid function call. Please check the function parameters and try again.");

        contestData[_contestId].status = ContestStatus.ended;
    }

    function refundMoney(uint _contestId) onlyOwner public payable {
        require(contestData[_contestId].contestStartTime + 1 < block.timestamp , "Error: Action not allowed. 24 hours have not passed yet.");
        require(contestData[_contestId].status == ContestStatus.initiated  , "Error: Fee already distributed or refunded. Duplicate distribution or refund is not allowed.");

        uint totalPlayer = contestData[_contestId].user_wallet_address.length;
        
        for(uint i = 0 ; i < totalPlayer ; i++){
            payable(contestData[_contestId].user_wallet_address[i]).transfer(contestData[_contestId].entryFee);
        }

        contestData[_contestId].status = ContestStatus.refunded;       
    }

    function getContest(uint _contestId) public view returns (ContestStruct memory) {
        require(_contestId >= 0 && _contestId < contestCount , "Error: Invalid contestId. Please provide a valid contest ID.");

        return contestData[_contestId];
    }

    function updateContest(uint _contestId , uint _contestType , uint _entryFee , uint _updatedPandaScoreMatchId , uint _contestStartTime , uint _contestEndTime , string memory _slug) public onlyOwner {
        require(_contestId >= 0 && _contestId < contestCount , "Error: Invalid contestId. Please provide a valid contest ID.");
        require(_contestStartTime > block.timestamp , "Error: Invalid start time. Please provide a valid start time.");
        require(_contestEndTime > block.timestamp , "Error: Start time is invalid. Please enter a valid start time.");
        require(_contestType > 0 , "Error: Invalid contest type. Please provide a valid contest type.");
        require(_entryFee > 0 , "Error: Invalid entry fee. Please enter a valid amount.");
        require(_contestId >= 0 , "Error: Invalid pandaScoreMatchId. Please provide a valid match ID.");
        require(keccak256(abi.encodePacked(_slug)) != keccak256(abi.encodePacked("")) , "Error: Invalid slug. Please provide a valid slug.");
        require(_contestEndTime > _contestStartTime , "Error: Contest end time must be greater than the contest start time.");

        contestData[_contestId] = ContestStruct(contestData[_contestId].contestId,  contestData[_contestId].user_wallet_address , _contestType, _entryFee , _updatedPandaScoreMatchId  , _contestStartTime , _contestEndTime , _slug , contestData[_contestId].status);
    }
}
