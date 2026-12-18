/**
 * @file FacturasModel.hpp
 * @brief Modelo Qt (`QAbstractListModel`) para el listado de facturas emitidas y anuladas (dominio-3).
 */
#pragma once

#include "../core/entities/TiposOperacion.hpp"

#include <QAbstractListModel>
#include <vector>

namespace nexo::bridge {

/**
 * @class FacturasModel
 * @brief Expone a QML las facturas de la extensión obligatoria de Facturación.
 */
class FacturasModel : public QAbstractListModel {
    Q_OBJECT

public:
    /**
     * @enum Roles
     * @brief Roles expuestos a los delegados QML.
     */
    enum Roles {
        IdOperacionRole = Qt::UserRole + 1, ///< ID de la factura (`idOperacion`).
        IdVentaOrigenRole,                  ///< ID de la venta asociada (`idVentaOrigen`).
        ClienteNombreRole,                  ///< Nombre o razón social (`clienteNombre`).
        ClienteDocumentoRole,               ///< NIT o documento (`clienteDocumento`).
        ClienteContactoRole,                ///< Contacto adicional (`clienteContacto`).
        NotasRole,                          ///< Notas adicionales (`notas`).
        EstiloRole,                         ///< Estilo aplicado (`estilo`).
        TotalRole,                          ///< Total facturado (`total`).
        EstadoRole,                         ///< Estado (`Emitida` | `Anulada`).
        FechaRole,                          ///< Fecha de emisión (`fecha`).
        HoraRole                            ///< Hora de emisión (`hora`).
    };

    explicit FacturasModel(QObject* parent = nullptr);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    /**
     * @brief Reemplaza la lista de facturas en caché con el resultado más reciente de SQLite.
     * @param lista Facturas devueltas por `ModuloFacturacion::listarFacturas()`.
     */
    void recargar(std::vector<nexo::core::FacturaResumen> lista);

private:
    std::vector<nexo::core::FacturaResumen> datos_;
};

} // namespace nexo::bridge
