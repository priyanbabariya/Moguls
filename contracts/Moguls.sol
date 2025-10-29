// SPDX-License-Identifier: MIT 

pragma solidity ^0.8.26;

import "./Contest.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/token/ERC20/ERC20Upgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";

contract Moguls is Initializable , ERC20Upgradeable , OwnableUpgradeable{

    address public owner1;
    uint public platformFee;

    enum ContestStatus {
        initiated,
        started,
        ended,
        distributed,
        refunded
    }
     struct ContestStructContest { 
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

    mapping(uint => ContestStructContest) public contestPandascorMatchIdData;
    
    function initializer_fun(uint _platformFee) public initializer{
        __ERC20_init("Moguls", "MT");
        __Ownable_init(msg.sender);
        owner1 = owner();
        platformFee = _platformFee;
    }

    function changePlatformFee(uint _platformFee , address _contestContractAddress) onlyOwner public {
        platformFee = _platformFee;
        Contest(payable(_contestContractAddress)).updatePlatformFee(platformFee);  
    }

    function getPlatformFee() public view returns (uint){
        return platformFee;
    }

    function manageContestData(uint _contestId , uint _contestType , uint _entryFee , uint _pandaScoreMatchId , uint _contestStartTime , uint _contestEndTime , string memory _slug) public {
        contestPandascorMatchIdData[_contestId] = ContestStructContest(_contestId , new address[](0) ,_contestType , _entryFee , _pandaScoreMatchId , _contestStartTime , _contestEndTime , _slug , ContestStatus.initiated ); 
    }

    function getContestData(uint _contestId) public view returns (ContestStructContest memory) {
        return contestPandascorMatchIdData[_contestId];
    }
}
