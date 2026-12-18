#pragma once

#include "../core/entities/TiposOperacion.hpp"

#include <QAbstractListModel>
#include <vector>

namespace nexo::bridge {

class FacturasModel : public QAbstractListModel {
    Q_OBJECT

public:
    enum Roles {
        IdOperacionRole = Qt::UserRole + 1,
        IdVentaOrigenRole,
        ClienteNombreRole,
        ClienteDocumentoRole,
        ClienteContactoRole,
        NotasRole,
        EstiloRole,
        TotalRole,
        EstadoRole,
        FechaRole,
        HoraRole
    };

    explicit FacturasModel(QObject* parent = nullptr);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    void recargar(std::vector<nexo::core::FacturaResumen> lista);

private:
    std::vector<nexo::core::FacturaResumen> datos_;
};

} // namespace nexo::bridge
