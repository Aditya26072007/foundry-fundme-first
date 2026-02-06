//SPDX-License-Identifier:MIT
pragma solidity 0.8.19;

import{AggregatorV3Interface}from "@contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

library PriceConverter {
    //Call Chainlink price converter           
    function getPrice(AggregatorV3Interface pricefeed /*type of Aggregator*/) internal view returns (uint256){
        (,int256 answer,,,)=pricefeed.latestRoundData();
        //MINIMUM_USD is in 18 decimal places
        //answer is in 8 decimal places
        //to make both in same decimal places multiply answer by 1e10
        return uint256(answer * 1e10);//now answer is in 18 decimal places
    }
            
    function getconversionrate(uint256 ethAmount,AggregatorV3Interface pricefeed) public view returns (uint256){
        return (getPrice(pricefeed) * ethAmount )/ 1e18;
    }
    
    
    
     }