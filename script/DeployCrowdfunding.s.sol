// SPDX-License-Identifier: MIT
pragma solidity 0.8.33;

import {Script,console} from "forge-std/Script.sol"; 
import {Crowdfunding} from "src/Crowdfunding.sol";
import {HeplerConfig} from "./HelperConfig.s.sol";

contract DeployCrowdfunding is Script {
    Crowdfunding crowdfunding;
    HeplerConfig heplerConfig;
    function run() external returns (Crowdfunding,HeplerConfig) {
        heplerConfig = new HeplerConfig();
        address ethUsdPriceFeed = heplerConfig.getNetworkConfig(block.chainid).ethUsdPriceFeed;//block.chainid là ID của blockchain hiện tại mà contract đang chạy.
        console.log("ETH/USD price feed address",ethUsdPriceFeed);  

        vm.startBroadcast();
        crowdfunding = new Crowdfunding(ethUsdPriceFeed);
        vm.stopBroadcast();

        return (crowdfunding,heplerConfig);
    }
}