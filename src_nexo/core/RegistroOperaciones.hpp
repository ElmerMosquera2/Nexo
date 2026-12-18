/**
 * @file RegistroOperaciones.hpp
 * @brief Generación de IDs autoincrementables con prefijo semántico y lectura del historial general.
 */
#pragma once

#include "entities/TiposOperacion.hpp"
#include <string>
#include <vector>

struct sqlite3;

namespace nexo::core {

/**
 * @class RegistroOperaciones
 * @brief Gestiona las secuencias de IDs y consulta la tabla `registro_operaciones` (dominio-1).
 */
class RegistroOperaciones {
public:
    /**
     * @brief Construye el servicio de registro sobre la conexión SQLite activa.
     * @param db Conexión SQLite administrada por `ColaOperaciones`.
     */
    explicit RegistroOperaciones(sqlite3* db);

    /**
     * @brief Genera el siguiente ID secuencial con prefijo semántico en español (ej. `VENTA-1`).
     * @param tipo Tipo de operación a numerar.
     * @return Identificador único generado.
     */
    std::string generarId(TipoOperacion tipo);

    /**
     * @brief Lista el registro general de operaciones en orden cronológico inverso.
     * @return Vector con ID, tipo, fecha y hora de cada operación confirmada.
     */
    std::vector<OperacionBase> listarHistorial() const;

    /**
     * @brief Convierte un valor de `TipoOperacion` a su representación textual.
     * @param tipo Tipo de operación.
     * @return Nombre textual del tipo.
     */
    static std::string tipoToString(TipoOperacion tipo);

    /**
     * @brief Convierte una cadena textual a su enumeración `TipoOperacion`.
     * @param str Nombre textual almacenado en base de datos.
     * @return Valor correspondiente de `TipoOperacion`.
     */
    static TipoOperacion stringToTipo(const std::string& str);

    /**
     * @brief Obtiene el prefijo semántico en mayúsculas para construir IDs de operación.
     * @param tipo Tipo de operación.
     * @return Prefijo semántico de una palabra (ej. `VENTA`, `FACTURA`).
     */
    static std::string prefijoParaTipo(TipoOperacion tipo);

private:
    sqlite3* db_;
};

} // namespace nexo::core
