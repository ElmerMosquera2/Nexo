#include "ModuloInventario.hpp"
#include "persistence/sqlite3_api.hpp"

namespace nexo::core {

ModuloInventario::ModuloInventario(ColaOperaciones& cola) : cola_(cola) {}

std::vector<Producto> ModuloInventario::listarProductos() const {
    std::vector<Producto> resultado;
    const char* sql =
        "SELECT id_tabla, id_producto, descripcion, marca, peso, precio "
        "FROM productos ORDER BY id_tabla ASC;";

    sqlite3_stmt* stmt = nullptr;
    if (sqlite3_prepare_v2(cola_.db(), sql, -1, &stmt, nullptr) != SQLITE_OK) {
        return resultado;
    }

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

void ModuloInventario::ingresarProducto(const Producto& producto, ColaOperaciones::CallbackResultado cb) {
    OperacionIngreso op;
    op.base.tipo = TipoOperacion::Ingreso;
    op.producto = producto;
    cola_.encolar(ComandoOperacion{std::move(op)}, std::move(cb));
}

void ModuloInventario::actualizarProducto(const Producto& producto, ColaOperaciones::CallbackResultado cb) {
    OperacionActualizacion op;
    op.base.tipo = TipoOperacion::Actualizacion;
    op.producto = producto;
    cola_.encolar(ComandoOperacion{std::move(op)}, std::move(cb));
}

} // namespace nexo::core
