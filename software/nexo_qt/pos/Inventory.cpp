#include "Store.h"

int Store::inventory(QString action, QVariantMap data) {
    int id = data["id"].toInt();
    QString detail;
    if (action=="Registrar" || action=="Registro rápido" || action=="Modificar") {
        auto name = data["name"].toString().trimmed();
        auto code = data["code"].toString().trimmed();
        int price = data["price"].toInt();
        int stock = data["stock"].toInt();
        if (name.isEmpty() || price<=0)
            throw QString("Revisa la descripción y el precio.");
        if (!code.isEmpty() && !rows("SELECT id FROM products WHERE code=? AND id<>?",{code,id}).isEmpty())
            throw QString("Ese código de barras ya está registrado.");
        if (action=="Modificar") {
            product(id);
            sql("UPDATE products SET name=?,code=nullif(?,''),price=? WHERE id=?",{name,code,price,id});
        } else {
            if (stock<0) throw QString("Revisa las existencias iniciales.");
            id = sql("INSERT INTO products(name,code,price,stock) VALUES(?,nullif(?,''),?,?)",
                     {name,code,price,stock}).lastInsertId().toInt();
        }
        detail = QString("#%1 · %2 · $%3 · Existencias %4").arg(id)
                     .arg(code.isEmpty() ? name : name + " · " + code).arg(price)
                     .arg(product(id)["stock"].toInt());
    } else if (action=="Reactivar") {
        auto update = sql("UPDATE products SET active=1 WHERE id=? AND active=0",{id});
        if (update.numRowsAffected()!=1)
            throw QString("El producto no existe o ya está activo.");
        detail = QString("#%1 · %2").arg(id).arg(product(id)["name"].toString());
    } else {
        auto item = product(id);
        detail = QString("#%1 · %2").arg(id).arg(item["name"].toString());
        if (action=="Desactivar") {
            sql("UPDATE products SET active=0 WHERE id=?",{id});
        } else {
            qint64 before = item["stock"].toLongLong();
            qint64 qty = data["qty"].toInt();
            if (qty<0 || (!qty && action!="Ajustar existencias")) throw QString("Cantidad inválida.");
            qint64 after = qty;
            if (action=="Registrar entrada") after = before+qty;
            else if (action=="Registrar salida") after = before-qty;
            else if (action!="Ajustar existencias") throw QString("Operación desconocida.");
            if (action=="Registrar salida" && after<0) throw QString("Existencias insuficientes.");
            sql("UPDATE products SET stock=? WHERE id=?",{after,id});
            detail += QString(" · %1 → %2").arg(before).arg(after);
        }
    }
    log(action,detail);
    return id;
}
