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
