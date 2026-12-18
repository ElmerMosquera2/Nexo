#include "ConfiguracionController.hpp"

#include <QSettings>
#include <algorithm>
#include <cmath>
#include <memory>

namespace nexo::bridge {

namespace {

std::unique_ptr<QSettings> crearSettings(const QString& archivoSettings) {
    if (!archivoSettings.isEmpty()) {
        return std::make_unique<QSettings>(archivoSettings, QSettings::IniFormat);
    }
    return std::make_unique<QSettings>(QStringLiteral("nexo"), QStringLiteral("nexo"));
}

} // namespace

ConfiguracionController::ConfiguracionController(
    const QString& rutaBaseDatos,
    const QString& archivoSettings,
    QObject* parent)
    : QObject(parent)
    , rutaBaseDatos_(rutaBaseDatos)
    , archivoSettings_(archivoSettings) {
    cargar();
}

void ConfiguracionController::cargar() {
    auto settings = crearSettings(archivoSettings_);
    preferenciaTema_ = std::clamp(settings->value(QStringLiteral("apariencia/tema"), 0).toInt(), 0, 2);
    presetAcento_ = std::clamp(settings->value(QStringLiteral("apariencia/acento"), 0).toInt(), 0, 4);
    escalaFuente_ = std::clamp(settings->value(QStringLiteral("apariencia/escalaFuente"), 1.0).toDouble(), 0.85, 1.65);
    nivelTransparencia_ = std::clamp(settings->value(QStringLiteral("apariencia/nivelTransparencia"), 0.72).toDouble(), 0.0, 1.0);
    reducirTransparencia_ = settings->value(QStringLiteral("apariencia/reducirTransparencia"), false).toBool();
    reducirMovimiento_ = settings->value(QStringLiteral("apariencia/reducirMovimiento"), false).toBool();

    nombreComercio_ = settings->value(QStringLiteral("comercio/nombre"), QString()).toString();
    nitComercio_ = settings->value(QStringLiteral("comercio/nit"), QString()).toString();
    direccionComercio_ = settings->value(QStringLiteral("comercio/direccion"), QString()).toString();
    telefonoComercio_ = settings->value(QStringLiteral("comercio/telefono"), QString()).toString();
    pieFactura_ = settings->value(QStringLiteral("comercio/pieFactura"), QString()).toString();
}

void ConfiguracionController::guardarValor(const QString& clave, const QVariant& valor) {
    auto settings = crearSettings(archivoSettings_);
    settings->setValue(clave, valor);
    settings->sync();
}

int ConfiguracionController::preferenciaTema() const { return preferenciaTema_; }
void ConfiguracionController::setPreferenciaTema(int valor) {
    const int clamped = std::clamp(valor, 0, 2);
    if (preferenciaTema_ == clamped) return;
    preferenciaTema_ = clamped;
    guardarValor(QStringLiteral("apariencia/tema"), clamped);
    emit aparienciaChanged();
}

int ConfiguracionController::presetAcento() const { return presetAcento_; }
void ConfiguracionController::setPresetAcento(int valor) {
    const int clamped = std::clamp(valor, 0, 4);
    if (presetAcento_ == clamped) return;
    presetAcento_ = clamped;
    guardarValor(QStringLiteral("apariencia/acento"), clamped);
    emit aparienciaChanged();
}

double ConfiguracionController::escalaFuente() const { return escalaFuente_; }
void ConfiguracionController::setEscalaFuente(double valor) {
    const double clamped = std::round(std::clamp(valor, 0.85, 1.65) * 100.0) / 100.0;
    if (std::abs(escalaFuente_ - clamped) < 0.001) return;
    escalaFuente_ = clamped;
    guardarValor(QStringLiteral("apariencia/escalaFuente"), clamped);
    emit aparienciaChanged();
}

double ConfiguracionController::nivelTransparencia() const { return nivelTransparencia_; }
void ConfiguracionController::setNivelTransparencia(double valor) {
    const double clamped = std::round(std::clamp(valor, 0.0, 1.0) * 100.0) / 100.0;
    if (std::abs(nivelTransparencia_ - clamped) < 0.001) return;
    nivelTransparencia_ = clamped;
    guardarValor(QStringLiteral("apariencia/nivelTransparencia"), clamped);
    emit aparienciaChanged();
}

bool ConfiguracionController::reducirTransparencia() const { return reducirTransparencia_; }
void ConfiguracionController::setReducirTransparencia(bool valor) {
    if (reducirTransparencia_ == valor) return;
    reducirTransparencia_ = valor;
    guardarValor(QStringLiteral("apariencia/reducirTransparencia"), valor);
    emit aparienciaChanged();
}

bool ConfiguracionController::reducirMovimiento() const { return reducirMovimiento_; }
void ConfiguracionController::setReducirMovimiento(bool valor) {
    if (reducirMovimiento_ == valor) return;
    reducirMovimiento_ = valor;
    guardarValor(QStringLiteral("apariencia/reducirMovimiento"), valor);
    emit aparienciaChanged();
}

QString ConfiguracionController::nombreComercio() const { return nombreComercio_; }
QString ConfiguracionController::nitComercio() const { return nitComercio_; }
QString ConfiguracionController::direccionComercio() const { return direccionComercio_; }
QString ConfiguracionController::telefonoComercio() const { return telefonoComercio_; }
QString ConfiguracionController::pieFactura() const { return pieFactura_; }

QString ConfiguracionController::rutaBaseDatos() const { return rutaBaseDatos_; }
QString ConfiguracionController::versionApp() const { return QStringLiteral("0.1"); }
QString ConfiguracionController::modoSqlite() const {
    return QStringLiteral("WAL · synchronous = FULL · foreign_keys = ON");
}

void ConfiguracionController::guardarComercio(const QVariantMap& datos) {
    const QString nombre = datos.value(QStringLiteral("nombre")).toString().trimmed();
    if (nombre.isEmpty()) {
        emit errorOperacion(QStringLiteral("La razón social o nombre del comercio es obligatorio."));
        return;
    }

    nombreComercio_ = nombre;
    nitComercio_ = datos.value(QStringLiteral("nit")).toString().trimmed();
    direccionComercio_ = datos.value(QStringLiteral("direccion")).toString().trimmed();
    telefonoComercio_ = datos.value(QStringLiteral("telefono")).toString().trimmed();
    pieFactura_ = datos.value(QStringLiteral("pieFactura")).toString().trimmed();

    auto settings = crearSettings(archivoSettings_);
    settings->setValue(QStringLiteral("comercio/nombre"), nombreComercio_);
    settings->setValue(QStringLiteral("comercio/nit"), nitComercio_);
    settings->setValue(QStringLiteral("comercio/direccion"), direccionComercio_);
    settings->setValue(QStringLiteral("comercio/telefono"), telefonoComercio_);
    settings->setValue(QStringLiteral("comercio/pieFactura"), pieFactura_);
    settings->sync();

    emit comercioChanged();
    emit operacionConfirmada(QStringLiteral("Datos del comercio guardados"));
}

void ConfiguracionController::restablecerApariencia() {
    preferenciaTema_ = 0;
    presetAcento_ = 0;
    escalaFuente_ = 1.0;
    nivelTransparencia_ = 0.72;
    reducirTransparencia_ = false;
    reducirMovimiento_ = false;

    auto settings = crearSettings(archivoSettings_);
    settings->setValue(QStringLiteral("apariencia/tema"), preferenciaTema_);
    settings->setValue(QStringLiteral("apariencia/acento"), presetAcento_);
    settings->setValue(QStringLiteral("apariencia/escalaFuente"), escalaFuente_);
    settings->setValue(QStringLiteral("apariencia/nivelTransparencia"), nivelTransparencia_);
    settings->setValue(QStringLiteral("apariencia/reducirTransparencia"), reducirTransparencia_);
    settings->setValue(QStringLiteral("apariencia/reducirMovimiento"), reducirMovimiento_);
    settings->sync();

    emit aparienciaChanged();
    emit operacionConfirmada(QStringLiteral("Apariencia restablecida a valores por defecto"));
}

} // namespace nexo::bridge
