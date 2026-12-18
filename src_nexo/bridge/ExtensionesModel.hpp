#pragma once

#include <QAbstractListModel>
#include <QString>
#include <vector>

namespace nexo::bridge {

struct ExtensionInfo {
    QString id;
    QString nombre;
    QString version;
    QString descripcion;
    QString categoria;
    QString autor;
    bool instalada = false;
    bool activa = false;
    bool esIntegrada = false;
    bool disponible = false;
    bool obligatoria = false;
};

class ExtensionesModel : public QAbstractListModel {
    Q_OBJECT
    Q_PROPERTY(int filtroVista READ filtroVista WRITE setFiltroVista NOTIFY filtroChanged)
    Q_PROPERTY(QString terminoBusqueda READ terminoBusqueda WRITE setTerminoBusqueda NOTIFY filtroChanged)
    Q_PROPERTY(int instaladasCount READ instaladasCount NOTIFY contadoresChanged)
    Q_PROPERTY(int activasCount READ activasCount NOTIFY contadoresChanged)

public:
    enum Roles {
        IdRole = Qt::UserRole + 1,
        NombreRole,
        VersionRole,
        DescripcionRole,
        CategoriaRole,
        AutorRole,
        InstaladaRole,
        ActivaRole,
        IntegradaRole,
        DisponibleRole,
        ObligatoriaRole
    };

    explicit ExtensionesModel(const QString& archivoSettings = QString(), QObject* parent = nullptr);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    int filtroVista() const;
    void setFiltroVista(int valor);

    QString terminoBusqueda() const;
    void setTerminoBusqueda(const QString& termino);

    int instaladasCount() const;
    int activasCount() const;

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
