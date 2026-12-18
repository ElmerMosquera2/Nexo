/**
 * @file main.cpp
 * @brief Punto de entrada de Nexo: inicializa la arquitectura en 3 capas (ADR-2), conecta REQ-3 y carga QML.
 */
#include "bridge/ConfiguracionController.hpp"
#include "bridge/ExtensionesModel.hpp"
#include "bridge/FacturacionController.hpp"
#include "bridge/FacturasModel.hpp"
#include "bridge/ImpresionController.hpp"
#include "bridge/InventarioController.hpp"
#include "bridge/NotificacionesModel.hpp"
#include "bridge/OperacionesModel.hpp"
#include "bridge/ProductosModel.hpp"
#include "bridge/VentasController.hpp"
#include "core/ColaOperaciones.hpp"
#include "core/ModuloFacturacion.hpp"
#include "core/ModuloInventario.hpp"
#include "core/ModuloVentas.hpp"
#include "core/RegistroOperaciones.hpp"

#include <QDir>
#include <QFileInfo>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QStandardPaths>

/**
 * @brief Arranca la aplicación Qt/QML, prepara `nexo.db` con `ColaOperaciones` y enlaza todos los controladores.
 * @param argc Número de argumentos de línea de comandos.
 * @param argv Arreglo de argumentos de línea de comandos.
 * @return Código de salida del bucle de eventos de Qt.
 */
