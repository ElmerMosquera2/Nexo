#pragma once

#include "../core/entities/TiposOperacion.hpp"

#include <QAbstractListModel>
#include <QVariantMap>
#include <unordered_map>
#include <vector>

namespace nexo::bridge {

class ProductosModel : public QAbstractListModel {
    Q_OBJECT

public:
    enum Roles {
        IdTablaRole = Qt::UserRole + 1,
        IdProductoRole,
        DescripcionRole,
        MarcaRole,
        PesoRole,
        PrecioRole
    };

    explicit ProductosModel(QObject* parent = nullptr);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    void recargar(std::vector<nexo::core::Producto> lista);

    Q_INVOKABLE QVariantMap obtenerPorIdTabla(int idTabla) const;
    Q_INVOKABLE QVariantMap obtenerPorFila(int row) const;

private:
    QVariantMap productoToMap(const nexo::core::Producto& producto) const;

    std::vector<nexo::core::Producto> datos_;
    std::unordered_map<int, size_t> indicePorId_;
};

} // namespace nexo::bridge
