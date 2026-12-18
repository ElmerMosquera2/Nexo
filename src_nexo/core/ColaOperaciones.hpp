#pragma once

#include "entities/TiposOperacion.hpp"
#include "RegistroOperaciones.hpp"

#include <condition_variable>
#include <deque>
#include <functional>
#include <mutex>
#include <string>
#include <thread>

struct sqlite3;

namespace nexo::core {

class ColaOperaciones {
public:
    using CallbackResultado = std::function<void(bool exito, const std::string& idOperacion, const std::string& error)>;

    explicit ColaOperaciones(const std::string& dbPath);
    ~ColaOperaciones();

    ColaOperaciones(const ColaOperaciones&) = delete;
    ColaOperaciones& operator=(const ColaOperaciones&) = delete;

    void encolar(ComandoOperacion cmd, CallbackResultado cb = nullptr);
    void esperarVacio();

    sqlite3* db() const { return db_; }

private:
    struct Tarea {
        ComandoOperacion cmd;
        CallbackResultado cb;
    };

    void inicializarDb(const std::string& dbPath);
    void crearEsquema();
    void bucleTrabajador();
    std::string procesarComando(const ComandoOperacion& cmd);

    void ejecutarSql(const char* sql);
    std::string fechaActual() const;
    std::string horaActual() const;

    sqlite3* db_ = nullptr;
    std::deque<Tarea> cola_;
    std::mutex mutex_;
    std::condition_variable cv_;
    std::condition_variable cvVacio_;
    bool detener_ = false;
    bool procesando_ = false;
    std::thread trabajador_;
};

} // namespace nexo::core
