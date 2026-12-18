/**
 * @file ModuloVentas.hpp
 * @brief Lógica de negocio del módulo de Ventas (búsqueda, ventas, devoluciones, consultas y documentos imprimibles).
 */
#pragma once

#include "ColaOperaciones.hpp"
#include "entities/TiposOperacion.hpp"

#include <string>
#include <vector>

namespace nexo::core {

/**
 * @class ModuloVentas
 * @brief Coordina consultas de productos/ventas y encola operaciones comerciales (Framer-1).
 */
class ModuloVentas {
public:
    /**
     * @brief Construye el módulo de ventas acoplado a la cola de escritura.
     * @param cola Instancia de `ColaOperaciones`.
     */
    explicit ModuloVentas(ColaOperaciones& cola);

    /**
     * @brief Busca productos en el catálogo por coincidencia parcial en descripción o ID de producto.
     * @param termino Texto de búsqueda (vacío devuelve todo el catálogo).
     * @return Vector de productos coincidentes ordenados por `id_tabla`.
     */
    std::vector<Producto> buscarProducto(const std::string& termino) const;

    /**
     * @brief Lista las ventas realizadas en orden cronológico inverso con su detalle de productos.
     * @return Vector de resúmenes de ventas (`VENTA-N`).
     */
    std::vector<VentaResumen> listarVentas() const;

    /**
     * @brief Recupera el detalle unificado de una operación para impresión (venta, devolución, factura o registro general).
     * @param idOperacion ID de la operación a consultar (ej. `VENTA-1`, `FACTURA-1`).
     * @return Documento listo para renderizar o `std::nullopt` si no existe.
     */
    std::optional<DocumentoImprimible> obtenerDocumentoParaImpresion(const std::string& idOperacion) const;

    /**
     * @brief Encola el registro de una nueva venta (`VENTA-N`).
     * @param items Productos incluidos en la venta.
     * @param cb Callback opcional de confirmación o error.
     */
    void registrarVenta(const std::vector<ItemOperacion>& items, ColaOperaciones::CallbackResultado cb = nullptr);

    /**
     * @brief Encola el registro de una devolución referenciada a una venta origen (`DEVOLUCION-N`).
     * @param idVenta ID de la venta original.
     * @param items Productos devueltos.
     * @param cb Callback opcional de confirmación o error.
     */
    void registrarDevolucion(const std::string& idVenta, const std::vector<ItemOperacion>& items, ColaOperaciones::CallbackResultado cb = nullptr);

    /**
     * @brief Encola el registro de una operación de consulta (`CONSULTA-N`).
     * @param termino Término consultado por el usuario.
     * @param cb Callback opcional de confirmación o error.
     */
    void registrarConsulta(const std::string& termino, ColaOperaciones::CallbackResultado cb = nullptr);

private:
    ColaOperaciones& cola_;
};

} // namespace nexo::core
