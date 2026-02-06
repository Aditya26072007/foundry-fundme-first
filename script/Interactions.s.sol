//SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

//made to test interactions with FundMe contract and test integration test
import {Script, console2} from "forge-std/Script.sol";
import {FundMe} from "../src/FundMe.sol";
import {DevOpsTools} from "../lib/foundry-devops/src/DevOpsTools.sol";
//Its main purpose is to automatically find the most recent deployed address of a contract

contract FundFundMe is Script{
    uint256 constant SEND_AMOUNT=0.1 ether;

    function Fundfundme(address mostRecentlyDeployed) public{
        vm.startBroadcast();
        FundMe(payable(mostRecentlyDeployed)).fund{value:SEND_AMOUNT}();
        vm.stopBroadcast();
    }
        function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
        Fundfundme(mostRecentlyDeployed);
    }

}

contract withdrawFundMe is Script{
    function withdrawfundme(address mostRecentlyDeployed) public{
        vm.startBroadcast();
        FundMe(payable(mostRecentlyDeployed)).withdraw();
        vm.stopBroadcast();
    }
        function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
        withdrawfundme(mostRecentlyDeployed);
    }
}