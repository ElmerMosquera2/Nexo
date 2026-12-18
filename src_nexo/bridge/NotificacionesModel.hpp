#pragma once

#include <QAbstractListModel>
#include <QString>
#include <vector>

namespace nexo::bridge {

struct Notificacion {
    QString nivel;   // "Exito" | "Error"
    QString modulo;  // "Ventas" | "Inventario" | ...
    QString mensaje;
    QString hora;
    bool leida = false;
};

class NotificacionesModel : public QAbstractListModel {
    Q_OBJECT
    Q_PROPERTY(int noLeidas READ noLeidas NOTIFY contadoresChanged)
    Q_PROPERTY(int erroresNoLeidos READ erroresNoLeidos NOTIFY contadoresChanged)
    Q_PROPERTY(bool tieneErroresNoLeidos READ tieneErroresNoLeidos NOTIFY contadoresChanged)
    Q_PROPERTY(int totalCount READ totalCount NOTIFY contadoresChanged)
    Q_PROPERTY(int erroresCount READ erroresCount NOTIFY contadoresChanged)
    Q_PROPERTY(bool soloErrores READ soloErrores WRITE setSoloErrores NOTIFY soloErroresChanged)

public:
    enum Roles {
        NivelRole = Qt::UserRole + 1,
        ModuloRole,
        MensajeRole,
        HoraRole,
        LeidaRole
    };

    explicit NotificacionesModel(QObject* parent = nullptr);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    int noLeidas() const;
    int erroresNoLeidos() const;
    bool tieneErroresNoLeidos() const;
    int totalCount() const;
    int erroresCount() const;
    bool soloErrores() const;
    void setSoloErrores(bool valor);

    Q_INVOKABLE void registrarConfirmacion(const QString& modulo, const QString& idOperacion);
    Q_INVOKABLE void registrarInfo(const QString& modulo, const QString& mensaje);
    Q_INVOKABLE void registrarError(const QString& modulo, const QString& mensaje);
    Q_INVOKABLE void marcarTodasLeidas();
    Q_INVOKABLE void limpiar();

signals:
    void contadoresChanged();
    void soloErroresChanged();
    void notificacionRecibida(const QString& nivel, const QString& modulo, const QString& mensaje);

private:
    void agregarNotificacion(Notificacion notif);
    void reconstruirVisibles();
    static QString formatearConfirmacion(const QString& idOperacion);

    std::vector<Notificacion> todas_;
    std::vector<size_t> visibles_;
    bool soloErrores_ = false;
    int noLeidas_ = 0;
    int erroresNoLeidos_ = 0;
    int erroresCount_ = 0;
};

} // namespace nexo::bridge
