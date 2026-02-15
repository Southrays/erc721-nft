// SPDX-License-Identifier: MIT

pragma solidity 0.8.21;

import {Script} from "forge-std/Script.sol";
import {console} from "forge-std/console.sol";
import {NftContract} from "../src/NftContract.sol";

contract DeployNftContract is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);
        NftContract nftContract = new NftContract("Super Tokens", "STK");
        vm.stopBroadcast();

        console.log("Contract address:", address(nftContract));
    }
}
