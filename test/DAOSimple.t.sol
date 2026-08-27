// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {DAOSimple} from "../src/DAOSimple.sol";

contract DAOSimpleTest is Test {
    DAOSimple public xDAOSimple;
   
    function setUp() public {
        xDAOSimple = new DAOSimple();
    }

    function test_crearPropuesta() public {
        xDAOSimple.crearPropuesta("nicoaba", 10);

        (
            string memory descripcion,
            uint256 votosAFavor,
            uint256 votosEnContra,
            uint256 plazoFinal,
            bool ejecutada,
            DAOSimple.EstadoPropuesta estado
        ) = xDAOSimple.propuestas(1);

        assertEq(descripcion, "nicoaba");
        assertEq(votosAFavor, 0);
        assertEq(votosEnContra, 0);
        assertEq(plazoFinal, block.timestamp + 10);
        assertEq(ejecutada, false);
        assertEq(uint256(estado), uint256(DAOSimple.EstadoPropuesta.Activa));
}

    function test_votar() external {
        xDAOSimple.crearPropuesta("nicoaba", 10);
        xDAOSimple.votar(1, true);
        (, uint256 votosAFavor, uint256 votosEnContra, , , ) = xDAOSimple.propuestas(1);
        assertEq(votosAFavor, 1);
        assertEq(votosEnContra, 0);
    }

    function test_plazoVencido() external {
        xDAOSimple.crearPropuesta("nicoaba", 10);
        vm.warp(block.timestamp + 15);
        vm.expectRevert();
        xDAOSimple.votar(1, true);
    }

    function test_yaVoto() external {
        xDAOSimple.crearPropuesta("nicoaba", 10);
        xDAOSimple.votar(1, true);
        vm.expectRevert();
        xDAOSimple.votar(1, true);
    }

    function test_ejecutarPropuestaFallaSiNoVencioElPlazo() external {
        xDAOSimple.crearPropuesta("nicoaba", 10);
        vm.expectRevert();
        xDAOSimple.ejecutarPropuesta(1);
    }

    function test_yaFueEjecutadaPropuesta() external {
        xDAOSimple.crearPropuesta("nicoaba", 10);
        xDAOSimple.votar(1, true);
        vm.warp(block.timestamp + 15);
        xDAOSimple.ejecutarPropuesta(1);
        vm.expectRevert();
        xDAOSimple.ejecutarPropuesta(1);
    }

    function test_perdioLaVotacion() external {
        xDAOSimple.crearPropuesta("nicoaba", 10);
        xDAOSimple.votar(1, false);
        vm.warp(block.timestamp + 15);
        vm.expectRevert();
        xDAOSimple.ejecutarPropuesta(1);
    }
}