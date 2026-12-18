#include "ModuloVentas.hpp"
#include "persistence/sqlite3_api.hpp"

namespace nexo::core {

ModuloVentas::ModuloVentas(ColaOperaciones& cola) : cola_(cola) {}

std::vector<Producto> ModuloVentas::buscarProducto(const std::string& termino) const {
    std::vector<Producto> resultado;
    const char* sql =
        "SELECT id_tabla, id_producto, descripcion, marca, peso, precio "
        "FROM productos "
        "WHERE descripcion LIKE ? OR id_producto LIKE ? "
        "ORDER BY id_tabla ASC;";

    sqlite3_stmt* stmt = nullptr;
    if (sqlite3_prepare_v2(cola_.db(), sql, -1, &stmt, nullptr) != SQLITE_OK) {
        return resultado;
    }

    const std::string patron = "%" + termino + "%";
    sqlite3_bind_text(stmt, 1, patron.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt, 2, patron.c_str(), -1, SQLITE_TRANSIENT);

    while (sqlite3_step(stmt) == SQLITE_ROW) {
        Producto p;
        p.idTabla = sqlite3_column_int(stmt, 0);
        if (sqlite3_column_type(stmt, 1) != SQLITE_NULL) {
            const auto* idProdText = sqlite3_column_text(stmt, 1);
            if (idProdText) {
                p.idProducto = reinterpret_cast<const char*>(idProdText);
            }
        }
        const auto* descText = sqlite3_column_text(stmt, 2);
        const auto* marcaText = sqlite3_column_text(stmt, 3);
        p.descripcion = descText ? reinterpret_cast<const char*>(descText) : "";
        p.marca = marcaText ? reinterpret_cast<const char*>(marcaText) : "";
        p.peso = sqlite3_column_double(stmt, 4);
        p.precio = sqlite3_column_double(stmt, 5);
        resultado.push_back(std::move(p));
    }

    sqlite3_finalize(stmt);
    return resultado;
}

std::vector<VentaResumen> ModuloVentas::listarVentas() const {
    std::vector<VentaResumen> ventas;
    const char* sql = "SELECT id_operacion, fecha, hora FROM ventas ORDER BY rowid DESC;";
    sqlite3_stmt* stmt = nullptr;
    if (sqlite3_prepare_v2(cola_.db(), sql, -1, &stmt, nullptr) != SQLITE_OK) {
        return ventas;
    }

    while (sqlite3_step(stmt) == SQLITE_ROW) {
        VentaResumen v;
        const auto* idTxt = sqlite3_column_text(stmt, 0);
        const auto* fechaTxt = sqlite3_column_text(stmt, 1);
        const auto* horaTxt = sqlite3_column_text(stmt, 2);
        v.idOperacion = idTxt ? reinterpret_cast<const char*>(idTxt) : "";
        v.fecha = fechaTxt ? reinterpret_cast<const char*>(fechaTxt) : "";
        v.hora = horaTxt ? reinterpret_cast<const char*>(horaTxt) : "";

        sqlite3_stmt* itemStmt = nullptr;
        const char* itemSql =
            "SELECT vi.id_tabla_producto, COALESCE(p.descripcion, 'Producto'), vi.cantidad, vi.precio_unitario "
            "FROM venta_items vi "
            "LEFT JOIN productos p ON p.id_tabla = vi.id_tabla_producto "
            "WHERE vi.id_operacion = ? ORDER BY vi.id ASC;";
        if (sqlite3_prepare_v2(cola_.db(), itemSql, -1, &itemStmt, nullptr) == SQLITE_OK) {
            sqlite3_bind_text(itemStmt, 1, v.idOperacion.c_str(), -1, SQLITE_TRANSIENT);
            while (sqlite3_step(itemStmt) == SQLITE_ROW) {
                DetalleItemDocumento d;
                d.idTablaProducto = sqlite3_column_int(itemStmt, 0);
                const auto* descTxt = sqlite3_column_text(itemStmt, 1);
                d.descripcion = descTxt ? reinterpret_cast<const char*>(descTxt) : "Producto";
                d.cantidad = sqlite3_column_double(itemStmt, 2);
                d.precioUnitario = sqlite3_column_double(itemStmt, 3);
                v.total += d.cantidad * d.precioUnitario;
                v.items.push_back(std::move(d));
            }
            sqlite3_finalize(itemStmt);
        }
        ventas.push_back(std::move(v));
    }
    sqlite3_finalize(stmt);
    return ventas;
}

std::optional<DocumentoImprimible> ModuloVentas::obtenerDocumentoParaImpresion(const std::string& idOperacion) const {
    if (idOperacion.empty()) return std::nullopt;

    auto colStr = [](sqlite3_stmt* s, int col) -> std::string {
        if (sqlite3_column_type(s, col) == SQLITE_NULL) return "";
        const auto* txt = sqlite3_column_text(s, col);
        return txt ? reinterpret_cast<const char*>(txt) : "";
    };

    auto cargarItems = [&](const char* sql, const std::string& idOp, DocumentoImprimible& doc) {
        sqlite3_stmt* itemStmt = nullptr;
        if (sqlite3_prepare_v2(cola_.db(), sql, -1, &itemStmt, nullptr) != SQLITE_OK) return;
        sqlite3_bind_text(itemStmt, 1, idOp.c_str(), -1, SQLITE_TRANSIENT);
        double suma = 0.0;
        while (sqlite3_step(itemStmt) == SQLITE_ROW) {
            DetalleItemDocumento d;
            d.idTablaProducto = sqlite3_column_int(itemStmt, 0);
            d.descripcion = colStr(itemStmt, 1);
            d.cantidad = sqlite3_column_double(itemStmt, 2);
            d.precioUnitario = sqlite3_column_double(itemStmt, 3);
            suma += d.cantidad * d.precioUnitario;
            doc.items.push_back(std::move(d));
        }
        sqlite3_finalize(itemStmt);
        if (doc.total <= 0.0) doc.total = suma;
    };

    // 1. Buscar en facturas
    {
        sqlite3_stmt* stmt = nullptr;
        const char* sql =
            "SELECT id_operacion, id_venta_origen, cliente_nombre, cliente_documento, cliente_contacto, notas, estilo, total, estado, fecha, hora "
            "FROM facturas WHERE id_operacion = ?;";
        if (sqlite3_prepare_v2(cola_.db(), sql, -1, &stmt, nullptr) == SQLITE_OK) {
            sqlite3_bind_text(stmt, 1, idOperacion.c_str(), -1, SQLITE_TRANSIENT);
            if (sqlite3_step(stmt) == SQLITE_ROW) {
                DocumentoImprimible doc;
                doc.idOperacion = colStr(stmt, 0);
                doc.tipo = "Factura";
                doc.idOrigen = colStr(stmt, 1);
                doc.clienteNombre = colStr(stmt, 2);
                doc.clienteDocumento = colStr(stmt, 3);
                doc.clienteContacto = colStr(stmt, 4);
                doc.notas = colStr(stmt, 5);
                doc.estilo = colStr(stmt, 6);
                doc.total = sqlite3_column_double(stmt, 7);
                doc.estado = colStr(stmt, 8);
                doc.fecha = colStr(stmt, 9);
                doc.hora = colStr(stmt, 10);
                sqlite3_finalize(stmt);
                cargarItems(
                    "SELECT fi.id_tabla_producto, COALESCE(p.descripcion, 'Producto'), fi.cantidad, fi.precio_unitario "
                    "FROM factura_items fi LEFT JOIN productos p ON p.id_tabla = fi.id_tabla_producto "
                    "WHERE fi.id_operacion = ? ORDER BY fi.id ASC;",
                    idOperacion, doc);
                return doc;
            }
            sqlite3_finalize(stmt);
        }
    }

    // 2. Buscar en ventas
    {
        sqlite3_stmt* stmt = nullptr;
        if (sqlite3_prepare_v2(cola_.db(), "SELECT id_operacion, fecha, hora FROM ventas WHERE id_operacion = ?;", -1, &stmt, nullptr) == SQLITE_OK) {
            sqlite3_bind_text(stmt, 1, idOperacion.c_str(), -1, SQLITE_TRANSIENT);
            if (sqlite3_step(stmt) == SQLITE_ROW) {
                DocumentoImprimible doc;
                doc.idOperacion = colStr(stmt, 0);
                doc.tipo = "Venta";
                doc.fecha = colStr(stmt, 1);
                doc.hora = colStr(stmt, 2);
                sqlite3_finalize(stmt);
                cargarItems(
                    "SELECT vi.id_tabla_producto, COALESCE(p.descripcion, 'Producto'), vi.cantidad, vi.precio_unitario "
                    "FROM venta_items vi LEFT JOIN productos p ON p.id_tabla = vi.id_tabla_producto "
                    "WHERE vi.id_operacion = ? ORDER BY vi.id ASC;",
                    idOperacion, doc);
                return doc;
            }
            sqlite3_finalize(stmt);
        }
    }

    // 3. Buscar en devoluciones
    {
        sqlite3_stmt* stmt = nullptr;
        if (sqlite3_prepare_v2(cola_.db(), "SELECT id_operacion, id_venta_origen, fecha, hora FROM devoluciones WHERE id_operacion = ?;", -1, &stmt, nullptr) == SQLITE_OK) {
            sqlite3_bind_text(stmt, 1, idOperacion.c_str(), -1, SQLITE_TRANSIENT);
            if (sqlite3_step(stmt) == SQLITE_ROW) {
                DocumentoImprimible doc;
                doc.idOperacion = colStr(stmt, 0);
                doc.tipo = "Devolucion";
                doc.idOrigen = colStr(stmt, 1);
                doc.fecha = colStr(stmt, 2);
                doc.hora = colStr(stmt, 3);
                sqlite3_finalize(stmt);
                cargarItems(
                    "SELECT di.id_tabla_producto, COALESCE(p.descripcion, 'Producto'), di.cantidad, di.precio_unitario "
                    "FROM devolucion_items di LEFT JOIN productos p ON p.id_tabla = di.id_tabla_producto "
                    "WHERE di.id_operacion = ? ORDER BY di.id ASC;",
                    idOperacion, doc);
                return doc;
            }
            sqlite3_finalize(stmt);
        }
    }

    // 4. Respaldo desde registro_operaciones (consultas, ingresos, actualizaciones, anulaciones)
    {
        sqlite3_stmt* stmt = nullptr;
        if (sqlite3_prepare_v2(cola_.db(), "SELECT id_operacion, tipo, fecha, hora FROM registro_operaciones WHERE id_operacion = ?;", -1, &stmt, nullptr) == SQLITE_OK) {
            sqlite3_bind_text(stmt, 1, idOperacion.c_str(), -1, SQLITE_TRANSIENT);
            if (sqlite3_step(stmt) == SQLITE_ROW) {
                DocumentoImprimible doc;
                doc.idOperacion = colStr(stmt, 0);
                doc.tipo = colStr(stmt, 1);
                doc.fecha = colStr(stmt, 2);
                doc.hora = colStr(stmt, 3);
                sqlite3_finalize(stmt);
                return doc;
            }
            sqlite3_finalize(stmt);
        }
    }

    return std::nullopt;
}

void ModuloVentas::registrarVenta(const std::vector<ItemOperacion>& items, ColaOperaciones::CallbackResultado cb) {
    OperacionVenta op;
    op.base.tipo = TipoOperacion::Venta;
    op.items = items;
    cola_.encolar(ComandoOperacion{std::move(op)}, std::move(cb));
}

void ModuloVentas::registrarDevolucion(const std::string& idVenta, const std::vector<ItemOperacion>& items, ColaOperaciones::CallbackResultado cb) {
    OperacionDevolucion op;
    op.base.tipo = TipoOperacion::Devolucion;
    op.idVentaOrigen = idVenta;
    op.items = items;
    cola_.encolar(ComandoOperacion{std::move(op)}, std::move(cb));
}

void ModuloVentas::registrarConsulta(const std::string& termino, ColaOperaciones::CallbackResultado cb) {
    OperacionConsulta op;
    op.base.tipo = TipoOperacion::Consulta;
    op.termino = termino;
    cola_.encolar(ComandoOperacion{std::move(op)}, std::move(cb));
}

} // namespace nexo::core
