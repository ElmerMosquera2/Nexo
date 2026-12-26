#include "Store.h"

void Store::checkout(QString action, QVariantMap data) {
    const bool charge = action=="Cobrar";
    const auto cart = data["cart"].toList();
    if (cart.isEmpty()) throw QString("El ticket está vacío.");
    qint64 paid = charge ? data["paid"].toLongLong() : 0;
    auto sale = sql("INSERT INTO sales(state,paid,stamp) VALUES(?,?,strftime('%Y-%m-%d %H:%M:%f','now'))",
                    {charge ? "Finalizada" : "Cancelada",paid}).lastInsertId();
    qint64 total = 0;
    for (const auto &value : cart) {
        auto line = value.toMap();
        int id = line["id"].toInt(), qty = line["qty"].toInt();
        qint64 price = line["price"].toInt();
        if (qty<=0 || qty>99999 || price<=0) throw QString("Revisa las cantidades.");
        if (charge) {
            auto current = product(id);
            if (current["price"].toInt()!=price || current["name"]!=line["name"])
                throw QString("El producto cambió. Retíralo del ticket y agrégalo de nuevo.");
            sql("UPDATE products SET stock=stock-? WHERE id=?",{qty,id});
        }
        total += price*qty;
        sql("INSERT INTO lines(sale,product,name,price,qty) VALUES(?,?,?,?,?)",
            {sale,id,line["name"],price,qty});
    }
    if (charge && paid<total) throw QString("El efectivo recibido es insuficiente.");
    sql("UPDATE sales SET total=? WHERE id=?",{total,sale});
    log(action,QString("Venta #%1 · $%2").arg(sale.toInt()).arg(total));
}

void Store::reverse(QString action, QVariantMap data) {
    int id = data["line"].toInt();
    auto found = rows("SELECT l.* FROM lines l JOIN sales s ON s.id=l.sale "
                      "WHERE l.id=? AND s.state='Finalizada' AND l.returned<l.qty",{id});
    if (found.isEmpty()) throw QString("No quedan unidades para devolver.");
    auto line = found.first().toMap();
    sql("UPDATE lines SET returned=returned+1 WHERE id=?",{id});
    sql("UPDATE products SET stock=stock+1 WHERE id=?",{line["product"]});
    QString detail = QString("Venta #%1 · %2").arg(line["sale"].toInt()).arg(line["name"].toString());
    QVariant replacementLine;
    int difference = -line["price"].toInt();
    if (action=="Cambio") {
        int replacement = data["replacement"].toInt();
        auto item = product(replacement);
        if (replacement==line["product"].toInt()) throw QString("Selecciona otro producto.");
        sql("UPDATE products SET stock=stock-1 WHERE id=?",{replacement});
        replacementLine = sql("INSERT INTO lines(sale,product,name,price,qty,origin) VALUES(?,?,?,?,1,?)",
            {line["sale"],replacement,item["name"],item["price"],id}).lastInsertId();
        difference += item["price"].toInt();
        detail += " → " + item["name"].toString();
    }
    sql("INSERT INTO reversals(line,replacement,stamp) VALUES(?,?,strftime('%Y-%m-%d %H:%M:%f','now'))",{id,replacementLine});
    log(action,detail+QString(" · $%1").arg(difference));
}

QVariantList Store::operations() {
    // Las líneas antiguas sólo conservan un contador y el origen de cada cambio.
    // Se agrupan las devoluciones sin fecha y se descuentan los cambios y los registros nuevos.
    return rows(R"SQL(
        WITH movements(line, replacement, stamp, qty, sequence) AS (
            SELECT line, replacement, stamp, 1, id FROM reversals
            UNION ALL
            SELECT origin, id, NULL, 1, id FROM lines c
            WHERE origin IS NOT NULL AND NOT EXISTS
                (SELECT 1 FROM reversals WHERE replacement=c.id)
            UNION ALL
            SELECT id, NULL, NULL, returned
                - (SELECT count(*) FROM lines c WHERE c.origin=l.id)
                - (SELECT count(*) FROM reversals r WHERE r.line=l.id AND replacement IS NULL), id
            FROM lines l WHERE returned>0
        ), history AS (
            SELECT s.id, s.stamp, s.state, s.paid, s.total, 'Venta' kind,
                   group_concat(l.name, ', ') names, group_concat(p.code, ' ') codes,
                   NULL line, NULL replacement, NULL qty, 0 sequence
            FROM sales s JOIN lines l ON l.sale=s.id AND l.origin IS NULL
            JOIN products p ON p.id=l.product GROUP BY s.id
            UNION ALL
            SELECT l.sale, m.stamp, '', NULL, coalesce(c.price,0)-l.price*m.qty,
                   CASE WHEN c.id IS NULL THEN 'Devolución' ELSE 'Cambio' END,
                   l.name || coalesce(' → ' || c.name,''),
                   coalesce(p.code,'') || ' ' || coalesce(q.code,''),
                   l.id, c.id, m.qty, m.sequence
            FROM movements m JOIN lines l ON l.id=m.line JOIN products p ON p.id=l.product
            LEFT JOIN lines c ON c.id=m.replacement LEFT JOIN products q ON q.id=c.product
            WHERE m.qty>0
        )
        SELECT *, coalesce(datetime(stamp,'localtime'),'Sin fecha registrada') time
        FROM history ORDER BY stamp DESC, sequence DESC, id DESC
    )SQL");
}
