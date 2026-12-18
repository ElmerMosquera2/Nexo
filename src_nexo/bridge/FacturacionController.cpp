#include "FacturacionController.hpp"

#include <QMetaObject>
#include <QSettings>
#include <QVariantMap>
#include <memory>

namespace nexo::bridge {

namespace {

std::unique_ptr<QSettings> crearSettingsFact(const QString& archivoSettings) {
    if (!archivoSettings.isEmpty()) {
        return std::make_unique<QSettings>(archivoSettings, QSettings::IniFormat);
    }
    return std::make_unique<QSettings>(QStringLiteral("nexo"), QStringLiteral("nexo"));
}

} // namespace

FacturacionController::FacturacionController(
    nexo::core::ModuloFacturacion& moduloFacturacion,
    nexo::core::ModuloVentas& moduloVentas,
    nexo::core::RegistroOperaciones& registroOperaciones,
    FacturasModel& facturasModel,
    OperacionesModel& operacionesModel,
    const QString& archivoSettings,
    QObject* parent)
    : QObject(parent)
    , moduloFacturacion_(moduloFacturacion)
    , moduloVentas_(moduloVentas)
    , registroOperaciones_(registroOperaciones)
    , facturasModel_(facturasModel)
    , operacionesModel_(operacionesModel)
    , archivoSettings_(archivoSettings) {
    auto settings = crearSettingsFact(archivoSettings_);
    estiloSeleccionado_ = settings->value(QStringLiteral("facturacion/estilo"), QStringLiteral("clasico")).toString();
    if (estiloSeleccionado_.isEmpty()) {
        estiloSeleccionado_ = QStringLiteral("clasico");
    }
}

QVariantList FacturacionController::ventasRealizadas() const {
    return ventasRealizadas_;
}

QString FacturacionController::estiloSeleccionado() const {
    return estiloSeleccionado_;
}

void FacturacionController::setEstiloSeleccionado(const QString& estilo) {
    const QString limpio = estilo.trimmed().isEmpty() ? QStringLiteral("clasico") : estilo.trimmed();
    if (estiloSeleccionado_ == limpio) return;
    estiloSeleccionado_ = limpio;
    auto settings = crearSettingsFact(archivoSettings_);
    settings->setValue(QStringLiteral("facturacion/estilo"), estiloSeleccionado_);
    settings->sync();
    emit estiloChanged();
}

QVariantList FacturacionController::estilosDisponibles() const {
    QVariantList estilos;
    QVariantMap clasico;
    clasico.insert(QStringLiteral("id"), QStringLiteral("clasico"));
    clasico.insert(QStringLiteral("nombre"), QStringLiteral("Ticket Universal"));
    clasico.insert(QStringLiteral("descripcion"), QStringLiteral("Formato universal de ticket en alto contraste adaptable a rollo térmico de 80 mm e impresoras estándar vía sistema operativo."));
    estilos.append(clasico);
    return estilos;
}

void FacturacionController::recargar() {
    facturasModel_.recargar(moduloFacturacion_.listarFacturas());
    operacionesModel_.recargar(registroOperaciones_.listarHistorial());

    const auto ventas = moduloVentas_.listarVentas();
    QVariantList lista;
    lista.reserve(static_cast<qsizetype>(ventas.size()));
    for (const auto& v : ventas) {
        QVariantMap map;
        map.insert(QStringLiteral("idOperacion"), QString::fromStdString(v.idOperacion));
        map.insert(QStringLiteral("fecha"), QString::fromStdString(v.fecha));
        map.insert(QStringLiteral("hora"), QString::fromStdString(v.hora));
        map.insert(QStringLiteral("total"), v.total);
        map.insert(QStringLiteral("cantidadItems"), static_cast<int>(v.items.size()));

        QVariantList itemsList;
        for (const auto& it : v.items) {
            QVariantMap itMap;
            itMap.insert(QStringLiteral("idTablaProducto"), it.idTablaProducto);
            itMap.insert(QStringLiteral("descripcion"), QString::fromStdString(it.descripcion));
            itMap.insert(QStringLiteral("cantidad"), it.cantidad);
            itMap.insert(QStringLiteral("precioUnitario"), it.precioUnitario);
            itMap.insert(QStringLiteral("subtotal"), it.cantidad * it.precioUnitario);
            itemsList.append(itMap);
        }
        map.insert(QStringLiteral("items"), itemsList);
        lista.append(map);
    }
    ventasRealizadas_ = std::move(lista);
    emit ventasRealizadasChanged();
}

void FacturacionController::emitirSobreVenta(
    const QString& idVentaOrigen,
    const QString& clienteNombre,
    const QString& clienteDocumento,
    const QString& clienteContacto,
    const QString& notas) {
    const QString idLimpio = idVentaOrigen.trimmed();
    if (idLimpio.isEmpty()) {
        emit errorOperacion(QStringLiteral("Selecciona una venta realizada para emitir la factura."));
        return;
    }

    const auto docOpt = moduloVentas_.obtenerDocumentoParaImpresion(idLimpio.toStdString());
    if (!docOpt.has_value() || docOpt->tipo != "Venta" || docOpt->items.empty()) {
        emit errorOperacion(QStringLiteral("No se encontró la venta realizada ") + idLimpio + QStringLiteral(" o no contiene productos."));
        return;
    }

    std::vector<nexo::core::ItemOperacion> items;
    items.reserve(docOpt->items.size());
    for (const auto& d : docOpt->items) {
        items.push_back(nexo::core::ItemOperacion{d.idTablaProducto, d.cantidad, d.precioUnitario});
    }

    const QString clienteLimpio = clienteNombre.trimmed().isEmpty()
                                      ? QStringLiteral("Consumidor final")
                                      : clienteNombre.trimmed();

    moduloFacturacion_.emitirFactura(
        idLimpio.toStdString(),
        clienteLimpio.toStdString(),
        clienteDocumento.trimmed().toStdString(),
        clienteContacto.trimmed().toStdString(),
        notas.trimmed().toStdString(),
        estiloSeleccionado_.toStdString(),
        items,
        [this](bool exito, const std::string& idOp, const std::string& error) {
            QMetaObject::invokeMethod(this, [this, exito, idOp, error]() {
                if (exito) {
                    recargar();
                    emit facturasActualizadas();
                    emit operacionConfirmada(QString::fromStdString(idOp));
                } else {
                    emit errorOperacion(QString::fromStdString(error));
                }
            }, Qt::QueuedConnection);
        });
}

void FacturacionController::emitirDesdeVenta(
    const QString& idVentaOrigen,
    const QVariantList& itemsVenta) {
    if (itemsVenta.isEmpty()) {
        return;
    }

    std::vector<nexo::core::ItemOperacion> items;
    items.reserve(static_cast<size_t>(itemsVenta.size()));
    for (const auto& entry : itemsVenta) {
        const auto map = entry.toMap();
        const int idTabla = map.value(QStringLiteral("idTablaProducto")).toInt();
        const double cantidad = map.value(QStringLiteral("cantidad")).toDouble();
        const double precio = map.value(QStringLiteral("precioUnitario")).toDouble();
        if (idTabla > 0 && cantidad > 0.0) {
            items.push_back(nexo::core::ItemOperacion{idTabla, cantidad, precio});
        }
    }
    if (items.empty()) return;

    moduloFacturacion_.emitirFactura(
        idVentaOrigen.trimmed().toStdString(),
        "Consumidor final",
        "",
        "",
        "",
        estiloSeleccionado_.toStdString(),
        items,
        [this](bool exito, const std::string& idOp, const std::string& error) {
            QMetaObject::invokeMethod(this, [this, exito, idOp, error]() {
                if (exito) {
                    recargar();
                    emit facturasActualizadas();
                    emit operacionConfirmada(QString::fromStdString(idOp));
                } else {
                    emit errorOperacion(QString::fromStdString(error));
                }
            }, Qt::QueuedConnection);
        });
}

void FacturacionController::completarFactura(
    const QString& idFactura,
    const QString& clienteNombre,
    const QString& clienteDocumento,
    const QString& clienteContacto,
    const QString& notas) {
    const QString idLimpio = idFactura.trimmed();
    if (idLimpio.isEmpty()) {
        emit errorOperacion(QStringLiteral("Debe indicar la factura a completar."));
        return;
    }
    const QString clienteLimpio = clienteNombre.trimmed().isEmpty()
                                      ? QStringLiteral("Consumidor final")
                                      : clienteNombre.trimmed();

    moduloFacturacion_.completarDatosFactura(
        idLimpio.toStdString(),
        clienteLimpio.toStdString(),
        clienteDocumento.trimmed().toStdString(),
        clienteContacto.trimmed().toStdString(),
        notas.trimmed().toStdString(),
        estiloSeleccionado_.toStdString(),
        [this](bool exito, const std::string& idOp, const std::string& error) {
            QMetaObject::invokeMethod(this, [this, exito, idOp, error]() {
                if (exito) {
                    recargar();
                    emit facturasActualizadas();
                    emit facturaCompletada(QString::fromStdString(idOp));
                } else {
                    emit errorOperacion(QString::fromStdString(error));
                }
            }, Qt::QueuedConnection);
        });
}

void FacturacionController::anularFactura(const QString& idFacturaOrigen, const QString& motivo) {
    const QString idLimpio = idFacturaOrigen.trimmed();
    const QString motivoLimpio = motivo.trimmed();
    if (idLimpio.isEmpty()) {
        emit errorOperacion(QStringLiteral("Debe indicar el ID de la factura a anular."));
        return;
    }
    if (motivoLimpio.isEmpty()) {
        emit errorOperacion(QStringLiteral("Debe indicar el motivo de la anulación."));
        return;
    }

    moduloFacturacion_.anularFactura(
        idLimpio.toStdString(),
        motivoLimpio.toStdString(),
        [this](bool exito, const std::string& idOp, const std::string& error) {
            QMetaObject::invokeMethod(this, [this, exito, idOp, error]() {
                if (exito) {
                    recargar();
                    emit facturasActualizadas();
                    emit operacionConfirmada(QString::fromStdString(idOp));
                } else {
                    emit errorOperacion(QString::fromStdString(error));
                }
            }, Qt::QueuedConnection);
        });
}

} // namespace nexo::bridge
