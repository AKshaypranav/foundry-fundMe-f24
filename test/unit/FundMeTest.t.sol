//SPDX-License-Identifier:MIT
pragma solidity ^0.8.18;
import {Test,console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract FumdMeTest is Test {
FundMe fundMe;
address USER=makeAddr("user");
uint256 constant SEND_VALUE =0.1 ether;
uint256 constant STARTING_BALANCE =10 ether;
//uint256 constant GAS_PRICE =1;
    function setUp() external {
         //fundMe =new FundMe(0x694AA1769357215DE4FAC081bf1f309aDC325306);
         DeployFundMe deployFundMe=new DeployFundMe();
         fundMe =deployFundMe.run();
         vm.deal(USER,STARTING_BALANCE);
    }

    function testMinimumDollarsIsfive() public view {
     assertEq(fundMe.MINIMUM_USD(),5e18);
    }
    function testOwnerIsMsgSender() public view {
        
        assertEq ( fundMe.getOwner(), msg.sender);
    }
    function testPriceFeedVersionIsAccurate() public view {
        uint256 version =fundMe.getVersion();
        assertEq(version ,4);
    }
    function testFundFails() public {
      vm.expectRevert();

       fundMe.fund();
    }
    function testFundUpdate () public {
        vm.prank(USER);
        fundMe.fund{value:SEND_VALUE}();
        uint256 amountFunded =fundMe.getAddressToAmountFunded(USER);
        assertEq(amountFunded,SEND_VALUE);
    }
    function testAddsFunderToArrayOffunders() public {
        vm.prank(USER);
        fundMe.fund{value:SEND_VALUE}();
     address funder =fundMe.getFunder(0);
     assertEq(funder,USER);

    }
modifier funded(){
    vm.prank(USER);
    fundMe.fund{value:SEND_VALUE}();
    _;
}



    function testOnlyOwnerCanWithdraw()public funded{
        vm.prank(USER);
        fundMe.fund{value:SEND_VALUE}();
         vm.prank(USER);
        vm.expectRevert();
       
        fundMe.withdraw();
    }
    function testWitdrawAmount ()public funded {
        //Arrange
        
        uint256 startingOwnerBalanceFunded =fundMe.getOwner().balance;
        uint256 startingFundMeBalance =address (fundMe).balance;
//Act

/*uint256 gasStart=gasleft();
vm.txGasPrice(GAS_PRICE);*/
   vm.prank(fundMe.getOwner());
   fundMe.withdraw();
  /* uint256 gasEnd =gasleft();
   uint256 gasUsed =(gasStart - gasEnd) * tx.gasprice;
   console.log(gasUsed);*/
   //Assert 
   uint256 endingOwnerBalance =fundMe.getOwner().balance;
   uint256 endingFundMeBalance =address (fundMe).balance;
   assertEq(endingFundMeBalance,0);
   assertEq(startingOwnerBalanceFunded+startingFundMeBalance ,endingOwnerBalance);

    }
    function testWithdrawMaximumFunders () public {
        uint160 numberofFunders=10;
        uint160 startingFundedIndex =2;
        for (uint160 i=startingFundedIndex ;i < numberofFunders;i++){
            hoax(address(i),SEND_VALUE);
            fundMe.fund{value:SEND_VALUE}();
        }
        //Arrange
        
        uint256 startingOwnerBalanceFunded =fundMe.getOwner().balance;
        uint256 startingFundMeBalance =address (fundMe).balance;
//Act
   vm.startPrank(fundMe.getOwner());
   fundMe.withdraw();
   vm.stopPrank();
   //Assert 
  // uint256 endingOwnerBalance =fundMe.getOwner().balance;
   //uint256 endingFundMeBalance =address (fundMe).balance;
   assertEq(address(fundMe).balance ,0 );
   assertEq(startingOwnerBalanceFunded + startingFundMeBalance , fundMe.getOwner().balance);

    }
    function testWithdrawMaximumFundersCheaper () public {
        uint160 numberofFunders=10;
        uint160 startingFundedIndex =2;
        for (uint160 i=startingFundedIndex ;i < numberofFunders;i++){
            hoax(address(i),SEND_VALUE);
            fundMe.fund{value:SEND_VALUE}();
        }
        //Arrange
        
        uint256 startingOwnerBalanceFunded =fundMe.getOwner().balance;
        uint256 startingFundMeBalance =address (fundMe).balance;
//Act
   vm.startPrank(fundMe.getOwner());
   fundMe.cheaperWithdraw();
   vm.stopPrank();
   //Assert 
  // uint256 endingOwnerBalance =fundMe.getOwner().balance;
   //uint256 endingFundMeBalance =address (fundMe).balance;
   assertEq(address(fundMe).balance ,0 );
   assertEq(startingOwnerBalanceFunded + startingFundMeBalance , fundMe.getOwner().balance);

    }
}