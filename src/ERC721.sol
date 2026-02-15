// SPDX-License-Identifier: MIT

pragma solidity 0.8.21;

import {IERC721Receiver} from "./IERC721Receiver.sol";
import {IERC721} from "./IERC721.sol";
import {IERC165} from "./IERC165.sol";

contract ERC721 is IERC721 {
    ///////////////////////////
    /////     Errors     /////
    /////////////////////////
    error ERC721__MustBeTokenOwner();
    error ERC721__InvalidReceiverAddress();
    error ERC721__InvalidAddress();
    error ERC721__InvalidToken();
    error ERC721__TokenIdMustBeUnique();
    error ERC721__InvalidAuthorization();

    //////////////////////////////
    /////     Variables     /////
    ////////////////////////////
    string public s_name;
    string public s_symbol;
    address public s_contractOwner;
    uint256 public s_nextTokenIdToMint;

    mapping(uint256 tokenId => address tokenOwner) s_owners;
    mapping(address tokenOwner => uint256 totalTokens) s_balances;
    mapping(uint256 tokenId => address approvedUser) s_tokenApprovals;
    mapping(address tokenOwner => mapping(address approvedUser => bool)) s_operatorApprovals;
    mapping(uint256 tokenId => string tokenUri) s_tokenUri;

    ///////////////////////////////
    /////     Constructor    ////
    /////////////////////////////
    constructor(string memory _name, string memory _symbol) {
        s_name = _name;
        s_symbol = _symbol;
        s_nextTokenIdToMint = 0;
        s_contractOwner = msg.sender;
    }

    ///////////////////////////
    /////     Modifier    ////
    /////////////////////////
    modifier isTokenOwner(address _owner, uint256 tokenId) {
        address tokenOwner = s_owners[tokenId];
        if (tokenOwner != _owner) revert ERC721__MustBeTokenOwner();
        _;
    }

    /////////////////////////////////////
    /////     External Functions    ////
    ///////////////////////////////////
    function safeTransferFrom(address _from, address _to, uint256 _tokenId) public payable {
        transferFrom(_from, _to, _tokenId);

        if (
            _to.code.length != 0
                || IERC721Receiver(_to).onErc721Received(msg.sender, _from, _tokenId, "")
                    != IERC721Receiver.onErc721Received.selector
        ) {
            revert ERC721__InvalidReceiverAddress();
        }
    }

    function safeTransferFrom(address _from, address _to, uint256 _tokenId, bytes memory _data) public payable {
        transferFrom(_from, _to, _tokenId);

        if (
            _to.code.length != 0
                || IERC721Receiver(_to).onErc721Received(msg.sender, _from, _tokenId, _data)
                    != IERC721Receiver.onErc721Received.selector
        ) {
            revert ERC721__InvalidReceiverAddress();
        }
    }

    function approve(address _to, uint256 _tokenId) external payable {
        address owner = ownerOf(_tokenId);
        if (msg.sender != owner || s_operatorApprovals[owner][msg.sender]) revert ERC721__MustBeTokenOwner();
        s_tokenApprovals[_tokenId] = _to;
        emit Approval(owner, _to, _tokenId);
    }

    function setApprovalForAll(address _operator, bool _approved) external {
        s_operatorApprovals[msg.sender][_operator] = _approved;
        emit ApprovalForAll(msg.sender, _operator, _approved);
    }

    ///////////////////////////////////
    /////     Public Functions    ////
    /////////////////////////////////
    function transferFrom(address _from, address _to, uint256 _tokenId) public payable {
        if (_from != ownerOf(_tokenId)) revert ERC721__MustBeTokenOwner();
        if (_to == address(0)) revert ERC721__MustBeTokenOwner();
        if (!_isApprovedOrOwner(_from, _to, _tokenId)) revert ERC721__InvalidAuthorization();

        s_balances[_from] -= 1;
        s_balances[_to] += 1;
        s_owners[_tokenId] = _to;
        delete s_tokenApprovals[_tokenId];

        emit Transfer(_from, _to, _tokenId);
    }

    /////////////////////////////////////
    /////     Internal Functions    ////
    ///////////////////////////////////
    function _mint(address _to, uint256 _tokenId) internal {
        if (_to == address(0)) revert ERC721__InvalidAddress();
        if (ownerOf(_tokenId) != address(0)) revert ERC721__TokenIdMustBeUnique();
        s_balances[_to] += 1;
        s_owners[_tokenId] = _to;

        emit Transfer(address(0), _to, _tokenId);
    }

    function _burn(uint256 _tokenId) internal {
        address owner = ownerOf(_tokenId);
        if (owner == address(0)) revert ERC721__InvalidAddress();

        s_balances[owner] -= 1;
        delete s_owners[_tokenId];
        delete s_tokenApprovals[_tokenId];

        emit Transfer(owner, address(0), _tokenId);
    }

    function _isApprovedOrOwner(address _owner, address _spender, uint256 _tokenId) internal view returns (bool) {
        return (_spender == _owner || s_operatorApprovals[_owner][_spender] || _spender == s_tokenApprovals[_tokenId]);
    }

    ///////////////////////////////////////////////////
    /////     Public & External View Functions    ////
    /////////////////////////////////////////////////
    function supportsInterface(bytes4 interfaceID) external pure returns (bool) {
        return interfaceID == type(IERC721).interfaceId || interfaceID == type(IERC165).interfaceId;
    }

    function name() public view returns (string memory) {
        return s_name;
    }

    function symbol() public view returns (string memory) {
        return s_symbol;
    }

    function ownerOf(uint256 _tokenId) public view returns (address owner) {
        owner = s_owners[_tokenId];
        if (owner == address(0)) revert ERC721__InvalidReceiverAddress();
    }

    function balanceOf(address _owner) external view returns (uint256) {
        if (_owner == address(0)) revert ERC721__InvalidAddress();
        return s_balances[_owner];
    }

    function getApproved(uint256 _tokenId) external view returns (address) {
        if (ownerOf(_tokenId) == address(0)) revert ERC721__InvalidToken();
        return s_tokenApprovals[_tokenId];
    }

    function isApprovedForAll(address _owner, address _operator) external view returns (bool) {
        return s_operatorApprovals[_owner][_operator];
    }
}
