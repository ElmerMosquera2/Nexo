#include "RegistroOperaciones.hpp"
#include "persistence/sqlite3_api.hpp"

#include <stdexcept>

namespace nexo::core {

RegistroOperaciones::RegistroOperaciones(sqlite3* db) : db_(db) {}

std::string RegistroOperaciones::tipoToString(TipoOperacion tipo) {
    switch (tipo) {
        case TipoOperacion::Venta: return "Venta";
        case TipoOperacion::Devolucion: return "Devolucion";
        case TipoOperacion::Consulta: return "Consulta";
        case TipoOperacion::Ingreso: return "Ingreso";
        case TipoOperacion::Actualizacion: return "Actualizacion";
        case TipoOperacion::Factura: return "Factura";
        case TipoOperacion::Anulacion: return "Anulacion";
    }
    return "Venta";
}

TipoOperacion RegistroOperaciones::stringToTipo(const std::string& str) {
    if (str == "Venta") return TipoOperacion::Venta;
    if (str == "Devolucion") return TipoOperacion::Devolucion;
    if (str == "Consulta") return TipoOperacion::Consulta;
    if (str == "Ingreso") return TipoOperacion::Ingreso;
    if (str == "Actualizacion") return TipoOperacion::Actualizacion;
    if (str == "Factura") return TipoOperacion::Factura;
    if (str == "Anulacion") return TipoOperacion::Anulacion;
    return TipoOperacion::Venta;
}

std::string RegistroOperaciones::prefijoParaTipo(TipoOperacion tipo) {
    switch (tipo) {
        case TipoOperacion::Venta: return "VENTA";
        case TipoOperacion::Devolucion: return "DEVOLUCION";
        case TipoOperacion::Consulta: return "CONSULTA";
        case TipoOperacion::Ingreso: return "INGRESO";
        case TipoOperacion::Actualizacion: return "ACTUALIZACION";
        case TipoOperacion::Factura: return "FACTURA";
        case TipoOperacion::Anulacion: return "ANULACION";
    }
    return "VENTA";
}

std::string RegistroOperaciones::generarId(TipoOperacion tipo) {
    const std::string tipoStr = tipoToString(tipo);
    const std::string prefijo = prefijoParaTipo(tipo);

    const char* upsertSql =
        "INSERT INTO secuencias_operacion (tipo, ultimo_numero) VALUES (?, 1) "
        "ON CONFLICT(tipo) DO UPDATE SET ultimo_numero = ultimo_numero + 1 "
        "RETURNING ultimo_numero;";

    sqlite3_stmt* stmt = nullptr;
    if (sqlite3_prepare_v2(db_, upsertSql, -1, &stmt, nullptr) != SQLITE_OK) {
        throw std::runtime_error(sqlite3_errmsg(db_));
    }

    sqlite3_bind_text(stmt, 1, tipoStr.c_str(), -1, SQLITE_TRANSIENT);

    int numero = 0;
    if (sqlite3_step(stmt) == SQLITE_ROW) {
        numero = sqlite3_column_int(stmt, 0);
    } else {
        sqlite3_finalize(stmt);
        throw std::runtime_error(sqlite3_errmsg(db_));
    }
    sqlite3_finalize(stmt);

    return prefijo + "-" + std::to_string(numero);
}

std::vector<OperacionBase> RegistroOperaciones::listarHistorial() const {
    std::vector<OperacionBase> resultado;
    const char* sql = "SELECT id_operacion, tipo, fecha, hora FROM registro_operaciones ORDER BY rowid DESC;";

    sqlite3_stmt* stmt = nullptr;
    if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) != SQLITE_OK) {
        return resultado;
    }

    while (sqlite3_step(stmt) == SQLITE_ROW) {
        OperacionBase op;
        const auto* idText = sqlite3_column_text(stmt, 0);
        const auto* tipoText = sqlite3_column_text(stmt, 1);
        const auto* fechaText = sqlite3_column_text(stmt, 2);
        const auto* horaText = sqlite3_column_text(stmt, 3);

        op.idOperacion = idText ? reinterpret_cast<const char*>(idText) : "";
        op.tipo = tipoText ? stringToTipo(reinterpret_cast<const char*>(tipoText)) : TipoOperacion::Venta;
        op.fecha = fechaText ? reinterpret_cast<const char*>(fechaText) : "";
        op.hora = horaText ? reinterpret_cast<const char*>(horaText) : "";
        resultado.push_back(std::move(op));
    }
    sqlite3_finalize(stmt);
    return resultado;
}

} // namespace nexo::core
