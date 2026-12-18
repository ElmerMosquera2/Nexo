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

class VentasController : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantList items READ items NOTIFY itemsChanged)
    Q_PROPERTY(double total READ total NOTIFY itemsChanged)

public:
    VentasController(
        nexo::core::ModuloVentas& moduloVentas,
        nexo::core::RegistroOperaciones& registroOperaciones,
        ProductosModel& productosModel,
        OperacionesModel& operacionesModel,
        QObject* parent = nullptr);

    QVariantList items() const;
    double total() const;

    Q_INVOKABLE void buscar(const QString& termino);
    Q_INVOKABLE void agregarItem(int idTablaProducto, const QString& descripcion, double cantidad, double precioUnitario);
    Q_INVOKABLE void cambiarCantidadItem(int index, double delta);
    Q_INVOKABLE void quitarItem(int index);
    Q_INVOKABLE void limpiarItems();

    Q_INVOKABLE void confirmarVenta();
    Q_INVOKABLE void confirmarDevolucion(const QString& idVenta);
    Q_INVOKABLE void confirmarConsulta(const QString& termino);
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
