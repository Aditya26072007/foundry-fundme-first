// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import{AggregatorV3Interface}from "@contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
import{PriceConverter}from "./priceconverter.sol";

contract FundMe{

    error NotOwner();
    error InsufficientFunds();

uint256 constant MINIMUM_USD=50 * 1e18;//50 unit with 18 decimals
//uint256 constant MINIMUM_USD=50 eth;//50 eth with 8 decimals
address private immutable i_owner;
AggregatorV3Interface private s_pricefeed;
address[] private s_funders;
mapping(address=>uint256) private s_addressToAmountFunded;//adress ne kitna fund diya



constructor(address pricefeed){
i_owner=msg.sender;
s_pricefeed=AggregatorV3Interface(pricefeed);//Interface needs address to start
}

modifier onlyowner{
    if(msg.sender!=i_owner){
        revert NotOwner();
    }
    _;
}

function fund() public payable{
    if(PriceConverter.getconversionrate(msg.value,s_pricefeed)<MINIMUM_USD){
        revert InsufficientFunds();
    }
    s_funders.push(msg.sender);
    s_addressToAmountFunded[msg.sender]+=msg.value; }

    function withdraw() public onlyowner{
        // amount funded of every funder should be set to 0
        for(uint i=0;i<s_funders.length;i++){
            address funder = s_funders[i];
            s_addressToAmountFunded[funder]=0;
        }
        // now funders address should be deleted
        s_funders= new address[](0);

        // now withdraw the funds
        (bool callSuccess,)=payable(i_owner).call{value:address(this).balance}("");
        require(callSuccess,"Call failed");
    }

  function getAddressToAmountFunded(address fundingAddress) public view returns (uint256) {
        return s_addressToAmountFunded[fundingAddress];
    }

    function getVersion() public view returns (uint256) {
        return s_pricefeed.version();
    }

    function getFunder(uint256 index) public view returns (address) {
        return s_funders[index];
    }

    function getOwner() public view returns (address) {
        return i_owner;
    }

    function getPriceFeed() public view returns (AggregatorV3Interface) {
        return s_pricefeed;
    }
}