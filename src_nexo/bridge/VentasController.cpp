#include "VentasController.hpp"

#include <QMetaObject>
#include <QVariantMap>

namespace nexo::bridge {

VentasController::VentasController(
    nexo::core::ModuloVentas& moduloVentas,
    nexo::core::RegistroOperaciones& registroOperaciones,
    ProductosModel& productosModel,
    OperacionesModel& operacionesModel,
    QObject* parent)
    : QObject(parent)
    , moduloVentas_(moduloVentas)
    , registroOperaciones_(registroOperaciones)
    , productosModel_(productosModel)
    , operacionesModel_(operacionesModel) {}

QVariantList VentasController::items() const {
    QVariantList list;
    list.reserve(static_cast<qsizetype>(itemsActuales_.size()));
    for (const auto& entry : itemsActuales_) {
        QVariantMap map;
        map.insert(QStringLiteral("idTablaProducto"), entry.item.idTablaProducto);
        map.insert(QStringLiteral("descripcion"), entry.descripcion);
        map.insert(QStringLiteral("cantidad"), entry.item.cantidad);
        map.insert(QStringLiteral("precioUnitario"), entry.item.precioUnitario);
        map.insert(QStringLiteral("subtotal"), entry.item.cantidad * entry.item.precioUnitario);
        list.append(map);
    }
    return list;
}

double VentasController::total() const {
    double sum = 0.0;
    for (const auto& entry : itemsActuales_) {
        sum += entry.item.cantidad * entry.item.precioUnitario;
    }
    return sum;
}

void VentasController::buscar(const QString& termino) {
    auto resultados = moduloVentas_.buscarProducto(termino.trimmed().toStdString());
    productosModel_.recargar(std::move(resultados));
}

void VentasController::agregarItem(int idTablaProducto, const QString& descripcion, double cantidad, double precioUnitario) {
    if (idTablaProducto <= 0 || cantidad <= 0.0 || precioUnitario < 0.0) {
        emit errorOperacion(QStringLiteral("Datos de producto o cantidad inválidos."));
        return;
    }

    for (auto& entry : itemsActuales_) {
        if (entry.item.idTablaProducto == idTablaProducto) {
            entry.item.cantidad += cantidad;
            entry.item.precioUnitario = precioUnitario;
            emit itemsChanged();
            return;
        }
    }

    ItemBorrador borrador;
    borrador.item = nexo::core::ItemOperacion{idTablaProducto, cantidad, precioUnitario};
    borrador.descripcion = descripcion;
    itemsActuales_.push_back(std::move(borrador));
    emit itemsChanged();
}

void VentasController::cambiarCantidadItem(int index, double delta) {
    if (index < 0 || static_cast<size_t>(index) >= itemsActuales_.size()) {
        return;
    }
    const double nuevaCantidad = itemsActuales_[static_cast<size_t>(index)].item.cantidad + delta;
    if (nuevaCantidad <= 0.0) {
        itemsActuales_.erase(itemsActuales_.begin() + index);
    } else {
        itemsActuales_[static_cast<size_t>(index)].item.cantidad = nuevaCantidad;
    }
    emit itemsChanged();
}

void VentasController::quitarItem(int index) {
    if (index < 0 || static_cast<size_t>(index) >= itemsActuales_.size()) {
        return;
    }
    itemsActuales_.erase(itemsActuales_.begin() + index);
    emit itemsChanged();
}

void VentasController::limpiarItems() {
    if (itemsActuales_.empty()) {
        return;
    }
    itemsActuales_.clear();
    emit itemsChanged();
}

void VentasController::confirmarVenta() {
    if (itemsActuales_.empty()) {
        emit errorOperacion(QStringLiteral("Debe agregar al menos un producto para registrar la venta."));
        return;
    }

    std::vector<nexo::core::ItemOperacion> items;
    items.reserve(itemsActuales_.size());
    for (const auto& entry : itemsActuales_) {
        items.push_back(entry.item);
    }

    moduloVentas_.registrarVenta(items, [this](bool exito, const std::string& idOp, const std::string& error) {
        QMetaObject::invokeMethod(this, [this, exito, idOp, error]() {
            if (exito) {
                itemsActuales_.clear();
                emit itemsChanged();
                recargarHistorial();
                emit operacionConfirmada(QString::fromStdString(idOp));
            } else {
                emit errorOperacion(QString::fromStdString(error));
            }
        }, Qt::QueuedConnection);
    });
}

void VentasController::confirmarDevolucion(const QString& idVenta) {
    const QString idLimpio = idVenta.trimmed();
    if (idLimpio.isEmpty()) {
        emit errorOperacion(QStringLiteral("Debe indicar el ID de la venta de origen."));
        return;
    }
    if (itemsActuales_.empty()) {
        emit errorOperacion(QStringLiteral("Debe agregar al menos un producto para registrar la devolución."));
        return;
    }

    std::vector<nexo::core::ItemOperacion> items;
    items.reserve(itemsActuales_.size());
    for (const auto& entry : itemsActuales_) {
        items.push_back(entry.item);
    }

    moduloVentas_.registrarDevolucion(idLimpio.toStdString(), items, [this](bool exito, const std::string& idOp, const std::string& error) {
        QMetaObject::invokeMethod(this, [this, exito, idOp, error]() {
            if (exito) {
                itemsActuales_.clear();
                emit itemsChanged();
                recargarHistorial();
                emit operacionConfirmada(QString::fromStdString(idOp));
            } else {
                emit errorOperacion(QString::fromStdString(error));
            }
        }, Qt::QueuedConnection);
    });
}

void VentasController::confirmarConsulta(const QString& termino) {
    const QString terminoLimpio = termino.trimmed();
    if (terminoLimpio.isEmpty()) {
        emit errorOperacion(QStringLiteral("Ingrese un término para registrar la consulta."));
        return;
    }

    buscar(terminoLimpio);

    moduloVentas_.registrarConsulta(terminoLimpio.toStdString(), [this](bool exito, const std::string& idOp, const std::string& error) {
        QMetaObject::invokeMethod(this, [this, exito, idOp, error]() {
            if (exito) {
                recargarHistorial();
                emit operacionConfirmada(QString::fromStdString(idOp));
            } else {
                emit errorOperacion(QString::fromStdString(error));
            }
        }, Qt::QueuedConnection);
    });
}

void VentasController::recargarHistorial() {
    operacionesModel_.recargar(registroOperaciones_.listarHistorial());
}

} // namespace nexo::bridge
