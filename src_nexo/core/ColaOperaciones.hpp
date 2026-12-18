/**
 * @file ColaOperaciones.hpp
 * @brief Único escritor autorizado hacia SQLite mediante cola secuencial en hilo dedicado (ADR-1).
 */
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

/**
 * @class ColaOperaciones
 * @brief Serializa todas las escrituras del sistema sobre un único archivo SQLite en modo WAL + FULL.
 */
class ColaOperaciones {
public:
    /**
     * @brief Callback invocado tras finalizar la transacción de un comando encolado.
     * @param exito `true` si la transacción confirmó (`COMMIT`), `false` en caso de error.
     * @param idOperacion ID generado para la operación confirmada.
     * @param error Mensaje descriptivo si `exito` es `false`.
     */
    using CallbackResultado = std::function<void(bool exito, const std::string& idOperacion, const std::string& error)>;

    /**
     * @brief Abre o crea la base de datos SQLite, configura seguridad y arranca el hilo trabajador.
     * @param dbPath Ruta absoluta o relativa del archivo único `nexo.db`.
     */
    explicit ColaOperaciones(const std::string& dbPath);

    /**
     * @brief Detiene ordenadamente el hilo trabajador, drena tareas pendientes y cierra SQLite.
     */
    ~ColaOperaciones();

    ColaOperaciones(const ColaOperaciones&) = delete;
    ColaOperaciones& operator=(const ColaOperaciones&) = delete;

    /**
     * @brief Encola un comando de escritura para su ejecución transaccional secuencial.
     * @param cmd Comando polimórfico a ejecutar.
     * @param cb Callback opcional de confirmación o error.
     */
    void encolar(ComandoOperacion cmd, CallbackResultado cb = nullptr);

    /**
     * @brief Bloquea hasta que la cola esté vacía y no exista ninguna tarea en ejecución.
     */
    void esperarVacio();

    /**
     * @brief Devuelve el manejador SQLite subyacente para consultas de solo lectura.
     * @return Puntero a la conexión `sqlite3`.
     */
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
