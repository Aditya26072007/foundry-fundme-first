//SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {FundFundMe, withdrawFundMe} from "../../script/Interactions.s.sol";
import {FundMe} from "../../src/FundMe.sol";
import {HelperConfig} from "../../script/HelperConfig.s.sol";
import {Test, console} from "forge-std/Test.sol";
import {StdCheats} from "forge-std/StdCheats.sol";

contract InteractionsTest is Test{


    uint256 public constant SEND_VALUE=0.1 ether;//just to make sure we are sending some eth

    FundMe fundMe;
    HelperConfig helperconfig;
    uint256 constant STARTING_USER_BALANCE =10 ether;
    address public constant USER = address(1); //create a adddress
    function setup() external {
        helperconfig=new HelperConfig();
        fundMe = new FundMe(helperconfig.getConfigByChainId(block.chainid).priceFeed);
        vm.deal(USER,STARTING_USER_BALANCE);
    }
    function UsercanFundAndOwnerWithdraw()public{
        uint256 preuserbalance=address(USER).balance;
        uint256 preownerbalance=address(fundMe.getOwner()).balance;
        uint256 precontractbalance=address(fundMe).balance;


        vm.prank(USER);//the next tx will be sent by USER address
        fundMe.fund{value:SEND_VALUE}();


        withdrawFundMe withdrawfundMe = new withdrawFundMe();
        withdrawfundMe.withdrawfundme(address(fundMe));

        uint256 afteruserbalance=address(USER).balance;
        uint256 afterownerbalance=address(fundMe.getOwner()).balance;
        uint256 aftercontractbalance=address(fundMe).balance;

        assert(aftercontractbalance==0);
        assert(afterownerbalance==preownerbalance+precontractbalance+SEND_VALUE);
        assert(afteruserbalance==preuserbalance - SEND_VALUE);


    }
}