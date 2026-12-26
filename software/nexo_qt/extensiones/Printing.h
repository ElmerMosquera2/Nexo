#pragma once
#include <QJsonObject>
#include <QSettings>
#include <QPrinter>

class Printing : public QObject {
    Q_OBJECT
    Q_PROPERTY(QStringList formats MEMBER formats CONSTANT)
    Q_PROPERTY(QString button MEMBER button CONSTANT)
    Q_PROPERTY(QString error MEMBER error CONSTANT)
    Q_PROPERTY(bool enabled READ enabled WRITE setEnabled NOTIFY changed)
    Q_PROPERTY(QString format READ format WRITE setFormat NOTIFY changed)
public:
    explicit Printing(QString path = ":/extensiones/impresion/extension.json");
    bool enabled() const { return error.isEmpty() && settings.value("enabled", false).toBool(); }
    QString format() const;
    void setEnabled(bool value);
    void setFormat(QString value);
    Q_INVOKABLE QString print(const QVariantMap &operation, const QVariantList &lines);
    QString render(QPrinter &printer, const QVariantMap &operation, const QVariantList &lines);
signals:
    void changed();
private:
    QSettings settings;
    QJsonObject layouts;
    QStringList formats;
    QString button, initial, error;
};
