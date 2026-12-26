#include "Printing.h"
#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QPrintDialog>
#include <QPrinterInfo>
#include <QTextDocument>
#include <QAbstractTextDocumentLayout>
#include <QLocale>
#include <cmath>

Printing::Printing(QString path) {
    settings.beginGroup("extensions/nexo.impresion");
    QFile file(path);
    error = "nexo.impresion · No se pudo leer extension.json";
    if (!file.open(QIODevice::ReadOnly)) return;
    const auto root = QJsonDocument::fromJson(file.readAll()).object();
    error = "nexo.impresion · Identidad o contrato incompatible";
    if (root["id"] != "nexo.impresion" || root["compatibilidad"]["contrato"] != "1.0") return;
    error = "nexo.impresion · Permisos incompatibles";
    if (root["permisos"] != QJsonArray{"ticket.leer","impresora.usar"}) return;
    const auto contributions = root["contribuciones"].toArray();
    const auto entry = contributions.at(0);
    const auto action = root["acciones"]["imprimir"];
    error = "nexo.impresion · Contribución o acción incompatible";
    if (contributions.size()!=1 || entry["tipo"]!="boton" || entry["destino"]!="ventas.ticket.acciones"
        || entry["accion"]!="imprimir" || entry["texto"].toString().isEmpty()
        || action["operacion"]!="impresion.imprimir"
        || action["parametros"]["ticket"]["contexto"]!="ticket"
        || action["parametros"]["formato"]["preferencia"]!="formato") return;
    const auto selector = root["configuracion"]["formato"];
    initial = selector["inicial"].toString();
    layouts = root["plantillas"].toObject();
    error = "nexo.impresion · Formato inicial inválido";
    if (selector["tipo"]!="selector" || !selector["opciones"].toArray().contains(initial)) return;
    QStringList names;
    for (auto value : selector["opciones"].toArray()) {
        const QString name = value.toString();
        const auto layout = layouts.value(name);
        error = "nexo.impresion · Plantilla inválida: " + name;
        const int margin = layout["margen"].toInt(), font = layout["fuente"].toInt();
        if (name.isEmpty() || names.contains(name) || margin<2 || margin>16 || font<7 || font>14
            || !QStringList{"58","80","A5","A4"}.contains(layout["papel"].toString())
            || (layout["detalle"]!="tabla" && layout["detalle"]!="compacto")) return;
        names.append(name);
    }
    formats = names;
    button = entry["texto"].toString();
    error.clear();
}

QString Printing::format() const {
    const auto saved = settings.value("format").toString();
    return formats.contains(saved) ? saved : initial;
}

void Printing::setFormat(QString value) {
    if (!formats.contains(value)) return;
    settings.setValue("format", value);
    emit changed();
}

void Printing::setEnabled(bool value) {
    if (!error.isEmpty()) return;
    settings.setValue("enabled", value);
    emit changed();
}

QString Printing::print(const QVariantMap &operation, const QVariantList &lines) {
    if (!enabled()) return "Impresión desactivada";
    if (QPrinterInfo::availablePrinterNames().isEmpty()) return "No hay impresoras disponibles.";
    QPrinter printer;
    QPrintDialog dialog(&printer);
    dialog.setWindowTitle("Imprimir ticket · " + format());
    if (dialog.exec()!=QDialog::Accepted) return {};
    return render(printer, operation, lines);
}

QString Printing::render(QPrinter &printer, const QVariantMap &op, const QVariantList &lines) {
    if (!enabled()) return "Impresión desactivada";
    const auto layout = layouts.value(format());
    const bool compact = layout["detalle"]=="compacto";
    const auto paper = layout["papel"].toString();
    const auto kind = op.value("kind").toString();
    const bool sale = kind=="Venta";
    const auto money = [](qint64 amount) {
        return "$" + QLocale(QLocale::Spanish, QLocale::Colombia).toString(amount);
    };
    QString html = QString("<center><b>NEXO</b><br>%1 · Ticket #%2<br>%3<br>%4</center><hr>")
        .arg(kind.toHtmlEscaped(), op.value("id").toString(), op.value("time").toString().toHtmlEscaped(),
             op.value("state").toString().toHtmlEscaped());
    if (!compact)
        html += "<table width='100%' cellspacing='4'><thead><tr><th align='left'>Producto</th>"
                "<th>Cant.</th><th>Precio</th><th align='right'>Importe</th></tr></thead>";
    qint64 total = 0;
    int count = 0;
    for (const auto &value : lines) {
        const auto line = value.toMap();
        const bool returned = !sale && line["id"]==op.value("line");
        if (sale ? !line["origin"].isNull() : !returned && line["id"]!=op.value("replacement")) continue;
        const int qty = returned ? -op.value("qty").toInt() : line["qty"].toInt();
        const qint64 price = line["price"].toLongLong();
        const auto name = line["name"].toString().toHtmlEscaped();
        total += qty*price;
        ++count;
        html += (compact ? QString("<p>%1<br>%2 × %3 = <b>%4</b></p>")
                         : QString("<tr><td>%1</td><td align='center'>%2</td><td align='center'>%3</td>"
                                   "<td align='right'>%4</td></tr>"))
                    .arg(name, QString::number(qty), money(price), money(qty*price));
    }
    if (!count || total!=op.value("total").toLongLong()) return "El detalle no coincide con la operación.";
    if (!compact) html += "</table>";
    html += QString("<hr><b>%1 COP: %2</b>").arg(sale ? "Total" : "Diferencia", money(total));
    if (sale && op.value("state")=="Finalizada") {
        const auto paid = op.value("paid").toLongLong();
        html += QString("<br>Efectivo: %1<br>Cambio: %2").arg(money(paid), money(paid-total));
    }

    QTextDocument document;
    document.documentLayout()->setPaintDevice(&printer);
    document.setDocumentMargin(0);
    document.setDefaultFont(QFont("Sans Serif", layout["fuente"].toInt()));
    document.setHtml(html);
    const int margin = layout["margen"].toInt();
    QPageSize size(paper=="A5" ? QPageSize::A5 : QPageSize::A4);
    if (const int width = paper.toInt()) {
        const double scale = printer.resolution()/25.4;
        document.setTextWidth((width-2*margin)*scale-2);
        const double height = std::clamp(std::ceil(document.size().height()/scale)+2*margin+5, 60., 1000.);
        size = QPageSize(QSizeF(width,height),QPageSize::Millimeter,format(),QPageSize::ExactMatch);
    }
    const QPageLayout page(size,QPageLayout::Portrait,QMarginsF(margin,margin,margin,margin),QPageLayout::Millimeter);
    if (!printer.setPageLayout(page)) return "La impresora no admite este formato.";
    document.setPageSize(printer.pageRect(QPrinter::DevicePixel).size());
    document.print(&printer);
    if (printer.printerState()==QPrinter::Error || printer.printerState()==QPrinter::Aborted)
        return "No se pudo imprimir el ticket.";
    return {};
}
