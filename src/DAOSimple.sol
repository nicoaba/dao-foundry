// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract DAOSimple {
    struct Propuesta {
        string descripcion;
        uint256 votosAFavor;
        uint256 votosEnContra;
        uint256 plazoFinal;
        bool ejecutada;
        EstadoPropuesta estado;
    }
    
    enum EstadoPropuesta {Activa, Aprobada, Rechazada, Ejecutada}   
    mapping(uint256 => Propuesta) public propuestas;
    
    mapping(uint256 => mapping(address => bool)) public yaVoto;

    uint256 public contador;
    event PropuestaCreada(uint256 indexed xID, string xDescripcion, uint256 xDuracionSegundos);
    event Votacion(uint256 xID, bool _apoya);
    event PropuestaFinalizada(uint256 xID, uint256 estado);

    function crearPropuesta(string memory _descripcion, uint256 _duracionEnSegundos) external {
        contador += 1;
        propuestas[contador] = Propuesta(_descripcion, 0, 0, block.timestamp + _duracionEnSegundos, false, EstadoPropuesta.Activa);
        emit PropuestaCreada(contador, _descripcion, _duracionEnSegundos);
    }

    function votar(uint256 _idPropuesta, bool _apoya) external {
        require(propuestas[_idPropuesta].plazoFinal > block.timestamp, "Vencio el plazo");
        require(yaVoto[_idPropuesta][msg.sender] == false, "Ya voto");
        yaVoto[_idPropuesta][msg.sender] = true;
        if (_apoya) {
            propuestas[_idPropuesta].votosAFavor += 1;
        } else {
            propuestas[_idPropuesta].votosEnContra += 1;
        }
        emit Votacion(_idPropuesta, _apoya);
    }

    function ejecutarPropuesta(uint256 _idPropuesta) external {
        require(propuestas[_idPropuesta].plazoFinal < block.timestamp, "No se vencio el plazo");
        require(propuestas[_idPropuesta].ejecutada == false, "Ya fue ejecutada");
        require(propuestas[_idPropuesta].votosAFavor > propuestas[_idPropuesta].votosEnContra, "Tiene mas votos en contra");
        propuestas[_idPropuesta].ejecutada = true;
        propuestas[_idPropuesta].estado = EstadoPropuesta.Ejecutada;
        emit PropuestaFinalizada(_idPropuesta, uint256(propuestas[_idPropuesta].estado));
    }
}