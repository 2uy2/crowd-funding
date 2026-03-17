// SPDX-License-Identifier: MIT
pragma solidity 0.8.33;

import {Test,console} from "forge-std/Test.sol";
import {Crowdfunding} from"src/Crowdfunding.sol";
import {MockV3Aggregator , MockV3Aggregator} from "@chainlink/contracts/src/v0.8/tests/MockV3Aggregator.sol";
import {DeployCrowdfunding} from "script/DeployCrowdfunding.s.sol";
import{Constant} from "script/Constant.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
contract CrowdfundingTest is Test {
    Crowdfunding public crowdfunding;
    address public ethPriceFeed;

    address public constant USER = address(1);

    uint256 public constant INITIAL_USER_BALANCE = 100 ether;
    uint256 public constant USER_AMOUNT_FUNDING = 5 ether;
    event Funded(address indexed funder, uint256 value);
    event Withdrawn(uint256 value);

    function setUp() external { //function setUp() được chạy lại trước mỗi test function.
        DeployCrowdfunding deployer = new DeployCrowdfunding();
        (crowdfunding,)=deployer.run();
       
        vm.deal(USER,INITIAL_USER_BALANCE);//dùng để cấp ETH cho một địa chỉ trong môi trường test.
    }  

    modifier funded(){
        vm.prank(USER);//dùng để giả lập địa chỉ msg.sender khi gọi hàm tiếp theo.
        crowdfunding.fund{value:USER_AMOUNT_FUNDING}();//nghĩa là gọi hàm fund() và gửi kèm ETH vào contract.

        _;
    }
   
    function test_revert_fund() public {
        //revert if user not pay enough eth
        vm.expectRevert("no available amount");//dùng trong test để nói rằng: Transaction tiếp theo phải bị revert (thất bại). Nếu không revert thì test sẽ fail.
        vm.prank(USER);
        crowdfunding.fund();

    }
    function test_can_fund() public {
        uint256 beforeUserBal = USER.balance; 
   
        uint256 beforeContractBal = address(crowdfunding).balance;
        vm.expectEmit();//dùng để kiểm tra xem một event có được emit hay không khi chạy test smart contract.
        emit Crowdfunding.Funded(USER,USER_AMOUNT_FUNDING);
        vm.prank(USER);//dùng để giả lập địa chỉ msg.sender khi gọi hàm tiếp theo.
        crowdfunding.fund{value:USER_AMOUNT_FUNDING}();//nghĩa là gọi hàm fund() và gửi kèm ETH vào contract.
        uint256 afterUserBal = USER.balance;
       
        uint256 afterContractBal = address(crowdfunding).balance; //assertEq so sánh
        assertEq(beforeUserBal - USER_AMOUNT_FUNDING ,afterUserBal);
        assertEq(beforeContractBal + USER_AMOUNT_FUNDING ,afterContractBal);
        assertEq(crowdfunding.s_funderToAmount(USER),USER_AMOUNT_FUNDING);
        assertTrue(crowdfunding.s_isFunders(USER));//kiểm tra tue false
        assertEq(crowdfunding.s_funders(0),USER);
        assertEq(crowdfunding.getFundersLength(),1);
    }
    function test_revert_withdraw() public {
        //revert if not owner 
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector,USER));
        vm.prank(USER);
        crowdfunding.withdraw(); 
    }

    function test_can_withdraw () public funded {
        address owner = crowdfunding.owner();
        uint256 beforeOwnerBalance = owner.balance;
        uint256 beforeContractBal = address(crowdfunding).balance;
        vm.expectEmit();
        emit Crowdfunding.Withdrawn(beforeContractBal);
        vm.prank(owner);
        crowdfunding.withdraw();
        uint256 afterOwnerBalance = owner.balance;
        uint256 afterContractBal = address(crowdfunding).balance;
        assertEq(beforeOwnerBalance + beforeContractBal ,afterOwnerBalance);
        assertEq(afterContractBal,0);
    }
}