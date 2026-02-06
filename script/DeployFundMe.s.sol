//SPDX-License-Identifier:MIT
pragma solidity ^0.8.19;
import {FundMe} from "../src/FundMe.sol";
import {Script} from "forge-std/Script.sol";
import {HelperConfig} from "./HelperConfig.s.sol";

contract DeployFundMe is Script{

function deployFundMe() public returns(FundMe,HelperConfig){
    HelperConfig helperconfig=new HelperConfig();
    address priceFeed = helperconfig.getConfigByChainId(block.chainid).priceFeed;
    vm.startBroadcast();
    FundMe fundme =new FundMe(priceFeed);//constructor mai price feed ka address chala gaya
    vm.stopBroadcast();
    return (fundme,helperconfig);
}



    function run() external returns(FundMe,HelperConfig){
        return deployFundMe();
    }
}