// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

// Minimal ERC20 interface
interface IERC20 {
    function name() external view returns (string memory);
    function symbol() external view returns (string memory);
    function decimals() external view returns (uint8);
    function totalSupply() external view returns (uint256);
    function balanceOf(address _owner) external view returns (uint256 balance);
    function transfer(address _to, uint256 _value) external returns (bool success);
    function transferFrom(address _from, address _to, uint256 _value) external returns (bool success);
    function approve(address _spender, uint256 _value) external returns (bool success);
    function allowance(address _owner, address _spender) external view returns (uint256 remaining);
}

contract SimpleToken is IERC20 {
    uint256 public _totalSupply;
    mapping(address => uint) _balances;
    mapping(address => mapping(address => uint256)) _allowed;
    address public admin;

    constructor(address _admin) {
        admin = _admin;
    }
    modifier isAdmin(){
        require((msg.sender == admin), "no admin");
        _;
    }
    function name() virtual public view returns (string memory) {
        return string("name");
    }
    function symbol() virtual public view returns (string memory){
        return "SMB";
    }
    function decimals() public view returns (uint8){
        return 10;
    }
    function totalSupply() public view returns (uint256){
        return _totalSupply;
    }
    function balanceOf(address _owner) public view returns (uint256 balance){
        return _balances[_owner];
    }
    function transfer(address _to, uint256 _value) public returns (bool success) {
        _balances[msg.sender] -=  _value;
        _balances[_to] +=  _value;
        emit Transfer(msg.sender,_to, _value);
        return true;
    }
    function approve(address _spender, uint256 _value) public returns (bool success){
        _allowed[msg.sender][_spender] = _value;
        return true;
    }
    function transferFrom(address _from, address _to, uint256 _value) public returns (bool success){
        uint256 currentAllowance = _allowed[_from][msg.sender];
//        require(currentAllowance >= _value, "ERC20: transfer amount exceeds allowance");
        require(_balances[_from] >= _value, "ERC20: transfer amount exceeds balance");
        _balances[_from] -= _value;
        _balances[_to] += _value;
//        _allowed[_from][_to] -= _value;
        emit Transfer(_from, _to, _value);
        return true;
    }
    function allowance(address _owner, address _spender) public view returns (uint256 remaining){
        return _allowed[_owner][_spender];
    }

    function mint(address _to, uint256 _value) public isAdmin(){
        _balances[_to] += _value;
        _totalSupply += _value;
        address nullA = address(0);
        emit Transfer(nullA, _to, _value);
    }

    function burn(address _from, uint256 _value) public isAdmin(){
        _balances[_from] -= _value;
        _totalSupply -= _value;
        address nullA = address(0);
        emit Transfer(_from, nullA, _value);
    }


    event Transfer(address indexed _from, address indexed _to, uint256 _value);
    event Approval(address indexed _owner, address indexed _spender, uint256 _value);

}

contract Payment is SimpleToken{
    constructor() public SimpleToken(msg.sender) {
    }
    function name() override public view returns (string memory) {
        return string("Payment");
    }
    function symbol() override public view returns (string memory){
        return "PAY";
    }
}

contract Security is SimpleToken{
    constructor() public SimpleToken(msg.sender) {
    }
    function name() override public view returns (string memory) {
        return string("Security");
    }
    function symbol() override public view returns (string memory){
        return "SEC";
    }
}

contract DvP {
    
    // Executes an atomic swap: seller gives asset, buyer gives payment
    function swap(
        address _tokenAsset,
        address _tokenPayment,
        address _seller,
        address _buyer,
        uint256 _assetAmount,
        uint256 _paymentAmount
    ) external {
        // 1. Transfer Asset from Seller to Buyer
        require(
            IERC20(_tokenAsset).transferFrom(_seller, _buyer, _assetAmount),
            "Asset transfer failed"
        );

        // 2. Transfer Payment from Buyer to Seller
        require(
            IERC20(_tokenPayment).transferFrom(_buyer, _seller, _paymentAmount),
            "Payment transfer failed"
        );
    }
}