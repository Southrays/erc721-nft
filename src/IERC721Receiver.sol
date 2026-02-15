// SPDX-License-Identifier: MIT

pragma solidity 0.8.21;

interface IERC721Receiver {
    function onErc721Received(address operator, address from, uint256 tokenId, bytes calldata data)
        external
        returns (bytes4);
}
