#include "../bridge/ConfiguracionController.hpp"
#include "../bridge/ExtensionesModel.hpp"
#include "../bridge/FacturacionController.hpp"
#include "../bridge/FacturasModel.hpp"
#include "../bridge/ImpresionController.hpp"
#include "../bridge/InventarioController.hpp"
#include "../bridge/NotificacionesModel.hpp"
#include "../bridge/OperacionesModel.hpp"
#include "../bridge/ProductosModel.hpp"
#include "../bridge/VentasController.hpp"
#include "../core/ColaOperaciones.hpp"
#include "../core/ModuloFacturacion.hpp"
#include "../core/ModuloInventario.hpp"
#include "../core/ModuloVentas.hpp"
#include "../core/RegistroOperaciones.hpp"

#include <QDir>
#include <QFileInfo>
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

            cfg.setEscalaFuente(1.39); // base 18 px accesible
            QCOMPARE(cfg.escalaFuente(), 1.39);
            cfg.setEscalaFuente(5.0); // clamp superior
            QCOMPARE(cfg.escalaFuente(), 1.65);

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
            QCOMPARE(cfgRecargado.escalaFuente(), 1.65);
            QCOMPARE(cfgRecargado.nivelTransparencia(), 0.35);
            QVERIFY(cfgRecargado.reducirTransparencia());
            QCOMPARE(cfgRecargado.nombreComercio(), QStringLiteral("Tienda Nexo"));
        }

        // Extensiones (REQ-5): Facturación es obligatoria (instalada, activa, no desactivable)
        {
            nexo::bridge::ExtensionesModel ext(iniPath);
            QCOMPARE(ext.instaladasCount(), 3);
            QCOMPARE(ext.activasCount(), 3);

            // Intentar desactivar la extensión obligatoria nexo.facturacion no tiene efecto
            ext.alternarActiva(QStringLiteral("nexo.facturacion"));
            QCOMPARE(ext.activasCount(), 3);

            // Alternar una instalada no obligatoria sí actualiza y persiste
            ext.alternarActiva(QStringLiteral("nexo.paleta-comandos"));
            QCOMPARE(ext.activasCount(), 2);

            // Explorar muestra las extensiones futuras
            ext.setFiltroVista(2);
            QVERIFY(ext.rowCount() >= 1);
        }

        // Facturación sobre venta realizada + datos adicionales posteriores + impresión real (PDF)
        {
            const std::string dbFact = "/tmp/nexo_test_fact.db";
            const QString pdfDir = QStringLiteral("/tmp/nexo_test_impresiones");
            std::remove(dbFact.c_str());
            std::remove((dbFact + "-wal").c_str());
            std::remove((dbFact + "-shm").c_str());

            nexo::core::ColaOperaciones cola(dbFact);
            nexo::core::RegistroOperaciones registro(cola.db());
            nexo::core::ModuloInventario modInv(cola);
            nexo::core::ModuloVentas modVentas(cola);
            nexo::core::ModuloFacturacion modFact(cola);

            nexo::bridge::ProductosModel prodModel;
            nexo::bridge::OperacionesModel opModel;
            nexo::bridge::FacturasModel factModel;
            nexo::bridge::ConfiguracionController cfgCtrl(QString::fromStdString(dbFact), iniPath);
            nexo::bridge::InventarioController invCtrl(modInv, registro, prodModel, opModel);
            nexo::bridge::VentasController ventasCtrl(modVentas, registro, prodModel, opModel);
            nexo::bridge::FacturacionController factCtrl(modFact, modVentas, registro, factModel, opModel, iniPath);
            nexo::bridge::ImpresionController impCtrl(modVentas, cfgCtrl, pdfDir, true);

            QSignalSpy spyInv(&invCtrl, &nexo::bridge::InventarioController::inventarioActualizado);
            QSignalSpy spyVenta(&ventasCtrl, &nexo::bridge::VentasController::operacionConfirmada);
            QSignalSpy spyFact(&factCtrl, &nexo::bridge::FacturacionController::operacionConfirmada);
            QSignalSpy spyComp(&factCtrl, &nexo::bridge::FacturacionController::facturaCompletada);

            QCOMPARE(factCtrl.estilosDisponibles().size(), 1);
            QCOMPARE(factCtrl.estiloSeleccionado(), QStringLiteral("clasico"));

            invCtrl.ingresar({
                {QStringLiteral("descripcion"), QStringLiteral("Panela")},
                {QStringLiteral("marca"), QStringLiteral("Campo")},
                {QStringLiteral("peso"), 1.0},
                {QStringLiteral("precio"), 5000.0}
            });
            QVERIFY(spyInv.wait(2000));
            const int idProd = prodModel.obtenerPorFila(0).value(QStringLiteral("idTabla")).toInt();

            // 1. Realizar una venta rápida
            ventasCtrl.agregarItem(idProd, QStringLiteral("Panela"), 2.0, 5000.0);
            ventasCtrl.confirmarVenta();
            QVERIFY(spyVenta.wait(2000));
            QCOMPARE(spyVenta.takeFirst().at(0).toString(), QStringLiteral("VENTA-1"));

            // 2. Facturación trabaja sobre la venta realizada agregando datos adicionales posteriores
            factCtrl.recargar();
            QCOMPARE(factCtrl.ventasRealizadas().size(), 1);
            factCtrl.emitirSobreVenta(
                QStringLiteral("VENTA-1"),
                QStringLiteral("Cliente Prueba"),
                QStringLiteral("12345"),
                QStringLiteral("3001234567"),
                QStringLiteral("Entrega en mostrador"));
            QVERIFY(spyFact.wait(2000));
            QCOMPARE(spyFact.takeFirst().at(0).toString(), QStringLiteral("FACTURA-1"));
            QCOMPARE(factModel.rowCount(), 1);
            QCOMPARE(factModel.data(factModel.index(0), nexo::bridge::FacturasModel::EstadoRole).toString(), QStringLiteral("Emitida"));
            QCOMPARE(factModel.data(factModel.index(0), nexo::bridge::FacturasModel::ClienteContactoRole).toString(), QStringLiteral("3001234567"));

            // 3. Completar / actualizar datos posteriores sobre la factura existente
            factCtrl.completarFactura(
                QStringLiteral("FACTURA-1"),
                QStringLiteral("Cliente Actualizado"),
                QStringLiteral("900999"),
                QStringLiteral("cliente@nexo.co"),
                QStringLiteral("Nota actualizada"));
            QVERIFY(spyComp.wait(2000));
            QCOMPARE(factModel.data(factModel.index(0), nexo::bridge::FacturasModel::ClienteNombreRole).toString(), QStringLiteral("Cliente Actualizado"));

            // 4. Impresión real (generación de comprobante vía QPrinter)
            const auto resumen = impCtrl.resumenParaImpresion(QStringLiteral("FACTURA-1"));
            QVERIFY(resumen.value(QStringLiteral("encontrado")).toBool());
            QVERIFY(impCtrl.imprimirOperacion(QStringLiteral("FACTURA-1")));
            QVERIFY(QFileInfo::exists(pdfDir + QStringLiteral("/FACTURA-1.pdf")));
            QVERIFY(impCtrl.imprimirOperacion(QStringLiteral("VENTA-1"), {{QStringLiteral("montoRecibido"), 20000.0}, {QStringLiteral("devuelta"), 10000.0}}));
            QVERIFY(QFileInfo::exists(pdfDir + QStringLiteral("/VENTA-1.pdf")));

            // 5. Anulación sin borrado
            factCtrl.anularFactura(QStringLiteral("FACTURA-1"), QStringLiteral("Corrección"));
            QVERIFY(spyFact.wait(2000));
            QCOMPARE(spyFact.takeFirst().at(0).toString(), QStringLiteral("ANULACION-1"));
            QCOMPARE(factModel.data(factModel.index(0), nexo::bridge::FacturasModel::EstadoRole).toString(), QStringLiteral("Anulada"));

            QDir(pdfDir).removeRecursively();
            std::remove(dbFact.c_str());
            std::remove((dbFact + "-wal").c_str());
            std::remove((dbFact + "-shm").c_str());
        }

        std::remove(iniPath.toStdString().c_str());
    }
};

QTEST_MAIN(BridgeTest)
#include "test_bridge.moc"
