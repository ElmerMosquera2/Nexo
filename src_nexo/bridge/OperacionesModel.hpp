#pragma once

#include "../core/entities/TiposOperacion.hpp"

#include <QAbstractListModel>
#include <vector>

namespace nexo::bridge {

class OperacionesModel : public QAbstractListModel {
    Q_OBJECT

public:
    enum Roles {
        IdOperacionRole = Qt::UserRole + 1,
        TipoRole,
        FechaRole,
        HoraRole
    };

    explicit OperacionesModel(QObject* parent = nullptr);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    void recargar(std::vector<nexo::core::OperacionBase> lista);

private:
    std::vector<nexo::core::OperacionBase> datos_;
};

} // namespace nexo::bridge
