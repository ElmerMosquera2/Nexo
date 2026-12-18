/**
 * @file InventarioController.hpp
 * @brief Controlador puente Qt/QML del módulo de Inventario (ADR-2 / Framer-2).
 */
#pragma once

#include "../core/ModuloInventario.hpp"
#include "../core/RegistroOperaciones.hpp"
#include "OperacionesModel.hpp"
#include "ProductosModel.hpp"

#include <QObject>
#include <QString>
#include <QVariantMap>

namespace nexo::bridge {

/**
 * @class InventarioController
 * @brief Traduce formularios QML a entidades `Producto` y delega ingresos y actualizaciones al núcleo.
 */
class InventarioController : public QObject {
    Q_OBJECT

public:
    /**
     * @brief Construye el controlador de inventario.
     * @param moduloInventario Servicio de negocio de inventario.
     * @param registroOperaciones Servicio de historial general.
     * @param productosModel Modelo QML de productos.
     * @param operacionesModel Modelo QML del historial.
     * @param parent Objeto padre Qt opcional.
     */
    InventarioController(
        nexo::core::ModuloInventario& moduloInventario,
        nexo::core::RegistroOperaciones& registroOperaciones,
        ProductosModel& productosModel,
        OperacionesModel& operacionesModel,
        QObject* parent = nullptr);

    /**
     * @brief Recarga en memoria el catálogo de productos y el historial general desde SQLite.
     */
    Q_INVOKABLE void recargar();

    /**
     * @brief Valida los datos recibidos desde QML y encola un ingreso de producto (`INGRESO-N`).
     * @param producto Mapa con `idProducto` (opcional), `descripcion`, `marca`, `peso` y `precio`.
     */
    Q_INVOKABLE void ingresar(const QVariantMap& producto);

    /**
     * @brief Valida los datos recibidos desde QML y encola una actualización de producto (`ACTUALIZACION-N`).
     * @param producto Mapa que incluye `idTabla` y los nuevos campos del producto.
     */
    Q_INVOKABLE void actualizar(const QVariantMap& producto);

signals:
    void inventarioActualizado();
    void operacionConfirmada(const QString& idOperacion);
    void errorOperacion(const QString& mensaje);

private:
    bool mapToProducto(const QVariantMap& map, bool requiereIdTabla, nexo::core::Producto& out, QString& error) const;

    nexo::core::ModuloInventario& moduloInventario_;
    nexo::core::RegistroOperaciones& registroOperaciones_;
    ProductosModel& productosModel_;
    OperacionesModel& operacionesModel_;
};

} // namespace nexo::bridge
