// SPDX-License-Identifier: MIT
pragma solidity 0.8.33;
import {Test,console} from "forge-std/Test.sol";
import {DeployCrowdfunding} from "script/DeployCrowdfunding.s.sol";
import {Crowdfunding} from "src/Crowdfunding.sol";
import {WithdrawCrowdfunding} from "script/Interactions.s.sol";
contract InteractionsTest is Test {
    Crowdfunding public crowdfunding ;
    WithdrawCrowdfunding public withdrawCrowdfunding;
    address public constant USER = address(1);
    uint256 public constant USER_INITIAL_BALANCE = 100 ether;
    uint256 public constant USER_AMOUNT_FUNDING = 5 ether;
    function setUp() external{
        DeployCrowdfunding deployer = new DeployCrowdfunding();
        (crowdfunding, )= deployer.run();

        withdrawCrowdfunding = new WithdrawCrowdfunding() ;
        vm.deal(USER,USER_INITIAL_BALANCE);


    }
    function test_can_fund_AndWithdrawFromCrowdunding() public {
        address owner = crowdfunding.owner();

        uint256 beforeUserBalance = USER.balance;

        vm.prank(USER);
        crowdfunding.fund{value: USER_AMOUNT_FUNDING}();

        withdrawCrowdfunding.withdrawFromCrowdfunding(address(crowdfunding));

        uint256 afterUserBalance = USER.balance;

        assertEq(beforeUserBalance - USER_AMOUNT_FUNDING, afterUserBalance);
        assertEq(address(crowdfunding).balance, 0);
    }
}