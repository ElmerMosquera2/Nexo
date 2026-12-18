#include "OperacionesModel.hpp"
#include "../core/RegistroOperaciones.hpp"

namespace nexo::bridge {

OperacionesModel::OperacionesModel(QObject* parent) : QAbstractListModel(parent) {}

int OperacionesModel::rowCount(const QModelIndex& parent) const {
    if (parent.isValid()) {
        return 0;
    }
    return static_cast<int>(datos_.size());
}

QVariant OperacionesModel::data(const QModelIndex& index, int role) const {
    if (!index.isValid() || index.row() < 0 || static_cast<size_t>(index.row()) >= datos_.size()) {
        return {};
    }

    const auto& op = datos_[static_cast<size_t>(index.row())];
    switch (role) {
        case IdOperacionRole:
            return QString::fromStdString(op.idOperacion);
        case TipoRole:
            return QString::fromStdString(nexo::core::RegistroOperaciones::tipoToString(op.tipo));
        case FechaRole:
            return QString::fromStdString(op.fecha);
        case HoraRole:
            return QString::fromStdString(op.hora);
        default:
            return {};
    }
}

QHash<int, QByteArray> OperacionesModel::roleNames() const {
    return {
        {IdOperacionRole, "idOperacion"},
        {TipoRole, "tipo"},
        {FechaRole, "fecha"},
        {HoraRole, "hora"}
    };
}

void OperacionesModel::recargar(std::vector<nexo::core::OperacionBase> lista) {
    beginResetModel();
    datos_ = std::move(lista);
    endResetModel();
}

} // namespace nexo::bridge
