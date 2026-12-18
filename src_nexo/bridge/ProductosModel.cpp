#include "ProductosModel.hpp"

namespace nexo::bridge {

ProductosModel::ProductosModel(QObject* parent) : QAbstractListModel(parent) {}

int ProductosModel::rowCount(const QModelIndex& parent) const {
    if (parent.isValid()) {
        return 0;
    }
    return static_cast<int>(datos_.size());
}

QVariant ProductosModel::data(const QModelIndex& index, int role) const {
    if (!index.isValid() || index.row() < 0 || static_cast<size_t>(index.row()) >= datos_.size()) {
        return {};
    }

    const auto& p = datos_[static_cast<size_t>(index.row())];
    switch (role) {
        case IdTablaRole:
            return p.idTabla;
        case IdProductoRole:
            return p.idProducto.has_value() ? QString::fromStdString(*p.idProducto) : QString();
        case DescripcionRole:
            return QString::fromStdString(p.descripcion);
        case MarcaRole:
            return QString::fromStdString(p.marca);
        case PesoRole:
            return p.peso;
        case PrecioRole:
            return p.precio;
        default:
            return {};
    }
}

QHash<int, QByteArray> ProductosModel::roleNames() const {
    return {
        {IdTablaRole, "idTabla"},
        {IdProductoRole, "idProducto"},
        {DescripcionRole, "descripcion"},
        {MarcaRole, "marca"},
        {PesoRole, "peso"},
        {PrecioRole, "precio"}
    };
}

void ProductosModel::recargar(std::vector<nexo::core::Producto> lista) {
    beginResetModel();
    datos_ = std::move(lista);
    indicePorId_.clear();
    indicePorId_.reserve(datos_.size());
    for (size_t i = 0; i < datos_.size(); ++i) {
        indicePorId_[datos_[i].idTabla] = i;
    }
    endResetModel();
}

QVariantMap ProductosModel::obtenerPorIdTabla(int idTabla) const {
    auto it = indicePorId_.find(idTabla);
    if (it == indicePorId_.end()) {
        return {};
    }
    return productoToMap(datos_[it->second]);
}

QVariantMap ProductosModel::obtenerPorFila(int row) const {
    if (row < 0 || static_cast<size_t>(row) >= datos_.size()) {
        return {};
    }
    return productoToMap(datos_[static_cast<size_t>(row)]);
}

QVariantMap ProductosModel::productoToMap(const nexo::core::Producto& producto) const {
    QVariantMap map;
    map.insert(QStringLiteral("idTabla"), producto.idTabla);
    map.insert(QStringLiteral("idProducto"),
               producto.idProducto.has_value() ? QString::fromStdString(*producto.idProducto) : QString());
    map.insert(QStringLiteral("descripcion"), QString::fromStdString(producto.descripcion));
    map.insert(QStringLiteral("marca"), QString::fromStdString(producto.marca));
    map.insert(QStringLiteral("peso"), producto.peso);
    map.insert(QStringLiteral("precio"), producto.precio);
    return map;
}

} // namespace nexo::bridge
