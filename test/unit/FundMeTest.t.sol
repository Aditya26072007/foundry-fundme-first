// SPDX-License-Identifier: MIT

pragma solidity 0.8.19;

import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {FundMe} from "../../src/FundMe.sol";
import {HelperConfig} from "../../script/HelperConfig.s.sol";
import {Test, console} from "forge-std/Test.sol";
import {StdCheats} from "forge-std/StdCheats.sol";
import {MockV3Aggregator} from "../mock/MockV3Aggregator.sol";

contract FundMeTest is StdCheats, Test{

    uint256 constant STARTING_USER_BALANCE =10 ether;
    address public constant USER = address(1);
    uint8 public constant DECIMALS = 8;
    int256 public constant INITIAL_PRICE = 2000e8; // $2000 in 8 decimal places
    uint160 constant USER_NUMBER = 10;

    FundMe public fundme;
    HelperConfig public helperconfig;
    function setUp() external{
        DeployFundMe deployer = new DeployFundMe();
        (fundme, helperconfig) = deployer.deployFundMe();
        vm.deal(USER, STARTING_USER_BALANCE);
    }
    function testpricefeediscorrect() public{
        address priceFEED=helperconfig.getConfigByChainId(block.chainid).priceFeed;
        fundme = new FundMe(priceFEED);
        assert(address(fundme.getPriceFeed())==priceFEED);
    }

    function onlyownercanwithdraw() public{
        vm.prank(USER);
        vm.expectRevert();
        fundme.withdraw();
    }

    function testFundFailsWithoutEnoughETH() public {
    vm.expectRevert();
    fundme.fund();
    }

    function testfundermappingiscorrect() public {
        vm.prank(USER);
        fundme.fund{value: 0.1 ether}();

        uint256 amountFunded = fundme.getAddressToAmountFunded(USER);
        assert(amountFunded == 0.1 ether);
    }


    function testversion() public view {
        uint256 version = fundme.getVersion();
        assert(version == 4);
    }


    function testAddsFunderToArrayOfFunders() public {
        vm.startPrank(USER);
        fundme.fund{value: 0.1 ether}();
        vm.stopPrank();

        address funder = fundme.getFunder(0);
        assertEq(funder, USER);
    }

    function testWithdrawFromASingleFunder() public {
        vm.prank(fundme.getOwner());
        fundme.fund{value: 0.1 ether}();
        // Arrange
        uint256 startingFundMeBalance = address(fundme).balance;
        uint256 startingOwnerBalance = fundme.getOwner().balance;

        // vm.txGasPrice(GAS_PRICE);
        // uint256 gasStart = gasleft();
        // // Act
        vm.startPrank(fundme.getOwner());
        fundme .withdraw();
        vm.stopPrank();

        // uint256 gasEnd = gasleft();
        // uint256 gasUsed = (gasStart - gasEnd) * tx.gasprice;

        // Assert
        uint256 endingFundMeBalance = address(fundme).balance;
        uint256 endingOwnerBalance = fundme.getOwner().balance;
        assertEq(endingFundMeBalance, 0);
        assertEq(
            startingFundMeBalance + startingOwnerBalance,
            endingOwnerBalance // + gasUsed
        );
    }


    function testWithdrawFromMultipleFunders() public {

        vm.prank(fundme.getOwner());
        fundme.fund{value: 0.1 ether}();
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 2 + USER_NUMBER;// address(1) is already being used above, use of USER_NUMBER constant to avoid collision of any same address na aa jaye isliye bada number se start kar rahe hai

        uint256 originalFundMeBalance = address(fundme).balance; // This is for people running forked tests!

        for (uint160 i = startingFunderIndex; i < numberOfFunders + startingFunderIndex; i++) {
            // we get hoax from stdcheats
            // prank + deal
            hoax(address(i), STARTING_USER_BALANCE);
            fundme.fund{value: 0.1 ether}();
        }

        uint256 startingFundedeBalance = address(fundme).balance;
        uint256 startingOwnerBalance = fundme.getOwner().balance;

        vm.startPrank(fundme.getOwner());
        fundme.withdraw();
        vm.stopPrank();

        assert(address(fundme).balance == 0);
        assert(startingFundedeBalance + startingOwnerBalance == fundme.getOwner().balance);

        uint256 expectedTotalValueWithdrawn = ((numberOfFunders) * 0.1 ether) + originalFundMeBalance;
        uint256 totalValueWithdrawn = fundme.getOwner().balance - startingOwnerBalance;

        assert(expectedTotalValueWithdrawn == totalValueWithdrawn);
    }
}