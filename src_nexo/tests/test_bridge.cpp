#include "../bridge/ConfiguracionController.hpp"
#include "../bridge/ExtensionesModel.hpp"
#include "../bridge/InventarioController.hpp"
#include "../bridge/NotificacionesModel.hpp"
#include "../bridge/OperacionesModel.hpp"
#include "../bridge/ProductosModel.hpp"
#include "../bridge/VentasController.hpp"
#include "../core/ColaOperaciones.hpp"
#include "../core/ModuloInventario.hpp"
#include "../core/ModuloVentas.hpp"
#include "../core/RegistroOperaciones.hpp"

#include <QSignalSpy>
#include <QtTest/QtTest>
#include <cstdio>
#include <string>

class BridgeTest : public QObject {
    Q_OBJECT

private slots:
    void flujoCompletoVentasEInventario() {
        const std::string dbPath = "/tmp/nexo_test_bridge.db";
        std::remove(dbPath.c_str());
        std::remove((dbPath + "-wal").c_str());
        std::remove((dbPath + "-shm").c_str());

        {
            nexo::core::ColaOperaciones cola(dbPath);
            nexo::core::RegistroOperaciones registro(cola.db());
            nexo::core::ModuloVentas moduloVentas(cola);
            nexo::core::ModuloInventario moduloInventario(cola);

            nexo::bridge::ProductosModel productosModel;
            nexo::bridge::OperacionesModel operacionesModel;
            nexo::bridge::NotificacionesModel notificacionesModel;
            nexo::bridge::VentasController ventas(moduloVentas, registro, productosModel, operacionesModel);
            nexo::bridge::InventarioController inventario(moduloInventario, registro, productosModel, operacionesModel);

            QObject::connect(
                &ventas,
                &nexo::bridge::VentasController::operacionConfirmada,
                &notificacionesModel,
                [&notificacionesModel](const QString& idOp) {
                    notificacionesModel.registrarConfirmacion(QStringLiteral("Ventas"), idOp);
                });
            QObject::connect(
                &ventas,
                &nexo::bridge::VentasController::errorOperacion,
                &notificacionesModel,
                [&notificacionesModel](const QString& msg) {
                    notificacionesModel.registrarError(QStringLiteral("Ventas"), msg);
                });
            QObject::connect(
                &inventario,
                &nexo::bridge::InventarioController::operacionConfirmada,
                &notificacionesModel,
                [&notificacionesModel](const QString& idOp) {
                    notificacionesModel.registrarConfirmacion(QStringLiteral("Inventario"), idOp);
                });
            QObject::connect(
                &inventario,
                &nexo::bridge::InventarioController::errorOperacion,
                &notificacionesModel,
                [&notificacionesModel](const QString& msg) {
                    notificacionesModel.registrarError(QStringLiteral("Inventario"), msg);
                });

            QSignalSpy spyInv(&inventario, &nexo::bridge::InventarioController::inventarioActualizado);
            QSignalSpy spyVenta(&ventas, &nexo::bridge::VentasController::operacionConfirmada);
            QSignalSpy spyErrorInv(&inventario, &nexo::bridge::InventarioController::errorOperacion);

            // Validación de error sin descripción -> se captura en REQ-3 con prioridad de error
            inventario.ingresar({{QStringLiteral("descripcion"), QStringLiteral("")}});
            QCOMPARE(spyErrorInv.count(), 1);
            QCOMPARE(notificacionesModel.rowCount(), 1);
            QCOMPARE(notificacionesModel.noLeidas(), 1);
            QCOMPARE(notificacionesModel.erroresNoLeidos(), 1);
            QVERIFY(notificacionesModel.tieneErroresNoLeidos());
            QCOMPARE(
                notificacionesModel.data(notificacionesModel.index(0), nexo::bridge::NotificacionesModel::NivelRole).toString(),
                QStringLiteral("Error"));
            QCOMPARE(
                notificacionesModel.data(notificacionesModel.index(0), nexo::bridge::NotificacionesModel::ModuloRole).toString(),
                QStringLiteral("Inventario"));

            // Ingreso de producto válido
            inventario.ingresar({
                {QStringLiteral("idProducto"), QStringLiteral("SKU-100")},
                {QStringLiteral("descripcion"), QStringLiteral("Café Molido")},
                {QStringLiteral("marca"), QStringLiteral("Nexo")},
                {QStringLiteral("peso"), 0.5},
                {QStringLiteral("precio"), 8500.0}
            });
            QVERIFY(spyInv.wait(2000));
            QCOMPARE(productosModel.rowCount(), 1);
            QCOMPARE(operacionesModel.rowCount(), 1);
            QCOMPARE(notificacionesModel.totalCount(), 2);
            QCOMPARE(notificacionesModel.noLeidas(), 2);
            // Orden cronológico inverso: la confirmación más reciente está en la fila 0
            QCOMPARE(
                notificacionesModel.data(notificacionesModel.index(0), nexo::bridge::NotificacionesModel::NivelRole).toString(),
                QStringLiteral("Exito"));
            QVERIFY(
                notificacionesModel.data(notificacionesModel.index(0), nexo::bridge::NotificacionesModel::MensajeRole)
                    .toString().contains(QStringLiteral("INGRESO-1")));

            // Filtro de solo errores (REQ-3)
            notificacionesModel.setSoloErrores(true);
            QCOMPARE(notificacionesModel.rowCount(), 1);
            QCOMPARE(
                notificacionesModel.data(notificacionesModel.index(0), nexo::bridge::NotificacionesModel::NivelRole).toString(),
                QStringLiteral("Error"));
            notificacionesModel.setSoloErrores(false);
            QCOMPARE(notificacionesModel.rowCount(), 2);

            // Marcar como leídas reinicia los indicadores sin borrar los eventos
            notificacionesModel.marcarTodasLeidas();
            QCOMPARE(notificacionesModel.noLeidas(), 0);
            QCOMPARE(notificacionesModel.erroresNoLeidos(), 0);
            QVERIFY(!notificacionesModel.tieneErroresNoLeidos());
            QCOMPARE(notificacionesModel.rowCount(), 2);

            const auto prodMap = productosModel.obtenerPorFila(0);
            const int idTabla = prodMap.value(QStringLiteral("idTabla")).toInt();
            QVERIFY(idTabla > 0);

            // Actualización de producto
            inventario.actualizar({
                {QStringLiteral("idTabla"), idTabla},
                {QStringLiteral("idProducto"), QStringLiteral("SKU-100")},
                {QStringLiteral("descripcion"), QStringLiteral("Café Molido Premium")},
                {QStringLiteral("marca"), QStringLiteral("Nexo")},
                {QStringLiteral("peso"), 0.5},
                {QStringLiteral("precio"), 9000.0}
            });
            QVERIFY(spyInv.wait(2000));
            QCOMPARE(productosModel.obtenerPorIdTabla(idTabla).value(QStringLiteral("precio")).toDouble(), 9000.0);

            // Búsqueda y venta
            ventas.buscar(QStringLiteral("Café"));
            QCOMPARE(productosModel.rowCount(), 1);
            ventas.agregarItem(idTabla, QStringLiteral("Café Molido Premium"), 2.0, 9000.0);
            QCOMPARE(ventas.total(), 18000.0);
            ventas.cambiarCantidadItem(0, 1.0);
            QCOMPARE(ventas.total(), 27000.0);
            ventas.cambiarCantidadItem(0, -1.0);
            QCOMPARE(ventas.total(), 18000.0);

            ventas.confirmarVenta();
            QVERIFY(spyVenta.wait(2000));
            QCOMPARE(spyVenta.takeFirst().at(0).toString(), QStringLiteral("VENTA-1"));
            QCOMPARE(ventas.items().size(), 0);
            QVERIFY(
                notificacionesModel.data(notificacionesModel.index(0), nexo::bridge::NotificacionesModel::MensajeRole)
                    .toString().contains(QStringLiteral("Venta cobrada")));

            // Devolución sin ID origen produce error registrado en notificaciones
            ventas.agregarItem(idTabla, QStringLiteral("Café Molido Premium"), 1.0, 9000.0);
            ventas.confirmarDevolucion(QStringLiteral(""));
            QVERIFY(notificacionesModel.tieneErroresNoLeidos());

            // Devolución válida
            ventas.confirmarDevolucion(QStringLiteral("VENTA-1"));
            QVERIFY(spyVenta.wait(2000));
            QCOMPARE(spyVenta.takeFirst().at(0).toString(), QStringLiteral("DEVOLUCION-1"));

            // Consulta
            ventas.confirmarConsulta(QStringLiteral("SKU-100"));
            QVERIFY(spyVenta.wait(2000));
            QCOMPARE(spyVenta.takeFirst().at(0).toString(), QStringLiteral("CONSULTA-1"));
            QCOMPARE(operacionesModel.rowCount(), 5);

            // Limpiar notificaciones de sesión NO afecta los registros de SQLite (REQ-3)
            notificacionesModel.limpiar();
            QCOMPARE(notificacionesModel.rowCount(), 0);
            QCOMPARE(notificacionesModel.totalCount(), 0);
            QCOMPARE(notificacionesModel.noLeidas(), 0);
            ventas.recargarHistorial();
            QCOMPARE(operacionesModel.rowCount(), 5);
        }

        std::remove(dbPath.c_str());
        std::remove((dbPath + "-wal").c_str());
        std::remove((dbPath + "-shm").c_str());
    }

