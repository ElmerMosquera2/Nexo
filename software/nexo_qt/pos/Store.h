#pragma once
#include <QObject>
#include <QSqlDatabase>
#include <QSqlQuery>
#include <QVariantMap>

class Store : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantList products READ products NOTIFY changed)
    Q_PROPERTY(QVariantList operations READ operations NOTIFY changed)
    Q_PROPERTY(QVariantList sales READ sales NOTIFY changed)
    Q_PROPERTY(QVariantList events READ events NOTIFY changed)
public:
    explicit Store(const QString &file);
    QVariantList products();
    QVariantList sales();
    QVariantList operations();
    QVariantList events();
    Q_INVOKABLE QVariantList lines(int sale);
    Q_INVOKABLE void submit(QString action, QVariantMap data);
signals:
    void changed();
    void completed(QString action, QString error, int productId);
private:
    QSqlDatabase db;
    QSqlQuery sql(QString statement, QVariantList values = {});
    QVariantList rows(QString statement, QVariantList values = {});
    QVariantMap product(int id);
    void log(QString action, QString detail);
    int inventory(QString action, QVariantMap data);
    void checkout(QString action, QVariantMap data);
    void reverse(QString action, QVariantMap data);
};
