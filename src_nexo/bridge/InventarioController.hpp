#pragma once

#include "../core/ModuloInventario.hpp"
#include "../core/RegistroOperaciones.hpp"
#include "OperacionesModel.hpp"
#include "ProductosModel.hpp"

#include <QObject>
#include <QString>
#include <QVariantMap>

namespace nexo::bridge {

class InventarioController : public QObject {
    Q_OBJECT

public:
    InventarioController(
        nexo::core::ModuloInventario& moduloInventario,
        nexo::core::RegistroOperaciones& registroOperaciones,
        ProductosModel& productosModel,
        OperacionesModel& operacionesModel,
        QObject* parent = nullptr);

    Q_INVOKABLE void recargar();
    Q_INVOKABLE void ingresar(const QVariantMap& producto);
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
