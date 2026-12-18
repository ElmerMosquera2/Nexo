/**
 * @file NotificacionesModel.hpp
 * @brief Modelo en memoria para la Sección de Notificaciones no invasiva (REQ-3).
 */
#pragma once

#include <QAbstractListModel>
#include <QString>
#include <vector>

namespace nexo::bridge {

/**
 * @struct Notificacion
 * @brief Evento efímero de sesión (confirmación o error) almacenado únicamente en memoria.
 */
struct Notificacion {
    QString nivel;   ///< Nivel de severidad: `"Exito"` o `"Error"`.
    QString modulo;  ///< Módulo origen (ej. `"Ventas"`, `"Inventario"`, `"Facturación"`).
    QString mensaje; ///< Texto descriptivo del evento o ID de operación.
    QString hora;    ///< Marca horaria de recepción (`HH:mm:ss`).
    bool leida = false; ///< Indica si el operador ya revisó el evento.
};

/**
 * @class NotificacionesModel
 * @brief Centraliza confirmaciones y errores en orden cronológico inverso con filtro y contadores.
 */
class NotificacionesModel : public QAbstractListModel {
    Q_OBJECT
    Q_PROPERTY(int noLeidas READ noLeidas NOTIFY contadoresChanged)
    Q_PROPERTY(int erroresNoLeidos READ erroresNoLeidos NOTIFY contadoresChanged)
    Q_PROPERTY(bool tieneErroresNoLeidos READ tieneErroresNoLeidos NOTIFY contadoresChanged)
    Q_PROPERTY(int totalCount READ totalCount NOTIFY contadoresChanged)
    Q_PROPERTY(int erroresCount READ erroresCount NOTIFY contadoresChanged)
    Q_PROPERTY(bool soloErrores READ soloErrores WRITE setSoloErrores NOTIFY soloErroresChanged)

public:
    /**
     * @enum Roles
     * @brief Roles expuestos a los delegados QML.
     */
    enum Roles {
        NivelRole = Qt::UserRole + 1, ///< Nivel (`nivel`).
        ModuloRole,                   ///< Módulo origen (`modulo`).
        MensajeRole,                  ///< Mensaje descriptivo (`mensaje`).
        HoraRole,                     ///< Hora de recepción (`hora`).
        LeidaRole                     ///< Estado de lectura (`leida`).
    };

    explicit NotificacionesModel(QObject* parent = nullptr);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    int noLeidas() const;            ///< Total de notificaciones pendientes de lectura.
    int erroresNoLeidos() const;     ///< Total de errores pendientes de lectura.
    bool tieneErroresNoLeidos() const; ///< `true` si existen errores no leídos (destaca el badge).
    int totalCount() const;          ///< Total de notificaciones registradas en la sesión.
    int erroresCount() const;        ///< Total de errores registrados en la sesión.
    bool soloErrores() const;        ///< `true` cuando el filtro activo muestra únicamente errores.
    void setSoloErrores(bool valor); ///< Activa o desactiva el filtro de solo errores.

    /**
     * @brief Registra una confirmación de operación formateando el mensaje según su prefijo.
     * @param modulo Módulo origen.
     * @param idOperacion ID de operación confirmado por `ColaOperaciones`.
     */
    Q_INVOKABLE void registrarConfirmacion(const QString& modulo, const QString& idOperacion);

    /**
     * @brief Registra un evento informativo de éxito con mensaje personalizado.
     * @param modulo Módulo origen.
     * @param mensaje Texto descriptivo del evento.
     */
    Q_INVOKABLE void registrarInfo(const QString& modulo, const QString& mensaje);

    /**
     * @brief Registra un error de validación o persistencia destacando el indicador lateral.
     * @param modulo Módulo origen.
     * @param mensaje Descripción del error ocurrido.
     */
    Q_INVOKABLE void registrarError(const QString& modulo, const QString& mensaje);

    /**
     * @brief Marca todas las notificaciones de la sesión como leídas y reinicia los contadores.
     */
    Q_INVOKABLE void marcarTodasLeidas();

    /**
     * @brief Limpia la lista de notificaciones en memoria sin afectar los registros de SQLite.
     */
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
