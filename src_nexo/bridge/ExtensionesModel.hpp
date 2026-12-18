/**
 * @file ExtensionesModel.hpp
 * @brief Modelo Qt (`QAbstractListModel`) para el catálogo y gestión de extensiones (dominio-5 / REQ-5).
 */
#pragma once

#include <QAbstractListModel>
#include <QString>
#include <vector>

namespace nexo::bridge {

/**
 * @struct ExtensionInfo
 * @brief Metadatos y estado del ciclo de vida de una extensión registrada en Nexo.
 */
struct ExtensionInfo {
    QString id;              ///< Identificador único (ej. `nexo.facturacion`).
    QString nombre;          ///< Nombre visible de la extensión.
    QString version;         ///< Versión semántica.
    QString descripcion;     ///< Resumen funcional breve.
    QString categoria;       ///< Categoría (`Comercial`, `Productividad`, `Reportes`).
    QString autor;           ///< Autor o mantenedor.
    bool instalada = false;  ///< `true` si está disponible localmente.
    bool activa = false;     ///< `true` si está habilitada en la sesión actual.
    bool esIntegrada = false; ///< `true` si se distribuye integrada con Nexo.
    bool disponible = false; ///< `true` si puede ejecutarse actualmente.
    bool obligatoria = false; ///< `true` si no puede desactivarse (ej. Facturación).
};

/**
 * @class ExtensionesModel
 * @brief Gestiona el listado, filtrado, búsqueda y persistencia del estado activo de extensiones.
 */
class ExtensionesModel : public QAbstractListModel {
    Q_OBJECT
    Q_PROPERTY(int filtroVista READ filtroVista WRITE setFiltroVista NOTIFY filtroChanged)
    Q_PROPERTY(QString terminoBusqueda READ terminoBusqueda WRITE setTerminoBusqueda NOTIFY filtroChanged)
    Q_PROPERTY(int instaladasCount READ instaladasCount NOTIFY contadoresChanged)
    Q_PROPERTY(int activasCount READ activasCount NOTIFY contadoresChanged)

public:
    /**
     * @enum Roles
     * @brief Roles expuestos a los delegados QML.
     */
    enum Roles {
        IdRole = Qt::UserRole + 1, ///< Identificador (`extId`).
        NombreRole,                ///< Nombre (`nombre`).
        VersionRole,               ///< Versión (`version`).
        DescripcionRole,           ///< Descripción (`descripcion`).
        CategoriaRole,             ///< Categoría (`categoria`).
        AutorRole,                 ///< Autor (`autor`).
        InstaladaRole,             ///< Indicador de instalación (`instalada`).
        ActivaRole,                ///< Indicador de activación (`activa`).
        IntegradaRole,             ///< Indicador de integración (`esIntegrada`).
        DisponibleRole,            ///< Indicador de disponibilidad (`disponible`).
        ObligatoriaRole            ///< Indicador de extensión obligatoria (`obligatoria`).
    };

    /**
     * @brief Inicializa el catálogo de extensiones cargando sus estados desde `QSettings`.
     * @param archivoSettings Ruta INI opcional (usada en pruebas aisladas).
     * @param parent Objeto padre Qt opcional.
     */
    explicit ExtensionesModel(const QString& archivoSettings = QString(), QObject* parent = nullptr);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    int filtroVista() const;           ///< Filtro de pestaña (`0: Instaladas`, `1: Activas`, `2: Explorar`).
    void setFiltroVista(int valor);    ///< Cambia la pestaña de filtrado activa.

    QString terminoBusqueda() const;             ///< Texto actual de búsqueda.
    void setTerminoBusqueda(const QString& termino); ///< Filtra extensiones por nombre, ID, categoría o descripción.

    int instaladasCount() const; ///< Número total de extensiones instaladas.
    int activasCount() const;    ///< Número de extensiones instaladas y activas.

    /**
     * @brief Alterna el estado activo de una extensión instalada y no obligatoria.
     * @param id Identificador único de la extensión.
     */
    Q_INVOKABLE void alternarActiva(const QString& id);

signals:
    void filtroChanged();
    void contadoresChanged();
    void extensionActualizada(const QString& mensaje);

private:
    void inicializarCatalogo();
    void reconstruirVisibles();
    void guardarEstado(const QString& id, bool activa);

    QString archivoSettings_;
    std::vector<ExtensionInfo> todas_;
    std::vector<size_t> visibles_;
    int filtroVista_ = 0; // 0: Instaladas, 1: Activas, 2: Explorar
    QString terminoBusqueda_;
};

} // namespace nexo::bridge
