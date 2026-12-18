/**
 * @file OperacionesModel.hpp
 * @brief Modelo Qt (`QAbstractListModel`) para el Registro General de Operaciones (Historial).
 */
#pragma once

#include "../core/entities/TiposOperacion.hpp"

#include <QAbstractListModel>
#include <vector>

namespace nexo::bridge {

/**
 * @class OperacionesModel
 * @brief Expone a QML las entradas resumidas (ID, tipo, fecha y hora) de `registro_operaciones`.
 */
class OperacionesModel : public QAbstractListModel {
    Q_OBJECT

public:
    /**
     * @enum Roles
     * @brief Roles expuestos a los delegados QML.
     */
    enum Roles {
        IdOperacionRole = Qt::UserRole + 1, ///< ID con prefijo semántico (`idOperacion`).
        TipoRole,                           ///< Tipo de operación (`tipo`).
        FechaRole,                          ///< Fecha de registro (`fecha`).
        HoraRole                            ///< Hora de registro (`hora`).
    };

    explicit OperacionesModel(QObject* parent = nullptr);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    /**
     * @brief Reemplaza el listado del historial tras confirmar escrituras en SQLite.
     * @param lista Entradas obtenidas de `RegistroOperaciones::listarHistorial()`.
     */
    void recargar(std::vector<nexo::core::OperacionBase> lista);

private:
    std::vector<nexo::core::OperacionBase> datos_;
};

} // namespace nexo::bridge
