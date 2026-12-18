#pragma once

#include "../core/ModuloFacturacion.hpp"
#include "../core/ModuloVentas.hpp"
#include "../core/RegistroOperaciones.hpp"
#include "FacturasModel.hpp"
#include "OperacionesModel.hpp"

#include <QObject>
#include <QString>
#include <QVariantList>

namespace nexo::bridge {

class FacturacionController : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantList ventasRealizadas READ ventasRealizadas NOTIFY ventasRealizadasChanged)
    Q_PROPERTY(QString estiloSeleccionado READ estiloSeleccionado WRITE setEstiloSeleccionado NOTIFY estiloChanged)
    Q_PROPERTY(QVariantList estilosDisponibles READ estilosDisponibles CONSTANT)

public:
    FacturacionController(
        nexo::core::ModuloFacturacion& moduloFacturacion,
        nexo::core::ModuloVentas& moduloVentas,
        nexo::core::RegistroOperaciones& registroOperaciones,
        FacturasModel& facturasModel,
        OperacionesModel& operacionesModel,
        const QString& archivoSettings = QString(),
        QObject* parent = nullptr);

    QVariantList ventasRealizadas() const;
    QString estiloSeleccionado() const;
    void setEstiloSeleccionado(const QString& estilo);
    QVariantList estilosDisponibles() const;

    Q_INVOKABLE void recargar();

    // Emite una factura directamente sobre una venta realizada (unidad de Ventas)
    Q_INVOKABLE void emitirSobreVenta(
        const QString& idVentaOrigen,
        const QString& clienteNombre,
        const QString& clienteDocumento,
        const QString& clienteContacto = QString(),
        const QString& notas = QString());

    // Emisión automática rápida al cobrar una venta
    Q_INVOKABLE void emitirDesdeVenta(
        const QString& idVentaOrigen,
        const QVariantList& itemsVenta);

    // Completar / enriquecer datos adicionales de facturación posterior a la venta (sin borrado)
    Q_INVOKABLE void completarFactura(
        const QString& idFactura,
        const QString& clienteNombre,
        const QString& clienteDocumento,
        const QString& clienteContacto,
        const QString& notas);

    Q_INVOKABLE void anularFactura(const QString& idFacturaOrigen, const QString& motivo);

signals:
    void ventasRealizadasChanged();
    void estiloChanged();
    void facturasActualizadas();
    void operacionConfirmada(const QString& idOperacion);
    void facturaCompletada(const QString& idFactura);
    void errorOperacion(const QString& mensaje);

private:
    nexo::core::ModuloFacturacion& moduloFacturacion_;
    nexo::core::ModuloVentas& moduloVentas_;
    nexo::core::RegistroOperaciones& registroOperaciones_;
    FacturasModel& facturasModel_;
    OperacionesModel& operacionesModel_;
    QString archivoSettings_;
    QString estiloSeleccionado_;
    QVariantList ventasRealizadas_;
};

} // namespace nexo::bridge