    void configuracionYExtensiones() {
        const QString iniPath = QStringLiteral("/tmp/nexo_test_settings.ini");
        std::remove(iniPath.toStdString().c_str());

        {
            nexo::bridge::ConfiguracionController cfg(QStringLiteral("/tmp/nexo.db"), iniPath);
            QSignalSpy spyOk(&cfg, &nexo::bridge::ConfiguracionController::operacionConfirmada);
            QSignalSpy spyErr(&cfg, &nexo::bridge::ConfiguracionController::errorOperacion);

            cfg.setEscalaFuente(1.20);
            QCOMPARE(cfg.escalaFuente(), 1.20);
            cfg.setEscalaFuente(5.0); // clamp superior
            QCOMPARE(cfg.escalaFuente(), 1.30);

            cfg.setNivelTransparencia(0.35);
            QCOMPARE(cfg.nivelTransparencia(), 0.35);
            cfg.setReducirTransparencia(true);
            QVERIFY(cfg.reducirTransparencia());

            // Validación de comercio sin nombre
            cfg.guardarComercio({{QStringLiteral("nombre"), QStringLiteral("")}});
            QCOMPARE(spyErr.count(), 1);

            // Guardado válido
            cfg.guardarComercio({
                {QStringLiteral("nombre"), QStringLiteral("Tienda Nexo")},
                {QStringLiteral("nit"), QStringLiteral("900123456")}
            });
            QCOMPARE(spyOk.count(), 1);
            QCOMPARE(cfg.nombreComercio(), QStringLiteral("Tienda Nexo"));
        }

        // Persistencia entre instancias
        {
            nexo::bridge::ConfiguracionController cfgRecargado(QStringLiteral("/tmp/nexo.db"), iniPath);
            QCOMPARE(cfgRecargado.escalaFuente(), 1.30);
            QCOMPARE(cfgRecargado.nivelTransparencia(), 0.35);
            QVERIFY(cfgRecargado.reducirTransparencia());
            QCOMPARE(cfgRecargado.nombreComercio(), QStringLiteral("Tienda Nexo"));
        }

        // Extensiones (REQ-5): Facturación no es activable (próximamente)
        {
            nexo::bridge::ExtensionesModel ext(iniPath);
            QCOMPARE(ext.instaladasCount(), 2);
            QCOMPARE(ext.activasCount(), 2);

            // Intentar activar nexo.facturacion no tiene efecto
            ext.alternarActiva(QStringLiteral("nexo.facturacion"));
            QCOMPARE(ext.activasCount(), 2);

            // Alternar una instalada sí actualiza y persiste
            ext.alternarActiva(QStringLiteral("nexo.paleta-comandos"));
            QCOMPARE(ext.activasCount(), 1);

            // Explorar muestra las extensiones futuras (incluyendo Facturación)
            ext.setFiltroVista(2);
            QVERIFY(ext.rowCount() >= 1);
        }

        std::remove(iniPath.toStdString().c_str());
    }
};

QTEST_MAIN(BridgeTest)
#include "test_bridge.moc"
