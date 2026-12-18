/**
 * @file ModuloInventario.hpp
 * @brief Lógica de negocio del módulo de Inventario (catálogo, ingresos y actualizaciones sin eliminación).
 */
#pragma once

#include "ColaOperaciones.hpp"
#include "entities/TiposOperacion.hpp"

#include <vector>

namespace nexo::core {

/**
 * @class ModuloInventario
 * @brief Gestiona la lectura del catálogo y el encolado de operaciones de escritura de inventario (Framer-2).
 */
class ModuloInventario {
public:
    /**
     * @brief Construye el módulo de inventario acoplado a la cola de escritura.
     * @param cola Instancia de `ColaOperaciones` para encolar escrituras y leer la base de datos.
     */
    explicit ModuloInventario(ColaOperaciones& cola);

    /**
     * @brief Lista todos los productos registrados ordenados por `id_tabla`.
     * @return Vector de productos del catálogo.
     */
    std::vector<Producto> listarProductos() const;

    /**
     * @brief Encola el ingreso de un nuevo producto en inventario (`INGRESO-N`).
     * @param producto Datos del producto a registrar.
     * @param cb Callback opcional de confirmación o error.
     */
    void ingresarProducto(const Producto& producto, ColaOperaciones::CallbackResultado cb = nullptr);

    /**
     * @brief Encola la actualización de un producto existente (`ACTUALIZACION-N`).
     * @param producto Datos actualizados del producto (debe incluir `idTabla` válido).
     * @param cb Callback opcional de confirmación o error.
     */
    void actualizarProducto(const Producto& producto, ColaOperaciones::CallbackResultado cb = nullptr);

private:
    ColaOperaciones& cola_;
};

} // namespace nexo::core
