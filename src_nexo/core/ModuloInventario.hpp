#pragma once

#include "ColaOperaciones.hpp"
#include "entities/TiposOperacion.hpp"

#include <vector>

namespace nexo::core {

class ModuloInventario {
public:
    explicit ModuloInventario(ColaOperaciones& cola);

    std::vector<Producto> listarProductos() const;
    void ingresarProducto(const Producto& producto, ColaOperaciones::CallbackResultado cb = nullptr);
    void actualizarProducto(const Producto& producto, ColaOperaciones::CallbackResultado cb = nullptr);

private:
    ColaOperaciones& cola_;
};

} // namespace nexo::core
