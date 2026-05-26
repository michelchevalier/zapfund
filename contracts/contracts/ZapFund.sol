// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// ZapFund — USDC crowdfunding with goal & deadline
contract ZapFund {
    address public owner;
    string  public title;
    uint256 public goal;
    uint256 public deadline;
    bool    public claimed;
    mapping(address => uint256) public contributions;
    event Contributed(address indexed user, uint256 amount);
    event GoalReached(uint256 total);
    event Refunded(address indexed user, uint256 amount);
    constructor() { owner = msg.sender; title = "ZapFund Campaign"; }
    modifier onlyOwner() { require(msg.sender == owner, "Not owner"); _; }
    function setup(string calldata _title, uint256 _goal, uint256 _duration) external onlyOwner {
        title = _title; goal = _goal; deadline = block.timestamp + _duration;
    }
    function contribute() external payable {
        require(block.timestamp < deadline, "Campaign ended");
        require(msg.value > 0, "Zero USDC");
        contributions[msg.sender] += msg.value;
        emit Contributed(msg.sender, msg.value);
    }
    function claimFunds() external onlyOwner {
        require(!claimed, "Already claimed");
        require(address(this).balance >= goal, "Goal not met");
        claimed = true;
        emit GoalReached(address(this).balance);
        payable(owner).transfer(address(this).balance);
    }
    function refund() external {
        require(block.timestamp >= deadline && address(this).balance < goal, "Cannot refund yet");
        uint256 amt = contributions[msg.sender];
        require(amt > 0, "No contribution");
        contributions[msg.sender] = 0;
        payable(msg.sender).transfer(amt);
        emit Refunded(msg.sender, amt);
    }
    function raised() external view returns (uint256) { return address(this).balance; }
    function progress() external view returns (uint256 pct) {
        if (goal == 0) return 0;
        pct = address(this).balance * 100 / goal;
        if (pct > 100) pct = 100;
    }
}