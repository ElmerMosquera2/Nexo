#include "extensiones/Printing.h"
#include "pos/Store.h"
#include <QQmlContext>
#include <QDir>
#include <QStandardPaths>
#include <QApplication>
#include <QQmlApplicationEngine>

int main(int argc, char *argv[])
{
    QApplication app(argc, argv);

    QCoreApplication::setOrganizationName("Nexo");
    QCoreApplication::setApplicationName("Nexo");
    const auto path = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QDir().mkpath(path);
    try {
        Store store(path + "/nexo.sqlite");
        Printing printing;
        QQmlApplicationEngine engine;
        engine.rootContext()->setContextProperty("printing", &printing);
        engine.rootContext()->setContextProperty("pos", &store);
        QObject::connect(
            &engine,
            &QQmlApplicationEngine::objectCreationFailed,
            &app,
            []() { QCoreApplication::exit(-1); },
            Qt::QueuedConnection);
        engine.loadFromModule("nexo", "Main");

        return QApplication::exec();
    } catch (const QString &error) {
        qCritical() << error;
        return 1;
    }
}
