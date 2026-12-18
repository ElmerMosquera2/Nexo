/**
 * @file ProductosModel.hpp
 * @brief Modelo Qt (`QAbstractListModel`) reactivo para exponer el catálogo de productos a QML (ADR-2).
 */
#pragma once

#include "../core/entities/TiposOperacion.hpp"

#include <QAbstractListModel>
#include <QVariantMap>
#include <unordered_map>
#include <vector>

namespace nexo::bridge {

/**
 * @class ProductosModel
 * @brief Mantiene la caché en memoria de productos con índice auxiliar `idTabla -> fila`.
 */
class ProductosModel : public QAbstractListModel {
    Q_OBJECT

public:
    /**
     * @enum Roles
     * @brief Roles expuestos a los delegados QML.
     */
    enum Roles {
        IdTablaRole = Qt::UserRole + 1, ///< ID autoincrementable de tabla (`idTabla`).
        IdProductoRole,                 ///< ID opcional de producto o SKU (`idProducto`).
        DescripcionRole,                ///< Descripción del producto (`descripcion`).
        MarcaRole,                      ///< Marca comercial (`marca`).
        PesoRole,                       ///< Peso en kilogramos (`peso`).
        PrecioRole                      ///< Precio unitario (`precio`).
    };

    explicit ProductosModel(QObject* parent = nullptr);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    /**
     * @brief Reemplaza la caché de productos y reconstruye el índice por `idTabla`.
     * @param lista Lista actualizada obtenida del núcleo.
     */
    void recargar(std::vector<nexo::core::Producto> lista);

    /**
     * @brief Busca un producto en caché por su `idTabla` en tiempo O(1).
     * @param idTabla Identificador interno del producto.
     * @return Mapa con los campos del producto o mapa vacío si no existe.
     */
    Q_INVOKABLE QVariantMap obtenerPorIdTabla(int idTabla) const;

    /**
     * @brief Obtiene un producto en caché por su índice de fila.
     * @param row Índice de fila en el modelo.
     * @return Mapa con los campos del producto o mapa vacío si está fuera de rango.
     */
    Q_INVOKABLE QVariantMap obtenerPorFila(int row) const;

private:
    QVariantMap productoToMap(const nexo::core::Producto& producto) const;

    std::vector<nexo::core::Producto> datos_;
    std::unordered_map<int, size_t> indicePorId_;
};

} // namespace nexo::bridge