int main(int argc, char* argv[]) {
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("nexo"));
    app.setOrganizationName(QStringLiteral("nexo"));

    QString dataDir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    if (dataDir.isEmpty() || !QDir().mkpath(dataDir)) {
        dataDir = QDir::currentPath();
        if (!QFileInfo(dataDir).isWritable()) {
            dataDir = QStandardPaths::writableLocation(QStandardPaths::TempLocation);
        }
    }
    QDir().mkpath(dataDir);
    const QString dbPath = QDir(dataDir).filePath(QStringLiteral("nexo.db"));

    nexo::core::ColaOperaciones cola(dbPath.toStdString());
    nexo::core::RegistroOperaciones registro(cola.db());
    nexo::core::ModuloVentas moduloVentas(cola);
    nexo::core::ModuloInventario moduloInventario(cola);
    nexo::core::ModuloFacturacion moduloFacturacion(cola);

    nexo::bridge::ProductosModel productosModel;
    nexo::bridge::OperacionesModel operacionesModel;
    nexo::bridge::FacturasModel facturasModel;
    nexo::bridge::NotificacionesModel notificacionesModel;
    nexo::bridge::ConfiguracionController configuracionController(dbPath);
    nexo::bridge::ExtensionesModel extensionesModel;
    nexo::bridge::VentasController ventasController(
        moduloVentas, registro, productosModel, operacionesModel);
    nexo::bridge::InventarioController inventarioController(
        moduloInventario, registro, productosModel, operacionesModel);
    nexo::bridge::FacturacionController facturacionController(
        moduloFacturacion, moduloVentas, registro, facturasModel, operacionesModel);
    const QString printDir = QDir(dataDir).filePath(QStringLiteral("impresiones"));
    nexo::bridge::ImpresionController impresionController(
        moduloVentas, configuracionController, printDir);

    // REQ-3: Captura centralizada y no invasiva de confirmaciones y errores en memoria
    QObject::connect(
        &ventasController,
        &nexo::bridge::VentasController::operacionConfirmada,
        &notificacionesModel,
        [&notificacionesModel](const QString& idOp) {
            notificacionesModel.registrarConfirmacion(QStringLiteral("Ventas"), idOp);
        });
    QObject::connect(
        &ventasController,
        &nexo::bridge::VentasController::errorOperacion,
        &notificacionesModel,
        [&notificacionesModel](const QString& mensaje) {
            notificacionesModel.registrarError(QStringLiteral("Ventas"), mensaje);
        });
    QObject::connect(
        &inventarioController,
        &nexo::bridge::InventarioController::operacionConfirmada,
        &notificacionesModel,
        [&notificacionesModel](const QString& idOp) {
            notificacionesModel.registrarConfirmacion(QStringLiteral("Inventario"), idOp);
        });
    QObject::connect(
        &inventarioController,
        &nexo::bridge::InventarioController::errorOperacion,
        &notificacionesModel,
        [&notificacionesModel](const QString& mensaje) {
            notificacionesModel.registrarError(QStringLiteral("Inventario"), mensaje);
        });
    QObject::connect(
        &configuracionController,
        &nexo::bridge::ConfiguracionController::operacionConfirmada,
        &notificacionesModel,
        [&notificacionesModel](const QString& mensaje) {
            notificacionesModel.registrarInfo(QStringLiteral("Configuración"), mensaje);
        });
    QObject::connect(
        &configuracionController,
        &nexo::bridge::ConfiguracionController::errorOperacion,
        &notificacionesModel,
        [&notificacionesModel](const QString& mensaje) {
            notificacionesModel.registrarError(QStringLiteral("Configuración"), mensaje);
        });
    QObject::connect(
        &extensionesModel,
        &nexo::bridge::ExtensionesModel::extensionActualizada,
        &notificacionesModel,
        [&notificacionesModel](const QString& mensaje) {
            notificacionesModel.registrarInfo(QStringLiteral("Extensiones"), mensaje);
        });
    QObject::connect(
        &facturacionController,
        &nexo::bridge::FacturacionController::operacionConfirmada,
        &notificacionesModel,
        [&notificacionesModel](const QString& idOp) {
            notificacionesModel.registrarConfirmacion(QStringLiteral("Facturación"), idOp);
        });
    QObject::connect(
        &facturacionController,
        &nexo::bridge::FacturacionController::facturaCompletada,
        &notificacionesModel,
        [&notificacionesModel](const QString& idFactura) {
            notificacionesModel.registrarInfo(
                QStringLiteral("Facturación"),
                QStringLiteral("Datos adicionales guardados · ") + idFactura);
        });
    QObject::connect(
        &facturacionController,
        &nexo::bridge::FacturacionController::errorOperacion,
        &notificacionesModel,
        [&notificacionesModel](const QString& mensaje) {
            notificacionesModel.registrarError(QStringLiteral("Facturación"), mensaje);
        });
    QObject::connect(
        &impresionController,
        &nexo::bridge::ImpresionController::impresionConfirmada,
        &notificacionesModel,
        [&notificacionesModel](const QString& mensaje) {
            notificacionesModel.registrarInfo(QStringLiteral("Impresión"), mensaje);
        });
    QObject::connect(
        &impresionController,
        &nexo::bridge::ImpresionController::errorImpresion,
        &notificacionesModel,
        [&notificacionesModel](const QString& mensaje) {
            notificacionesModel.registrarError(QStringLiteral("Impresión"), mensaje);
        });

    // Cargar estado inicial antes de mostrar la pantalla Home (Ventas)
    inventarioController.recargar();
    facturacionController.recargar();

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("productosModel"), &productosModel);
    engine.rootContext()->setContextProperty(QStringLiteral("operacionesModel"), &operacionesModel);
    engine.rootContext()->setContextProperty(QStringLiteral("facturasModel"), &facturasModel);
    engine.rootContext()->setContextProperty(QStringLiteral("notificacionesModel"), &notificacionesModel);
    engine.rootContext()->setContextProperty(QStringLiteral("configuracionController"), &configuracionController);
    engine.rootContext()->setContextProperty(QStringLiteral("extensionesModel"), &extensionesModel);
    engine.rootContext()->setContextProperty(QStringLiteral("facturacionController"), &facturacionController);
    engine.rootContext()->setContextProperty(QStringLiteral("impresionController"), &impresionController);
    engine.rootContext()->setContextProperty(QStringLiteral("ventasController"), &ventasController);
    engine.rootContext()->setContextProperty(QStringLiteral("inventarioController"), &inventarioController);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.loadFromModule("nexo", "Main");

    return QGuiApplication::exec();
}
