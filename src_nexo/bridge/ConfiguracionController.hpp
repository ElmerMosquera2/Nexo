/**
 * @file ConfiguracionController.hpp
 * @brief Controlador de personalización, accesibilidad, datos del comercio y diagnóstico del sistema (dominio-4 / REQ-4).
 */
#pragma once

#include <QObject>
#include <QString>
#include <QVariantMap>

namespace nexo::bridge {

/**
 * @class ConfiguracionController
 * @brief Persiste preferencias visuales y datos del establecimiento mediante `QSettings` sin escribir en `nexo.db`.
 */
class ConfiguracionController : public QObject {
    Q_OBJECT
    Q_PROPERTY(int preferenciaTema READ preferenciaTema WRITE setPreferenciaTema NOTIFY aparienciaChanged)
    Q_PROPERTY(int presetAcento READ presetAcento WRITE setPresetAcento NOTIFY aparienciaChanged)
    Q_PROPERTY(double escalaFuente READ escalaFuente WRITE setEscalaFuente NOTIFY aparienciaChanged)
    Q_PROPERTY(double nivelTransparencia READ nivelTransparencia WRITE setNivelTransparencia NOTIFY aparienciaChanged)
    Q_PROPERTY(bool reducirTransparencia READ reducirTransparencia WRITE setReducirTransparencia NOTIFY aparienciaChanged)
    Q_PROPERTY(bool reducirMovimiento READ reducirMovimiento WRITE setReducirMovimiento NOTIFY aparienciaChanged)

    Q_PROPERTY(QString nombreComercio READ nombreComercio NOTIFY comercioChanged)
    Q_PROPERTY(QString nitComercio READ nitComercio NOTIFY comercioChanged)
    Q_PROPERTY(QString direccionComercio READ direccionComercio NOTIFY comercioChanged)
    Q_PROPERTY(QString telefonoComercio READ telefonoComercio NOTIFY comercioChanged)
    Q_PROPERTY(QString pieFactura READ pieFactura NOTIFY comercioChanged)

    Q_PROPERTY(QString rutaBaseDatos READ rutaBaseDatos CONSTANT)
    Q_PROPERTY(QString versionApp READ versionApp CONSTANT)
    Q_PROPERTY(QString modoSqlite READ modoSqlite CONSTANT)

public:
    /**
     * @brief Carga las preferencias persistidas y expone información de solo lectura del entorno SQLite.
     * @param rutaBaseDatos Ruta activa del archivo único `nexo.db`.
     * @param archivoSettings Ruta INI opcional (usada en pruebas aisladas).
     * @param parent Objeto padre Qt opcional.
     */
    explicit ConfiguracionController(
        const QString& rutaBaseDatos,
        const QString& archivoSettings = QString(),
        QObject* parent = nullptr);

    int preferenciaTema() const;          ///< Modo de tema (`0: Sistema`, `1: Claro`, `2: Oscuro`).
    void setPreferenciaTema(int valor);   ///< Actualiza y persiste el modo de tema.

    int presetAcento() const;             ///< Índice del preset de acento (`0..4`).
    void setPresetAcento(int valor);      ///< Actualiza y persiste el color de acento.

    double escalaFuente() const;          ///< Escala tipográfica global (`0.85` a `1.65`; `1.39` ≈ 18 px base).
    void setEscalaFuente(double valor);   ///< Actualiza y persiste la escala de fuente.

    double nivelTransparencia() const;        ///< Intensidad gradual de transparencia (`0.0` a `1.0`).
    void setNivelTransparencia(double valor); ///< Actualiza y persiste el nivel de transparencia.

    bool reducirTransparencia() const;        ///< `true` si se fuerza el respaldo opaco `solid`.
    void setReducirTransparencia(bool valor); ///< Activa o desactiva el modo opaco de accesibilidad.

    bool reducirMovimiento() const;           ///< `true` si se desactivan transiciones y resortes.
    void setReducirMovimiento(bool valor);    ///< Activa o desactiva la reducción de movimiento.

    QString nombreComercio() const;    ///< Razón social o nombre del establecimiento.
    QString nitComercio() const;       ///< NIT o documento fiscal opcional.
    QString direccionComercio() const; ///< Dirección física del establecimiento.
    QString telefonoComercio() const;  ///< Teléfono de contacto.
    QString pieFactura() const;        ///< Nota al pie impresa en comprobantes y facturas.

    QString rutaBaseDatos() const; ///< Ruta del archivo único SQLite (solo lectura).
    QString versionApp() const;    ///< Versión actual de la aplicación.
    QString modoSqlite() const;    ///< Resumen de los PRAGMAs de seguridad activos (ADR-1).

    /**
     * @brief Valida y persiste los datos del comercio utilizados en encabezados de comprobantes y facturas.
     * @param datos Mapa con `nombre`, `nit`, `direccion`, `telefono` y `pieFactura`.
     */
    Q_INVOKABLE void guardarComercio(const QVariantMap& datos);

    /**
     * @brief Restaura tema, acento, tamaño de fuente, transparencia y movimiento a sus valores iniciales.
     */
    Q_INVOKABLE void restablecerApariencia();

signals:
    void aparienciaChanged();
    void comercioChanged();
    void operacionConfirmada(const QString& mensaje);
    void errorOperacion(const QString& mensaje);

private:
    void cargar();
    void guardarValor(const QString& clave, const QVariant& valor);

    QString rutaBaseDatos_;
    QString archivoSettings_;

    int preferenciaTema_ = 0;
    int presetAcento_ = 0;
    double escalaFuente_ = 1.0;
    double nivelTransparencia_ = 0.72;
    bool reducirTransparencia_ = false;
    bool reducirMovimiento_ = false;

    QString nombreComercio_;
    QString nitComercio_;
    QString direccionComercio_;
    QString telefonoComercio_;
    QString pieFactura_;
};

} // namespace nexo::bridge
