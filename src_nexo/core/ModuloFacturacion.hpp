#pragma once

#include "ColaOperaciones.hpp"
#include "entities/TiposOperacion.hpp"

#include <string>
#include <vector>

namespace nexo::core {

class ModuloFacturacion {
public:
    explicit ModuloFacturacion(ColaOperaciones& cola);

    std::vector<FacturaResumen> listarFacturas() const;

    void emitirFactura(
        const std::string& idVentaOrigen,
        const std::string& clienteNombre,
        const std::string& clienteDocumento,
        const std::string& clienteContacto,
        const std::string& notas,
        const std::string& estilo,
        const std::vector<ItemOperacion>& items,
        ColaOperaciones::CallbackResultado cb = {});

    void completarDatosFactura(
        const std::string& idFactura,
        const std::string& clienteNombre,
        const std::string& clienteDocumento,
        const std::string& clienteContacto,
        const std::string& notas,
        const std::string& estilo,
        ColaOperaciones::CallbackResultado cb = {});

    void anularFactura(
        const std::string& idFacturaOrigen,
        const std::string& motivo,
        ColaOperaciones::CallbackResultado cb = {});

private:
    ColaOperaciones& cola_;
};

} // namespace nexo::core
