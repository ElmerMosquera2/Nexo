#include "ImpresionController.hpp"

#include <QDir>
#include <QFileInfo>
#include <QMarginsF>
#include <QPageLayout>
#include <QPrinter>
#include <QPrinterInfo>
#include <QTextDocument>
#include <cmath>

namespace nexo::bridge {

ImpresionController::ImpresionController(
    nexo::core::ModuloVentas& moduloVentas,
    ConfiguracionController& configuracion,
    const QString& directorioRespaldoPdf,
    bool forzarPdf,
    QObject* parent)
    : QObject(parent)
    , moduloVentas_(moduloVentas)
    , configuracion_(configuracion)
    , directorioRespaldoPdf_(directorioRespaldoPdf)
    , forzarPdf_(forzarPdf) {}

QString ImpresionController::impresoraPredeterminada() const {
    if (forzarPdf_) {
        return QStringLiteral("PDF local (") + directorioRespaldoPdf_ + QStringLiteral(")");
    }
    const QPrinterInfo def = QPrinterInfo::defaultPrinter();
    if (!def.isNull() && !def.printerName().isEmpty()) {
        return def.printerName();
    }
    return QStringLiteral("Impresora del sistema (respaldo PDF)");
}

QString ImpresionController::formatoCOP(double valor) {
    const long long n = static_cast<long long>(std::llround(valor));
    const bool negativo = n < 0;
    QString digits = QString::number(std::llabs(n));
    QString res;
    int count = 0;
    for (int i = digits.size() - 1; i >= 0; --i) {
        if (count > 0 && count % 3 == 0) {
            res.prepend(QLatin1Char('.'));
        }
        res.prepend(digits.at(i));
        ++count;
    }
    return (negativo ? QStringLiteral("-$") : QStringLiteral("$")) + res;
}

QVariantMap ImpresionController::resumenParaImpresion(const QString& idOperacion) const {
    QVariantMap res;
    const auto docOpt = moduloVentas_.obtenerDocumentoParaImpresion(idOperacion.trimmed().toStdString());
    if (!docOpt.has_value()) {
        res.insert(QStringLiteral("encontrado"), false);
        res.insert(QStringLiteral("idOperacion"), idOperacion);
        return res;
    }

    const auto& doc = *docOpt;
    res.insert(QStringLiteral("encontrado"), true);
    res.insert(QStringLiteral("idOperacion"), QString::fromStdString(doc.idOperacion));
    res.insert(QStringLiteral("tipo"), QString::fromStdString(doc.tipo));
    res.insert(QStringLiteral("fecha"), QString::fromStdString(doc.fecha));
    res.insert(QStringLiteral("hora"), QString::fromStdString(doc.hora));
    res.insert(QStringLiteral("idOrigen"), QString::fromStdString(doc.idOrigen));
    res.insert(QStringLiteral("clienteNombre"), QString::fromStdString(doc.clienteNombre));
    res.insert(QStringLiteral("estado"), QString::fromStdString(doc.estado));
    res.insert(QStringLiteral("total"), doc.total);
    res.insert(QStringLiteral("cantidadItems"), static_cast<int>(doc.items.size()));
    res.insert(QStringLiteral("impresora"), impresoraPredeterminada());
    return res;
}

// Estilo de Ticket Universal: compacto, alto contraste blanco/negro, adaptable a rollo térmico 80 mm y hoja estándar.
// No incluye comandos propietarios; delega el renderizado al spooler del sistema operativo.
QString ImpresionController::construirHtml(const nexo::core::DocumentoImprimible& doc, const QVariantMap& extras) const {
    const QString comercio = configuracion_.nombreComercio().isEmpty()
                                 ? QStringLiteral("NEXO")
                                 : configuracion_.nombreComercio().toHtmlEscaped();

    QString tituloDoc = QStringLiteral("COMPROBANTE");
    if (doc.tipo == "Factura") tituloDoc = QStringLiteral("FACTURA");
    else if (doc.tipo == "Venta") tituloDoc = QStringLiteral("TICKET DE VENTA");
    else if (doc.tipo == "Devolucion") tituloDoc = QStringLiteral("DEVOLUCIÓN");

    QString html;
    html += QStringLiteral(
        "<html><head><meta charset='utf-8'><style>"
        "body { font-family: monospace, sans-serif; font-size: 9pt; color: #000; margin: 0; padding: 0; }"
        ".center { text-align: center; }"
        ".brand { font-size: 11.5pt; font-weight: bold; margin-bottom: 2px; }"
        ".small { font-size: 8.5pt; }"
        ".sep { border-top: 1px dashed #000; margin: 6px 0; }"
        ".title { font-size: 10pt; font-weight: bold; text-align: center; margin: 4px 0; }"
        "table { width: 100%; border-collapse: collapse; }"
        "th, td { padding: 2px 0; font-size: 8.5pt; vertical-align: top; }"
        "th { border-bottom: 1px solid #000; text-align: left; }"
        ".num { text-align: right; white-space: nowrap; }"
        ".total-row { font-size: 11pt; font-weight: bold; margin-top: 4px; }"
        ".foot { text-align: center; font-size: 8pt; margin-top: 8px; }"
        "</style></head><body>");

    // Encabezado del comercio (centrado, universal para 80 mm)
    html += QStringLiteral("<div class='center brand'>") + comercio + QStringLiteral("</div>");
    if (!configuracion_.nitComercio().isEmpty()) {
        html += QStringLiteral("<div class='center small'>NIT: ") + configuracion_.nitComercio().toHtmlEscaped() + QStringLiteral("</div>");
    }
    if (!configuracion_.direccionComercio().isEmpty()) {
        html += QStringLiteral("<div class='center small'>") + configuracion_.direccionComercio().toHtmlEscaped() + QStringLiteral("</div>");
    }
    if (!configuracion_.telefonoComercio().isEmpty()) {
        html += QStringLiteral("<div class='center small'>Tel: ") + configuracion_.telefonoComercio().toHtmlEscaped() + QStringLiteral("</div>");
    }

    html += QStringLiteral("<div class='sep'></div>");
    html += QStringLiteral("<div class='title'>") + tituloDoc + QStringLiteral(" · ")
            + QString::fromStdString(doc.idOperacion).toHtmlEscaped() + QStringLiteral("</div>");
    html += QStringLiteral("<div class='center small'>")
            + QString::fromStdString(doc.fecha).toHtmlEscaped() + QStringLiteral("  ")
            + QString::fromStdString(doc.hora).toHtmlEscaped() + QStringLiteral("</div>");

    if (!doc.idOrigen.empty()) {
        html += QStringLiteral("<div class='center small'>Ref: ") + QString::fromStdString(doc.idOrigen).toHtmlEscaped() + QStringLiteral("</div>");
    }
    if (doc.estado == "Anulada") {
        html += QStringLiteral("<div class='title'>*** ANULADA ***</div>");
    }

    if (!doc.clienteNombre.empty() || !doc.clienteDocumento.empty() || !doc.clienteContacto.empty()) {
        html += QStringLiteral("<div class='sep'></div>");
        html += QStringLiteral("<div class='small'><b>Cliente:</b> ")
                + QString::fromStdString(doc.clienteNombre).toHtmlEscaped() + QStringLiteral("</div>");
        if (!doc.clienteDocumento.empty()) {
            html += QStringLiteral("<div class='small'><b>Doc/NIT:</b> ")
                    + QString::fromStdString(doc.clienteDocumento).toHtmlEscaped() + QStringLiteral("</div>");
        }
        if (!doc.clienteContacto.empty()) {
            html += QStringLiteral("<div class='small'><b>Contacto:</b> ")
                    + QString::fromStdString(doc.clienteContacto).toHtmlEscaped() + QStringLiteral("</div>");
        }
        if (!doc.notas.empty()) {
            html += QStringLiteral("<div class='small'><b>Nota:</b> ")
                    + QString::fromStdString(doc.notas).toHtmlEscaped() + QStringLiteral("</div>");
        }
    }

    if (!doc.items.empty()) {
        html += QStringLiteral("<div class='sep'></div>");
        html += QStringLiteral("<table><thead><tr><th>Desc.</th><th class='num'>Subt.</th></tr></thead><tbody>");
        for (const auto& item : doc.items) {
            const double sub = item.cantidad * item.precioUnitario;
            html += QStringLiteral("<tr><td>")
                    + QString::number(item.cantidad) + QStringLiteral("x ")
                    + QString::fromStdString(item.descripcion).toHtmlEscaped()
                    + QStringLiteral("<br/><span class='small'>") + formatoCOP(item.precioUnitario) + QStringLiteral(" c/u</span>")
                    + QStringLiteral("</td><td class='num'>")
                    + formatoCOP(sub)
                    + QStringLiteral("</td></tr>");
        }
        html += QStringLiteral("</tbody></table>");
    }

    if (doc.total > 0.0 || !doc.items.empty()) {
        html += QStringLiteral("<div class='sep'></div>");
        html += QStringLiteral("<table><tr class='total-row'><td>TOTAL</td><td class='num'>")
                + formatoCOP(doc.total) + QStringLiteral("</td></tr>");
        if (extras.contains(QStringLiteral("montoRecibido"))) {
            const double recibido = extras.value(QStringLiteral("montoRecibido")).toDouble();
            const double devuelta = extras.value(QStringLiteral("devuelta")).toDouble();
            html += QStringLiteral("<tr><td>Recibido</td><td class='num'>") + formatoCOP(recibido) + QStringLiteral("</td></tr>");
            html += QStringLiteral("<tr><td>Devuelta</td><td class='num'>") + formatoCOP(devuelta) + QStringLiteral("</td></tr>");
        }
        html += QStringLiteral("</table>");
    }

    html += QStringLiteral("<div class='sep'></div>");
    const QString pie = configuracion_.pieFactura().isEmpty()
                            ? QStringLiteral("Gracias por su compra")
                            : configuracion_.pieFactura().toHtmlEscaped();
    html += QStringLiteral("<div class='foot'>") + pie + QStringLiteral("</div></body></html>");
    return html;
}

bool ImpresionController::imprimirOperacion(const QString& idOperacion, const QVariantMap& extras) {
    const QString idLimpio = idOperacion.trimmed();
    if (idLimpio.isEmpty()) {
        emit errorImpresion(QStringLiteral("No se indicó un ID de operación para imprimir."));
        return false;
    }

    const auto docOpt = moduloVentas_.obtenerDocumentoParaImpresion(idLimpio.toStdString());
    if (!docOpt.has_value()) {
        emit errorImpresion(QStringLiteral("No se encontró la operación ") + idLimpio + QStringLiteral(" para imprimir."));
        return false;
    }

    QTextDocument documento;
    documento.setHtml(construirHtml(*docOpt, extras));

    const QPrinterInfo defaultPrinter = forzarPdf_ ? QPrinterInfo() : QPrinterInfo::defaultPrinter();
    if (!defaultPrinter.isNull() && !defaultPrinter.printerName().isEmpty()) {
        QPrinter printer(defaultPrinter, QPrinter::HighResolution);
        printer.setDocName(QStringLiteral("Nexo-") + idLimpio);
        printer.setPageMargins(QMarginsF(2.0, 2.0, 2.0, 2.0), QPageLayout::Millimeter);
        documento.setPageSize(printer.pageRect(QPrinter::Point).size());
        documento.print(&printer);
        emit impresionConfirmada(
            QStringLiteral("Impreso ") + idLimpio + QStringLiteral(" en ") + defaultPrinter.printerName());
        return true;
    }

    // Respaldo universal a PDF (80 mm de ancho de ticket) cuando el SO no tiene impresora predeterminada
    QDir().mkpath(directorioRespaldoPdf_);
    const QString rutaPdf = QDir(directorioRespaldoPdf_).filePath(idLimpio + QStringLiteral(".pdf"));
    QPrinter pdfPrinter(QPrinter::HighResolution);
    pdfPrinter.setOutputFormat(QPrinter::PdfFormat);
    pdfPrinter.setOutputFileName(rutaPdf);
    pdfPrinter.setDocName(QStringLiteral("Nexo-") + idLimpio);
    pdfPrinter.setPageSize(QPageSize(QSizeF(80.0, 200.0), QPageSize::Millimeter, QStringLiteral("Ticket80mm")));
    pdfPrinter.setPageMargins(QMarginsF(3.0, 3.0, 3.0, 3.0), QPageLayout::Millimeter);
    documento.setPageSize(pdfPrinter.pageRect(QPrinter::Point).size());
    documento.print(&pdfPrinter);

    if (!QFileInfo::exists(rutaPdf) || QFileInfo(rutaPdf).size() <= 0) {
        emit errorImpresion(QStringLiteral("No se pudo generar el comprobante imprimible de ") + idLimpio + QStringLiteral("."));
        return false;
    }

    emit impresionConfirmada(
        QStringLiteral("Ticket ") + idLimpio + QStringLiteral(" generado en PDF (80 mm): ") + rutaPdf);
    return true;
}

} // namespace nexo::bridge
