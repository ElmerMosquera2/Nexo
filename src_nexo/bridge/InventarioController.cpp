#include "InventarioController.hpp"

#include <QMetaObject>

namespace nexo::bridge {

InventarioController::InventarioController(
    nexo::core::ModuloInventario& moduloInventario,
    nexo::core::RegistroOperaciones& registroOperaciones,
    ProductosModel& productosModel,
    OperacionesModel& operacionesModel,
    QObject* parent)
    : QObject(parent)
    , moduloInventario_(moduloInventario)
    , registroOperaciones_(registroOperaciones)
    , productosModel_(productosModel)
    , operacionesModel_(operacionesModel) {}

void InventarioController::recargar() {
    productosModel_.recargar(moduloInventario_.listarProductos());
    operacionesModel_.recargar(registroOperaciones_.listarHistorial());
}

bool InventarioController::mapToProducto(const QVariantMap& map, bool requiereIdTabla, nexo::core::Producto& out, QString& error) const {
    if (requiereIdTabla) {
        bool okId = false;
        const int idTabla = map.value(QStringLiteral("idTabla")).toInt(&okId);
        if (!okId || idTabla <= 0) {
            error = QStringLiteral("ID de tabla inválido para actualización.");
            return false;
        }
        out.idTabla = idTabla;
    }

    const QString idProd = map.value(QStringLiteral("idProducto")).toString().trimmed();
    if (!idProd.isEmpty()) {
        out.idProducto = idProd.toStdString();
    } else {
        out.idProducto.reset();
    }

    const QString descripcion = map.value(QStringLiteral("descripcion")).toString().trimmed();
    if (descripcion.isEmpty()) {
        error = QStringLiteral("La descripción del producto es obligatoria.");
        return false;
    }
    out.descripcion = descripcion.toStdString();

    out.marca = map.value(QStringLiteral("marca")).toString().trimmed().toStdString();

    bool okPeso = false;
    const double peso = map.value(QStringLiteral("peso"), 0.0).toDouble(&okPeso);
    if (!okPeso || peso < 0.0) {
        error = QStringLiteral("El peso debe ser un número válido mayor o igual a 0.");
        return false;
    }
    out.peso = peso;

    bool okPrecio = false;
    const double precio = map.value(QStringLiteral("precio"), 0.0).toDouble(&okPrecio);
    if (!okPrecio || precio < 0.0) {
        error = QStringLiteral("El precio debe ser un número válido mayor o igual a 0.");
        return false;
    }
    out.precio = precio;

    return true;
}

void InventarioController::ingresar(const QVariantMap& producto) {
    nexo::core::Producto entidad;
    QString errorValidacion;
    if (!mapToProducto(producto, false, entidad, errorValidacion)) {
        emit errorOperacion(errorValidacion);
        return;
    }

    moduloInventario_.ingresarProducto(entidad, [this](bool exito, const std::string& idOp, const std::string& error) {
        QMetaObject::invokeMethod(this, [this, exito, idOp, error]() {
            if (exito) {
                recargar();
                emit inventarioActualizado();
                emit operacionConfirmada(QString::fromStdString(idOp));
            } else {
                emit errorOperacion(QString::fromStdString(error));
            }
        }, Qt::QueuedConnection);
    });
}

void InventarioController::actualizar(const QVariantMap& producto) {
    nexo::core::Producto entidad;
    QString errorValidacion;
    if (!mapToProducto(producto, true, entidad, errorValidacion)) {
        emit errorOperacion(errorValidacion);
        return;
    }

    moduloInventario_.actualizarProducto(entidad, [this](bool exito, const std::string& idOp, const std::string& error) {
        QMetaObject::invokeMethod(this, [this, exito, idOp, error]() {
            if (exito) {
                recargar();
                emit inventarioActualizado();
                emit operacionConfirmada(QString::fromStdString(idOp));
            } else {
                emit errorOperacion(QString::fromStdString(error));
            }
        }, Qt::QueuedConnection);
    });
}

} // namespace nexo::bridge
