/**
 * @file FacturacionController.hpp
 * @brief Controlador puente Qt/QML de la extensión obligatoria de Facturación (dominio-3 / Framer-3).
 */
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

/**
 * @class FacturacionController
 * @brief Expone ventas realizadas para facturar posterior al cobro, completar datos, anular y elegir estilo.
 */
class FacturacionController : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantList ventasRealizadas READ ventasRealizadas NOTIFY ventasRealizadasChanged)
    Q_PROPERTY(QString estiloSeleccionado READ estiloSeleccionado WRITE setEstiloSeleccionado NOTIFY estiloChanged)
    Q_PROPERTY(QVariantList estilosDisponibles READ estilosDisponibles CONSTANT)

public:
    /**
     * @brief Construye el controlador de facturación como unidad acoplada a Ventas.
     * @param moduloFacturacion Servicio de negocio de facturación.
     * @param moduloVentas Servicio de lectura de ventas realizadas.
     * @param registroOperaciones Servicio de historial general.
     * @param facturasModel Modelo QML de facturas.
     * @param operacionesModel Modelo QML del historial.
     * @param archivoSettings Ruta INI opcional (pruebas aisladas).
     * @param parent Objeto padre Qt opcional.
     */
    FacturacionController(
        nexo::core::ModuloFacturacion& moduloFacturacion,
        nexo::core::ModuloVentas& moduloVentas,
        nexo::core::RegistroOperaciones& registroOperaciones,
        FacturasModel& facturasModel,
        OperacionesModel& operacionesModel,
        const QString& archivoSettings = QString(),
        QObject* parent = nullptr);

    QVariantList ventasRealizadas() const;             ///< Ventas confirmadas (`VENTA-N`) disponibles para facturar.
    QString estiloSeleccionado() const;                ///< ID del estilo de factura activo (ej. `"clasico"`).
    void setEstiloSeleccionado(const QString& estilo); ///< Cambia y persiste el estilo de factura seleccionado.
    QVariantList estilosDisponibles() const;           ///< Catálogo de estilos disponibles (inicialmente Ticket Universal).

    /**
     * @brief Recarga en memoria las facturas, las ventas realizadas y el historial general.
     */
    Q_INVOKABLE void recargar();

    /**
     * @brief Emite una factura sobre una venta ya realizada (`VENTA-N`), permitiendo datos adicionales posteriores.
     * @param idVentaOrigen ID de la venta realizada.
     * @param clienteNombre Nombre o razón social (por defecto `"Consumidor final"`).
     * @param clienteDocumento NIT o documento opcional.
     * @param clienteContacto Teléfono, correo o dirección opcional.
     * @param notas Observaciones adicionales de facturación.
     */
    Q_INVOKABLE void emitirSobreVenta(
        const QString& idVentaOrigen,
        const QString& clienteNombre,
        const QString& clienteDocumento,
        const QString& clienteContacto = QString(),
        const QString& notas = QString());

    /**
     * @brief Emite automáticamente una factura rápida tras confirmar el cobro de una venta.
     * @param idVentaOrigen ID de la venta recién confirmada.
     * @param itemsVenta Lista de ítems de la venta cobrada.
     */
    Q_INVOKABLE void emitirDesdeVenta(
        const QString& idVentaOrigen,
        const QVariantList& itemsVenta);

    /**
     * @brief Completa o actualiza datos adicionales posteriores sobre una factura ya emitida.
     * @param idFactura ID de la factura existente (`FACTURA-N`).
     * @param clienteNombre Nuevo nombre o razón social.
     * @param clienteDocumento Nuevo NIT o documento.
     * @param clienteContacto Nuevo dato de contacto.
     * @param notas Nuevas notas adicionales.
     */
    Q_INVOKABLE void completarFactura(
        const QString& idFactura,
        const QString& clienteNombre,
        const QString& clienteDocumento,
        const QString& clienteContacto,
        const QString& notas);

    /**
     * @brief Encola la anulación de una factura emitida (`ANULACION-N`) sin eliminarla (VA-1).
     * @param idFacturaOrigen ID de la factura a anular.
     * @param motivo Motivo obligatorio de la anulación.
     */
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
