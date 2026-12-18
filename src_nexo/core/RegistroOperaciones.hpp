#pragma once

#include "entities/TiposOperacion.hpp"
#include <string>
#include <vector>

struct sqlite3;

namespace nexo::core {

class RegistroOperaciones {
public:
    explicit RegistroOperaciones(sqlite3* db);

    std::string generarId(TipoOperacion tipo);
    std::vector<OperacionBase> listarHistorial() const;

    static std::string tipoToString(TipoOperacion tipo);
    static TipoOperacion stringToTipo(const std::string& str);
    static std::string prefijoParaTipo(TipoOperacion tipo);

private:
    sqlite3* db_;
};

} // namespace nexo::core
