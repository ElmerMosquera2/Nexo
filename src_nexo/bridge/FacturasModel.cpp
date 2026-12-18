#include "FacturasModel.hpp"

namespace nexo::bridge {

FacturasModel::FacturasModel(QObject* parent) : QAbstractListModel(parent) {}

int FacturasModel::rowCount(const QModelIndex& parent) const {
    if (parent.isValid()) return 0;
    return static_cast<int>(datos_.size());
}

QVariant FacturasModel::data(const QModelIndex& index, int role) const {
    if (!index.isValid() || index.row() < 0 || static_cast<size_t>(index.row()) >= datos_.size()) {
        return {};
    }
    const auto& f = datos_[static_cast<size_t>(index.row())];
    switch (role) {
        case IdOperacionRole: return QString::fromStdString(f.idOperacion);
        case IdVentaOrigenRole: return QString::fromStdString(f.idVentaOrigen);
        case ClienteNombreRole: return QString::fromStdString(f.clienteNombre);
        case ClienteDocumentoRole: return QString::fromStdString(f.clienteDocumento);
        case ClienteContactoRole: return QString::fromStdString(f.clienteContacto);
        case NotasRole: return QString::fromStdString(f.notas);
        case EstiloRole: return QString::fromStdString(f.estilo);
        case TotalRole: return f.total;
        case EstadoRole: return QString::fromStdString(f.estado);
        case FechaRole: return QString::fromStdString(f.fecha);
        case HoraRole: return QString::fromStdString(f.hora);
        default: return {};
    }
}

QHash<int, QByteArray> FacturasModel::roleNames() const {
    return {
        {IdOperacionRole, "idOperacion"},
        {IdVentaOrigenRole, "idVentaOrigen"},
        {ClienteNombreRole, "clienteNombre"},
        {ClienteDocumentoRole, "clienteDocumento"},
        {ClienteContactoRole, "clienteContacto"},
        {NotasRole, "notas"},
        {EstiloRole, "estilo"},
        {TotalRole, "total"},
        {EstadoRole, "estado"},
        {FechaRole, "fecha"},
        {HoraRole, "hora"}
    };
}

void FacturasModel::recargar(std::vector<nexo::core::FacturaResumen> lista) {
    beginResetModel();
    datos_ = std::move(lista);
    endResetModel();
}

} // namespace nexo::bridge
