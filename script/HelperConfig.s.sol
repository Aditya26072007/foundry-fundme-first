// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {MockV3Aggregator} from "../test/mock/MockV3Aggregator.sol";
import {Script, console2} from "forge-std/Script.sol";

contract HelperConfig is Script{
  error HelperConfig__InvalidChainId();
//Used to get adrees of different test and main net
    struct NetworkConfig{
        address priceFeed;//address of price feed
    }
    mapping(uint256 chainId=> NetworkConfig) public networkconfig;
    
    constructor(){
       if(block.chainid==11155111){
        networkconfig[11155111]=getSepoliaEthConfig();
       }
    }
    function getConfigByChainId(uint256 chainId) public returns (NetworkConfig memory) {
        //chainId DeplotFundMe.s.sol mai block.chainid se aayega
        if (networkconfig[chainId].priceFeed != address(0)) {
            return networkconfig[chainId];
        } else if (chainId == 31337) {
            return getOrCreateAnvilEthConfig();
        } else {
            revert HelperConfig__InvalidChainId();
        }
    }
    function getSepoliaEthConfig() public pure returns (NetworkConfig memory){
        NetworkConfig memory sepoliaConfig = NetworkConfig({
            priceFeed: 0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419
        });
        return sepoliaConfig;
    }
        function getOrCreateAnvilEthConfig() public returns (NetworkConfig memory){
        if (networkconfig[block.chainid].priceFeed != address(0)) {
        return networkconfig[block.chainid];}

        vm.startBroadcast();
        MockV3Aggregator mockpriceFeed = new MockV3Aggregator(8, 3120e8);//8 decimal places, price is 3120 * 10^8(when the livesite not working)
                                                            // 8 is construcor argument for decimal places, price=3120.00000000 
        vm.stopBroadcast();
        NetworkConfig memory anvilConfig = NetworkConfig({
            priceFeed: address(mockpriceFeed)
        });
        return anvilConfig;
    }
}