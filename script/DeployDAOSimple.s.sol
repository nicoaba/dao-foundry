//SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {DAOSimple} from "../src/DAOSimple.sol";

contract DeployDAOSimple is Script {
    function run() external returns (DAOSimple) {
        vm.startBroadcast();
        DAOSimple xDAOSimplePrueba = new DAOSimple();
        vm.stopBroadcast();
        return xDAOSimplePrueba;
    }
}