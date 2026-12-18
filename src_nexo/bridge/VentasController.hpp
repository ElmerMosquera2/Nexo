/**
 * @file VentasController.hpp
 * @brief Controlador puente Qt/QML del módulo de Ventas (ADR-2 / Framer-1).
 */
#pragma once

#include "../core/ModuloVentas.hpp"
#include "../core/RegistroOperaciones.hpp"
#include "OperacionesModel.hpp"
#include "ProductosModel.hpp"

#include <QObject>
#include <QString>
#include <QVariantList>
#include <vector>

namespace nexo::bridge {

/**
 * @class VentasController
 * @brief Adaptador delgado que gestiona el ticket en curso y delega ventas, devoluciones y consultas al núcleo.
 */
class VentasController : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantList items READ items NOTIFY itemsChanged)
    Q_PROPERTY(double total READ total NOTIFY itemsChanged)

public:
    /**
     * @brief Construye el controlador de ventas inyectando el núcleo y los modelos reactivos.
     * @param moduloVentas Servicio de negocio de ventas.
     * @param registroOperaciones Servicio de lectura del historial general.
     * @param productosModel Modelo QML de productos.
     * @param operacionesModel Modelo QML del historial.
     * @param parent Objeto padre Qt opcional.
     */
    VentasController(
        nexo::core::ModuloVentas& moduloVentas,
        nexo::core::RegistroOperaciones& registroOperaciones,
        ProductosModel& productosModel,
        OperacionesModel& operacionesModel,
        QObject* parent = nullptr);

    /**
     * @brief Devuelve las líneas actuales del ticket en curso para QML.
     * @return Lista de mapas con `idTablaProducto`, `descripcion`, `cantidad`, `precioUnitario` y `subtotal`.
     */
    QVariantList items() const;

    /**
     * @brief Calcula el importe total del ticket actual.
     * @return Suma de los subtotales de los ítems agregados.
     */
    double total() const;

    /**
     * @brief Filtra el catálogo de productos por descripción o ID y actualiza `productosModel`.
     * @param termino Texto de búsqueda.
     */
    Q_INVOKABLE void buscar(const QString& termino);

    /**
     * @brief Agrega un producto al ticket o incrementa su cantidad si ya existe.
     * @param idTablaProducto Identificador interno del producto.
     * @param descripcion Descripción legible del producto.
     * @param cantidad Cantidad a añadir (debe ser mayor a 0).
     * @param precioUnitario Precio unitario aplicado.
     */
    Q_INVOKABLE void agregarItem(int idTablaProducto, const QString& descripcion, double cantidad, double precioUnitario);

    /**
     * @brief Ajusta la cantidad de una línea del ticket; si llega a 0 o menos la elimina del borrador.
     * @param index Índice de la línea en el ticket.
     * @param delta Variación positiva o negativa de cantidad.
     */
    Q_INVOKABLE void cambiarCantidadItem(int index, double delta);

    /**
     * @brief Quita una línea específica del ticket en curso.
     * @param index Índice de la línea a retirar.
     */
    Q_INVOKABLE void quitarItem(int index);

    /**
     * @brief Vacía el ticket en curso.
     */
    Q_INVOKABLE void limpiarItems();

    /**
     * @brief Valida el ticket actual y encola el registro de la venta (`VENTA-N`).
     */
    Q_INVOKABLE void confirmarVenta();

    /**
     * @brief Valida la venta origen y el detalle, y encola el registro de una devolución (`DEVOLUCION-N`).
     * @param idVenta ID de la venta original (ej. `VENTA-1`).
     */
    Q_INVOKABLE void confirmarDevolucion(const QString& idVenta);

    /**
     * @brief Filtra por el término indicado y encola el registro de una consulta (`CONSULTA-N`).
     * @param termino Término buscado.
     */
    Q_INVOKABLE void confirmarConsulta(const QString& termino);

    /**
     * @brief Recarga el modelo `operacionesModel` desde el historial persistido en SQLite.
     */
    Q_INVOKABLE void recargarHistorial();

signals:
    void itemsChanged();
    void operacionConfirmada(const QString& idOperacion);
    void errorOperacion(const QString& mensaje);

private:
    struct ItemBorrador {
        nexo::core::ItemOperacion item;
        QString descripcion;
    };

    nexo::core::ModuloVentas& moduloVentas_;
    nexo::core::RegistroOperaciones& registroOperaciones_;
    ProductosModel& productosModel_;
    OperacionesModel& operacionesModel_;
    std::vector<ItemBorrador> itemsActuales_;
};

} // namespace nexo::bridge
