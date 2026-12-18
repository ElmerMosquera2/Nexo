#pragma once

#include <QObject>
#include <QString>
#include <QVariantMap>

namespace nexo::bridge {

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
    explicit ConfiguracionController(
        const QString& rutaBaseDatos,
        const QString& archivoSettings = QString(),
        QObject* parent = nullptr);

    int preferenciaTema() const;
    void setPreferenciaTema(int valor);

    int presetAcento() const;
    void setPresetAcento(int valor);

    double escalaFuente() const;
    void setEscalaFuente(double valor);

    double nivelTransparencia() const;
    void setNivelTransparencia(double valor);

    bool reducirTransparencia() const;
    void setReducirTransparencia(bool valor);

    bool reducirMovimiento() const;
    void setReducirMovimiento(bool valor);

    QString nombreComercio() const;
    QString nitComercio() const;
    QString direccionComercio() const;
    QString telefonoComercio() const;
    QString pieFactura() const;

    QString rutaBaseDatos() const;
    QString versionApp() const;
    QString modoSqlite() const;

    Q_INVOKABLE void guardarComercio(const QVariantMap& datos);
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
