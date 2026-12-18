#include "ModuloFacturacion.hpp"
#include "persistence/sqlite3_api.hpp"

namespace nexo::core {

ModuloFacturacion::ModuloFacturacion(ColaOperaciones& cola) : cola_(cola) {}

std::vector<FacturaResumen> ModuloFacturacion::listarFacturas() const {
    std::vector<FacturaResumen> resultado;
    const char* sql =
        "SELECT id_operacion, id_venta_origen, cliente_nombre, cliente_documento, cliente_contacto, notas, estilo, total, estado, fecha, hora "
        "FROM facturas ORDER BY rowid DESC;";

    sqlite3_stmt* stmt = nullptr;
    if (sqlite3_prepare_v2(cola_.db(), sql, -1, &stmt, nullptr) != SQLITE_OK) {
        return resultado;
    }

    while (sqlite3_step(stmt) == SQLITE_ROW) {
        FacturaResumen f;
        auto colStr = [&](int col) -> std::string {
            if (sqlite3_column_type(stmt, col) == SQLITE_NULL) return "";
            const auto* txt = sqlite3_column_text(stmt, col);
            return txt ? reinterpret_cast<const char*>(txt) : "";
        };

        f.idOperacion = colStr(0);
        f.idVentaOrigen = colStr(1);
        f.clienteNombre = colStr(2);
        f.clienteDocumento = colStr(3);
        f.clienteContacto = colStr(4);
        f.notas = colStr(5);
        f.estilo = colStr(6);
        f.total = sqlite3_column_double(stmt, 7);
        f.estado = colStr(8);
        f.fecha = colStr(9);
        f.hora = colStr(10);
        resultado.push_back(std::move(f));
    }

    sqlite3_finalize(stmt);
    return resultado;
}

void ModuloFacturacion::emitirFactura(
    const std::string& idVentaOrigen,
    const std::string& clienteNombre,
    const std::string& clienteDocumento,
    const std::string& clienteContacto,
    const std::string& notas,
    const std::string& estilo,
    const std::vector<ItemOperacion>& items,
    ColaOperaciones::CallbackResultado cb) {
    OperacionFactura op;
    op.base.tipo = TipoOperacion::Factura;
    op.idVentaOrigen = idVentaOrigen;
    op.clienteNombre = clienteNombre;
    op.clienteDocumento = clienteDocumento;
    op.clienteContacto = clienteContacto;
    op.notas = notas;
    op.estilo = estilo;
    op.items = items;
    cola_.encolar(ComandoOperacion{std::move(op)}, std::move(cb));
}

void ModuloFacturacion::completarDatosFactura(
    const std::string& idFactura,
    const std::string& clienteNombre,
    const std::string& clienteDocumento,
    const std::string& clienteContacto,
    const std::string& notas,
    const std::string& estilo,
    ColaOperaciones::CallbackResultado cb) {
    OperacionCompletarFactura op;
    op.base.tipo = TipoOperacion::Factura;
    op.idFactura = idFactura;
    op.clienteNombre = clienteNombre;
    op.clienteDocumento = clienteDocumento;
    op.clienteContacto = clienteContacto;
    op.notas = notas;
    op.estilo = estilo;
    cola_.encolar(ComandoOperacion{std::move(op)}, std::move(cb));
}

void ModuloFacturacion::anularFactura(
    const std::string& idFacturaOrigen,
    const std::string& motivo,
    ColaOperaciones::CallbackResultado cb) {
    OperacionAnulacion op;
    op.base.tipo = TipoOperacion::Anulacion;
    op.idFacturaOrigen = idFacturaOrigen;
    op.motivo = motivo;
    cola_.encolar(ComandoOperacion{std::move(op)}, std::move(cb));
}

} // namespace nexo::core
