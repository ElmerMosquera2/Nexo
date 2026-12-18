#pragma once

#include "ColaOperaciones.hpp"
#include "entities/TiposOperacion.hpp"

#include <string>
#include <vector>

namespace nexo::core {

class ModuloVentas {
public:
    explicit ModuloVentas(ColaOperaciones& cola);

    std::vector<Producto> buscarProducto(const std::string& termino) const;
    std::vector<VentaResumen> listarVentas() const;
    std::optional<DocumentoImprimible> obtenerDocumentoParaImpresion(const std::string& idOperacion) const;
    void registrarVenta(const std::vector<ItemOperacion>& items, ColaOperaciones::CallbackResultado cb = nullptr);
    void registrarDevolucion(const std::string& idVenta, const std::vector<ItemOperacion>& items, ColaOperaciones::CallbackResultado cb = nullptr);
    void registrarConsulta(const std::string& termino, ColaOperaciones::CallbackResultado cb = nullptr);

private:
    ColaOperaciones& cola_;
};

} // namespace nexo::core
