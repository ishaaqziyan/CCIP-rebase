//SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/*
@title RebaseToken
@author Ishaaq Ziyan
@notice This is an ERC20 token contract that represents a rebase token. 
 */

contract RebaseToken is ERC20 {
    error RebaseToken__InterestRateCanOnlyDecrease(uint256 oldInterestRate, uint256 newInterestRate);

    uint256 private constant PRECISION_FACTOR = 1e18; // Precision factor for interest calculations
    uint256 private s_interestRate = 5e10; // 5% interest rate, represented in basis points (1e18 = 100%); 
    mapping (address => uint256) public s_userInterestRate; // Mapping to track user interest rate
    mapping (address => uint256) public s_userLastUpdatedTimestamp; // Mapping to track the last updated timestamp for each user

    event InterestRateSet(uint256 newInterestRate);
    constructor() ERC20("RebaseToken", "RBT") {}

    /*Set InterestRate */
    function setInterestRate(uint256 _newInterestRate) external {
        if (_newInterestRate < s_interestRate) {
            revert RebaseToken__InterestRateCanOnlyDecrease(s_interestRate, _newInterestRate);
        }
        s_interestRate = _newInterestRate;
        emit InterestRateSet(_newInterestRate);
    }

    /*Mint Function */
    function mint(address _to, uint256 amount) external {
        _mintAccruedInterest(_to);
        s_userInterestRate[_to] = s_interestRate; 
        _mint(_to, amount);
    }

    function balanceOf(address _user) public view override returns (uint256) {
       //get the current principal balance (the number of tokens that is actually minted to the user)
       // multiple the principal balance by the interest rate since the last update to get the total balance including interest
       // return the sum of the principal balance and the interest
       return super.balanceOf(_user) * _calculateUserAccumulatedInterestSinceLastUpdate(_user) / PRECISION_FACTOR;
    }

    // Calculate the accumulated interest for a user since their last update
    function _calculateUserAccumulatedInterestSinceLastUpdate(address _user) internal view returns (uint256 linearInterest) {
        // calcuate accumulated interest since last update
        // this is going to be linear growth with time
        // 1. calcualte the time since since the alst update
        // 2. amount of linear growth
        uint256 timeElapsed = block.timestamp - s_userLastUpdatedTimestamp[_user];
        linearInterest = PRECISION_FACTOR + (s_userInterestRate[_user] * timeElapsed);
    }

    function _mintAccruedInterest(address _user) internal {
        // [1] find their current balance of rebase tokens that have been minted to the user
        // [2] calculate thei current balance including any interest -> balanceOf
        // calcualte the number of tokens that need to be minted to the user -> (2) - (1)
        // call _mint to mint the tokens to the user
        // set the users last updated timestamp 
        s_userLastUpdatedTimestamp[_user] = block.timestamp;

    }
    
    /*Gets user interest rate for the user*/
    function getUserInterestRate(address _user) external view returns (uint256) {
        return s_userInterestRate[_user];
    }



}
