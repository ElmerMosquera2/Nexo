/**
 * @file ImpresionController.hpp
 * @brief Servicio complementario de impresión universal vía sistema operativo (`Qt6::PrintSupport`).
 */
#pragma once

#include "../core/ModuloVentas.hpp"
#include "ConfiguracionController.hpp"

#include <QObject>
#include <QString>
#include <QVariantMap>

namespace nexo::bridge {

/**
 * @class ImpresionController
 * @brief Genera comprobantes en estilo Ticket Universal (80 mm / estándar) y los envía al spooler del SO.
 * @details No integra controladores propietarios de modelos específicos; si el sistema no tiene una
 *          impresora predeterminada, genera un respaldo real en PDF de 80 mm mediante `QPrinter`.
 */
class ImpresionController : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString impresoraPredeterminada READ impresoraPredeterminada CONSTANT)

public:
    /**
     * @brief Construye el controlador de impresión.
     * @param moduloVentas Servicio para consultar el detalle de la operación a imprimir.
     * @param configuracion Controlador de configuración con los datos del comercio.
     * @param directorioRespaldoPdf Carpeta destino para PDFs cuando no existe impresora predeterminada.
     * @param forzarPdf Si es `true`, omite la impresora del SO y genera siempre PDF (útil en pruebas).
     * @param parent Objeto padre Qt opcional.
     */
    ImpresionController(
        nexo::core::ModuloVentas& moduloVentas,
        ConfiguracionController& configuracion,
        const QString& directorioRespaldoPdf,
        bool forzarPdf = false,
        QObject* parent = nullptr);

    /**
     * @brief Devuelve el nombre de la impresora predeterminada del sistema o el modo de respaldo PDF.
     * @return Descripción legible del destino de impresión.
     */
    QString impresoraPredeterminada() const;

    /**
     * @brief Obtiene un resumen ligero de la operación para mostrar en el menú de confirmación de impresión.
     * @param idOperacion ID de la operación (ej. `VENTA-1`, `DEVOLUCION-1`, `FACTURA-1`).
     * @return Mapa con metadatos (`encontrado`, `idOperacion`, `tipo`, `fecha`, `hora`, `total`, `impresora`).
     */
    Q_INVOKABLE QVariantMap resumenParaImpresion(const QString& idOperacion) const;

    /**
     * @brief Renderiza en Ticket Universal e imprime la operación indicada.
     * @param idOperacion ID de la operación a imprimir.
     * @param extras Datos opcionales adicionales (ej. `montoRecibido` y `devuelta` tras cobrar).
     * @return `true` si el envío a impresora o respaldo PDF fue exitoso.
     */
    Q_INVOKABLE bool imprimirOperacion(const QString& idOperacion, const QVariantMap& extras = {});

signals:
    void impresionConfirmada(const QString& mensaje);
    void errorImpresion(const QString& mensaje);

private:
    QString construirHtml(const nexo::core::DocumentoImprimible& doc, const QVariantMap& extras) const;
    static QString formatoCOP(double valor);

    nexo::core::ModuloVentas& moduloVentas_;
    ConfiguracionController& configuracion_;
    QString directorioRespaldoPdf_;
    bool forzarPdf_ = false;
};

} // namespace nexo::bridge
