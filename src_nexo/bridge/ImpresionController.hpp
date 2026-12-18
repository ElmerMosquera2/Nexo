#pragma once

#include "../core/ModuloVentas.hpp"
#include "ConfiguracionController.hpp"

#include <QObject>
#include <QString>
#include <QVariantMap>

namespace nexo::bridge {

class ImpresionController : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString impresoraPredeterminada READ impresoraPredeterminada CONSTANT)

public:
    ImpresionController(
        nexo::core::ModuloVentas& moduloVentas,
        ConfiguracionController& configuracion,
        const QString& directorioRespaldoPdf,
        bool forzarPdf = false,
        QObject* parent = nullptr);

    QString impresoraPredeterminada() const;

    Q_INVOKABLE QVariantMap resumenParaImpresion(const QString& idOperacion) const;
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
