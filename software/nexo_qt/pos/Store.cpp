#include "Store.h"
#include <QSqlError>
#include <QSqlRecord>

Store::Store(const QString &file) : db(QSqlDatabase::addDatabase("QSQLITE")) {
    db.setDatabaseName(file);
    if (!db.open()) throw db.lastError().text();
    sql("PRAGMA journal_mode=WAL");
    sql("PRAGMA synchronous=FULL");
    sql("PRAGMA foreign_keys=ON");
    sql("CREATE TABLE IF NOT EXISTS products(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL,"
        "code TEXT UNIQUE COLLATE NOCASE, price INTEGER CHECK(price>0), stock INTEGER, active INTEGER DEFAULT 1)");
    sql("CREATE TABLE IF NOT EXISTS sales(id INTEGER PRIMARY KEY, stamp TEXT DEFAULT CURRENT_TIMESTAMP,"
        "state TEXT, total INTEGER, paid INTEGER)");
    sql("CREATE TABLE IF NOT EXISTS lines(id INTEGER PRIMARY KEY, sale INTEGER REFERENCES sales,"
        "product INTEGER REFERENCES products, name TEXT, price INTEGER, qty INTEGER, returned INTEGER DEFAULT 0,"
        "origin INTEGER REFERENCES lines)");
    sql("CREATE TABLE IF NOT EXISTS reversals(id INTEGER PRIMARY KEY, stamp TEXT DEFAULT CURRENT_TIMESTAMP,"
        "line INTEGER NOT NULL REFERENCES lines, replacement INTEGER UNIQUE REFERENCES lines)");
    sql("CREATE INDEX IF NOT EXISTS reversal_line ON reversals(line)");
    sql("CREATE INDEX IF NOT EXISTS sale_lines ON lines(sale)");
    sql("CREATE INDEX IF NOT EXISTS replacement_origin ON lines(origin)");
    sql("CREATE TABLE IF NOT EXISTS events(id INTEGER PRIMARY KEY, stamp TEXT DEFAULT CURRENT_TIMESTAMP,"
        "action TEXT, detail TEXT, seen INTEGER DEFAULT 0)");
}

QSqlQuery Store::sql(QString statement, QVariantList values) {
    QSqlQuery query(db);
    if (!query.prepare(statement)) throw query.lastError().text();
    for (const auto &v : values) query.addBindValue(v);
    if (!query.exec()) throw query.lastError().text();
    return query;
}

QVariantList Store::rows(QString statement, QVariantList values) {
    auto query = sql(statement, values);
    QVariantList result;
    const auto fields = query.record();
    while (query.next()) {
        QVariantMap item;
        for (int i=0; i<fields.count(); ++i)
            item.insert(fields.fieldName(i), query.value(i));
        result.append(item);
    }
    return result;
}

QVariantList Store::products() {
    return rows("SELECT id,name,coalesce(code,'') code,price,stock,active FROM products ORDER BY name COLLATE NOCASE");
}

QVariantList Store::sales() {
    return rows("SELECT *,datetime(stamp,'localtime') time FROM sales ORDER BY id DESC");
}

QVariantList Store::events() {
    return rows("SELECT *,datetime(stamp,'localtime') time FROM events ORDER BY id DESC");
}

QVariantList Store::lines(int sale) {
    return rows("SELECT * FROM lines WHERE sale=? ORDER BY id",{sale});
}

QVariantMap Store::product(int id) {
    auto found = rows("SELECT * FROM products WHERE id=? AND active=1",{id});
    if (found.isEmpty()) throw QString("El producto ya no está activo.");
    return found.first().toMap();
}

void Store::log(QString action, QString detail) {
    sql("INSERT INTO events(action,detail) VALUES(?,?)",{action,detail});
}

// Qt serializa los comandos en la cola de eventos del único propietario de la conexión.
void Store::submit(QString action, QVariantMap data) {
    QMetaObject::invokeMethod(this, [this, action, data] {
        int productId = 0;
        try {
            if (!db.transaction()) throw db.lastError().text();
            if (action=="Cobrar" || action=="Cancelar venta") checkout(action,data);
            else if (action=="Devolución" || action=="Cambio") reverse(action,data);
            else if (action=="Marcar como leídas") sql("UPDATE events SET seen=1 WHERE seen=0");
            else productId = inventory(action,data);
            if (!db.commit()) throw db.lastError().text();
        } catch (const QString &error) {
            db.rollback();
            emit completed(action,error,0);
            return;
        }
        emit changed();
        emit completed(action,{},productId);
    }, Qt::QueuedConnection);
}
