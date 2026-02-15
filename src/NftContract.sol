// SPDX-License-Identifier: MIT

pragma solidity 0.8.21;

import {ERC721} from "./ERC721.sol";

contract NftContract is ERC721 {
    //////////////////////////
    /////     Error     /////
    ////////////////////////
    error NftContract__MustBeTokenOwner();

    ////////////////////////////////
    /////     Constructor     /////
    //////////////////////////////
    constructor(string memory _name, string memory _symbol) ERC721(_name, _symbol) {}

    ///////////////////////////////////////
    /////     External Functions     /////
    /////////////////////////////////////
    function mint(address _to, uint256 _tokenId) external {
        _mint(_to, _tokenId);
    }

    function burn(uint256 _tokenId) external {
        if (msg.sender != ownerOf(_tokenId)) revert NftContract__MustBeTokenOwner();
        _burn(_tokenId);
    }
}
