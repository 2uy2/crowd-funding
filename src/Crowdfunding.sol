// SPDX-License-Identifier: MIT
pragma solidity 0.8.33;

import {PriceConverter} from "./lib/PriceConverter.sol";
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract Crowdfunding is Ownable {
    using PriceConverter for address;

    error NoAvailableAmount();

    uint256 public constant MINIMUM_USD = 5e18; // 5 USD in Wei
    
    address public immutable i_ethUsdPriceFeed;

    mapping(address => bool) public s_isFunders;
    mapping(address => uint256) public s_funderToAmount;
    address[] public s_funders;

    event Funded(address indexed funder, uint256 value); //event là từ khóa để khai báo một log event. 
    //Nó dùng để ghi lại log trên blockchain (trong Ethereum và các mạng tương thích EVM) mỗi khi có người gửi tiền vào contract.
    //sau khi event chạy xong sẽ được emit lại
    event Withdrawn(uint256 value);

    receive() external payable {
        fund();
    }

    fallback() external payable {
        fund();
    }

    constructor(address ethUsdPriceFeed) Ownable( msg.sender) { //constructor là một hàm đặc biệt được chạy chỉ một lần duy nhất khi contract được deploy lên blockchain
       
        i_ethUsdPriceFeed = ethUsdPriceFeed;
    }

    

    function fund() public payable { //ETH tự động chuyển vào contract ->contract balance tăng lên
        require(i_ethUsdPriceFeed.getConversionRate(msg.value) >= MINIMUM_USD, "no available amount");

        s_funderToAmount[msg.sender] += msg.value;
        bool isFunded = s_isFunders[msg.sender];

        if (!isFunded) {
            s_funders.push(msg.sender);
            s_isFunders[msg.sender] = true;
        }

        emit Funded(msg.sender, msg.value); //có thể theo dõi những gì đã xảy ra trong smart contract.Được ghi vào transaction log
    }

    function withdraw() public onlyOwner {
        uint256 contractBalance = address(this).balance;
        (bool sent,) = payable(owner()).call{value: address(this).balance}("");
        require(sent, "Failed to send Ether");

        emit Withdrawn(contractBalance);
    }

    // Tìm ra có bao nhiêu người đã đóng góp
    function getFundersLength() public view returns (uint256) {
        return s_funders.length;
    }

   
   
}
