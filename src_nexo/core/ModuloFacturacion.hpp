/**
 * @file ModuloFacturacion.hpp
 * @brief Lógica de negocio de la extensión obligatoria de Facturación (dominio-3 / Framer-3).
 */
#pragma once

#include "ColaOperaciones.hpp"
#include "entities/TiposOperacion.hpp"

#include <string>
#include <vector>

namespace nexo::core {

/**
 * @class ModuloFacturacion
 * @brief Opera sobre ventas realizadas para emitir, listar, completar datos posteriores y anular facturas.
 */
class ModuloFacturacion {
public:
    /**
     * @brief Construye el módulo de facturación acoplado a la cola de escritura.
     * @param cola Instancia de `ColaOperaciones`.
     */
    explicit ModuloFacturacion(ColaOperaciones& cola);

    /**
     * @brief Lista las facturas registradas en orden cronológico inverso.
     * @return Vector de resúmenes de factura.
     */
    std::vector<FacturaResumen> listarFacturas() const;

    /**
     * @brief Encola la emisión de una nueva factura (`FACTURA-N`).
     * @param idVentaOrigen ID de la venta realizada origen (ej. `VENTA-1`).
     * @param clienteNombre Nombre o razón social del cliente.
     * @param clienteDocumento NIT o documento opcional.
     * @param clienteContacto Información de contacto opcional.
     * @param notas Notas adicionales de facturación.
     * @param estilo Identificador del estilo de ticket/factura.
     * @param items Detalle de productos facturados.
     * @param cb Callback opcional de confirmación o error.
     */
    void emitirFactura(
        const std::string& idVentaOrigen,
        const std::string& clienteNombre,
        const std::string& clienteDocumento,
        const std::string& clienteContacto,
        const std::string& notas,
        const std::string& estilo,
        const std::vector<ItemOperacion>& items,
        ColaOperaciones::CallbackResultado cb = {});

    /**
     * @brief Encola la actualización de datos adicionales posteriores a la venta sobre una factura existente.
     * @param idFactura ID de la factura a completar (ej. `FACTURA-1`).
     * @param clienteNombre Nombre o razón social del cliente.
     * @param clienteDocumento NIT o documento opcional.
     * @param clienteContacto Contacto opcional.
     * @param notas Notas adicionales.
     * @param estilo Estilo de factura aplicado.
     * @param cb Callback opcional de confirmación o error.
     */
    void completarDatosFactura(
        const std::string& idFactura,
        const std::string& clienteNombre,
        const std::string& clienteDocumento,
        const std::string& clienteContacto,
        const std::string& notas,
        const std::string& estilo,
        ColaOperaciones::CallbackResultado cb = {});

    /**
     * @brief Encola la anulación de una factura emitida (`ANULACION-N`) sin borrar registros (VA-1).
     * @param idFacturaOrigen ID de la factura a anular.
     * @param motivo Motivo de la anulación.
     * @param cb Callback opcional de confirmación o error.
     */
    void anularFactura(
        const std::string& idFacturaOrigen,
        const std::string& motivo,
        ColaOperaciones::CallbackResultado cb = {});

private:
    ColaOperaciones& cola_;
};

} // namespace nexo::core
