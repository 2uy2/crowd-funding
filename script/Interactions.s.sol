// SPDX-License-Identifier: MIT
pragma solidity 0.8.33;
import {Script,console} from "forge-std/Script.sol"; 
import {DevOpsTools} from "lib/foundry-devops/src/DevOpsTools.sol";
import {Crowdfunding} from "src/Crowdfunding.sol";

contract FundCrowdfunding is Script {
    function fundToCrowdfunding (address crowdfundingAddress) public {
        vm.startBroadcast();//Chúng dùng để gửi transaction thật lên blockchain (hoặc Anvil / testnet) thay vì chỉ chạy mô phỏng.Bắt đầu chế độ broadcast transaction.
        Crowdfunding(payable(crowdfundingAddress)).fund{value:0.01 ether}();
        vm.stopBroadcast();//Kết thúc quá trình broadcast,Các lệnh tiếp theo không gửi transaction nữa,Chỉ chạy như code bình thường (simulation).
        console.log("fund to crowdfunding contract success");
    }
    function run() external{
        address contractAddress = DevOpsTools.get_most_recent_deployment("Crowdfunding", block.chainid);
        fundToCrowdfunding(contractAddress);
    }
}
contract WithdrawCrowdfunding is Script {
    function withdrawFromCrowdfunding(address crowdfundingAddress) public {
        vm.startBroadcast();//Chúng dùng để gửi transaction thật lên blockchain (hoặc Anvil / testnet) thay vì chỉ chạy mô phỏng.Bắt đầu chế độ broadcast transaction.
        Crowdfunding(payable(crowdfundingAddress)).withdraw();
        vm.stopBroadcast();//Kết thúc quá trình broadcast,Các lệnh tiếp theo không gửi transaction nữa,Chỉ chạy như code bình thường (simulation).
        console.log("withraw from crowdfunding contract success");
    }
    function run() external{
        address contractAddress = DevOpsTools.get_most_recent_deployment("Crowdfunding", block.chainid);
        withdrawFromCrowdfunding(contractAddress);
    }
}