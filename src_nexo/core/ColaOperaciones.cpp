#include "ColaOperaciones.hpp"
#include "persistence/sqlite3_api.hpp"

#include <chrono>
#include <ctime>
#include <iomanip>
#include <sstream>
#include <stdexcept>

namespace nexo::core {

namespace {

template <class... Ts>
struct overloaded : Ts... { using Ts::operator()...; };
template <class... Ts>
overloaded(Ts...) -> overloaded<Ts...>;

void bindTextOrNull(sqlite3_stmt* stmt, int idx, const std::optional<std::string>& val) {
    if (val.has_value() && !val->empty()) {
        sqlite3_bind_text(stmt, idx, val->c_str(), -1, SQLITE_TRANSIENT);
    } else {
        sqlite3_bind_null(stmt, idx);
    }
}

} // namespace

ColaOperaciones::ColaOperaciones(const std::string& dbPath) {
    inicializarDb(dbPath);
    crearEsquema();
    trabajador_ = std::thread(&ColaOperaciones::bucleTrabajador, this);
}

ColaOperaciones::~ColaOperaciones() {
    {
        std::lock_guard<std::mutex> lock(mutex_);
        detener_ = true;
    }
    cv_.notify_all();
    if (trabajador_.joinable()) {
        trabajador_.join();
    }
    if (db_) {
        sqlite3_close(db_);
        db_ = nullptr;
    }
}

void ColaOperaciones::inicializarDb(const std::string& dbPath) {
    int rc = sqlite3_open_v2(
        dbPath.c_str(),
        &db_,
        SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE | SQLITE_OPEN_FULLMUTEX,
        nullptr
    );
    if (rc != SQLITE_OK) {
        std::string err = db_ ? sqlite3_errmsg(db_) : "Error desconocido al abrir SQLite";
        if (db_) {
            sqlite3_close(db_);
            db_ = nullptr;
        }
        throw std::runtime_error(err);
    }

    ejecutarSql("PRAGMA journal_mode = WAL;");
    ejecutarSql("PRAGMA synchronous = FULL;");
    ejecutarSql("PRAGMA foreign_keys = ON;");
}

void ColaOperaciones::crearEsquema() {
    const char* schemaSql = R"SQL(
        CREATE TABLE IF NOT EXISTS productos (
            id_tabla INTEGER PRIMARY KEY AUTOINCREMENT,
            id_producto TEXT,
            descripcion TEXT NOT NULL,
            marca TEXT NOT NULL,
            peso REAL NOT NULL,
            precio REAL NOT NULL
        );

        CREATE TABLE IF NOT EXISTS secuencias_operacion (
            tipo TEXT PRIMARY KEY,
            ultimo_numero INTEGER NOT NULL
        );

        CREATE TABLE IF NOT EXISTS registro_operaciones (
            id_operacion TEXT PRIMARY KEY,
            tipo TEXT NOT NULL,
            fecha TEXT NOT NULL,
            hora TEXT NOT NULL
        );

        CREATE TABLE IF NOT EXISTS ventas (
            id_operacion TEXT PRIMARY KEY,
            fecha TEXT NOT NULL,
            hora TEXT NOT NULL
        );

        CREATE TABLE IF NOT EXISTS venta_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            id_operacion TEXT NOT NULL,
            id_tabla_producto INTEGER NOT NULL,
            cantidad REAL NOT NULL,
            precio_unitario REAL NOT NULL,
            FOREIGN KEY(id_operacion) REFERENCES ventas(id_operacion),
            FOREIGN KEY(id_tabla_producto) REFERENCES productos(id_tabla)
        );

        CREATE TABLE IF NOT EXISTS devoluciones (
            id_operacion TEXT PRIMARY KEY,
            id_venta_origen TEXT NOT NULL,
            fecha TEXT NOT NULL,
            hora TEXT NOT NULL
        );

        CREATE TABLE IF NOT EXISTS devolucion_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            id_operacion TEXT NOT NULL,
            id_tabla_producto INTEGER NOT NULL,
            cantidad REAL NOT NULL,
            precio_unitario REAL NOT NULL,
            FOREIGN KEY(id_operacion) REFERENCES devoluciones(id_operacion),
            FOREIGN KEY(id_tabla_producto) REFERENCES productos(id_tabla)
        );

        CREATE TABLE IF NOT EXISTS consultas (
            id_operacion TEXT PRIMARY KEY,
            termino TEXT NOT NULL,
            fecha TEXT NOT NULL,
            hora TEXT NOT NULL
        );

        CREATE TABLE IF NOT EXISTS ingresos (
            id_operacion TEXT PRIMARY KEY,
            id_tabla_producto INTEGER NOT NULL,
            fecha TEXT NOT NULL,
            hora TEXT NOT NULL,
            FOREIGN KEY(id_tabla_producto) REFERENCES productos(id_tabla)
        );

        CREATE TABLE IF NOT EXISTS actualizaciones (
            id_operacion TEXT PRIMARY KEY,
            id_tabla_producto INTEGER NOT NULL,
            fecha TEXT NOT NULL,
            hora TEXT NOT NULL,
            FOREIGN KEY(id_tabla_producto) REFERENCES productos(id_tabla)
        );

        CREATE TABLE IF NOT EXISTS facturas (
            id_operacion TEXT PRIMARY KEY,
            id_venta_origen TEXT,
            cliente_nombre TEXT NOT NULL,
            cliente_documento TEXT,
            cliente_contacto TEXT,
            notas TEXT,
            estilo TEXT NOT NULL,
            total REAL NOT NULL,
            estado TEXT NOT NULL,
            fecha TEXT NOT NULL,
            hora TEXT NOT NULL
        );

        CREATE TABLE IF NOT EXISTS factura_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            id_operacion TEXT NOT NULL,
            id_tabla_producto INTEGER NOT NULL,
            cantidad REAL NOT NULL,
            precio_unitario REAL NOT NULL,
            FOREIGN KEY(id_operacion) REFERENCES facturas(id_operacion),
            FOREIGN KEY(id_tabla_producto) REFERENCES productos(id_tabla)
        );

        CREATE TABLE IF NOT EXISTS anulaciones (
            id_operacion TEXT PRIMARY KEY,
            id_factura_origen TEXT NOT NULL,
            motivo TEXT NOT NULL,
            fecha TEXT NOT NULL,
            hora TEXT NOT NULL,
            FOREIGN KEY(id_factura_origen) REFERENCES facturas(id_operacion)
        );
    )SQL";

    ejecutarSql(schemaSql);

    // Migración segura para bases existentes sin columnas adicionales de facturación
    sqlite3_exec(db_, "ALTER TABLE facturas ADD COLUMN cliente_contacto TEXT;", nullptr, nullptr, nullptr);
    sqlite3_exec(db_, "ALTER TABLE facturas ADD COLUMN notas TEXT;", nullptr, nullptr, nullptr);
}

void ColaOperaciones::ejecutarSql(const char* sql) {
    char* errmsg = nullptr;
    int rc = sqlite3_exec(db_, sql, nullptr, nullptr, &errmsg);
    if (rc != SQLITE_OK) {
        std::string err = errmsg ? errmsg : "Error ejecutando SQL";
        if (errmsg) sqlite3_free(errmsg);
        throw std::runtime_error(err);
    }
}

void ColaOperaciones::encolar(ComandoOperacion cmd, CallbackResultado cb) {
    {
        std::lock_guard<std::mutex> lock(mutex_);
        cola_.push_back(Tarea{std::move(cmd), std::move(cb)});
    }
    cv_.notify_one();
}

void ColaOperaciones::esperarVacio() {
    std::unique_lock<std::mutex> lock(mutex_);
    cvVacio_.wait(lock, [this]() { return cola_.empty() && !procesando_; });
}

void ColaOperaciones::bucleTrabajador() {
    while (true) {
        Tarea tarea;
        {
            std::unique_lock<std::mutex> lock(mutex_);
            cv_.wait(lock, [this]() { return detener_ || !cola_.empty(); });
            if (detener_ && cola_.empty()) {
                return;
            }
            tarea = std::move(cola_.front());
            cola_.pop_front();
            procesando_ = true;
        }

        bool exito = true;
        std::string idOp;
        std::string errorMsg;

        try {
            ejecutarSql("BEGIN IMMEDIATE;");
            idOp = procesarComando(tarea.cmd);
            ejecutarSql("COMMIT;");
        } catch (const std::exception& ex) {
            exito = false;
            errorMsg = ex.what();
            try {
                ejecutarSql("ROLLBACK;");
            } catch (...) {
            }
        }

        if (tarea.cb) {
            tarea.cb(exito, idOp, errorMsg);
        }

        {
            std::lock_guard<std::mutex> lock(mutex_);
            procesando_ = false;
        }
        cvVacio_.notify_all();
    }
}

std::string ColaOperaciones::fechaActual() const {
    auto now = std::chrono::system_clock::now();
    std::time_t t = std::chrono::system_clock::to_time_t(now);
    std::tm tmLocal{};
    localtime_r(&t, &tmLocal);
    std::ostringstream oss;
    oss << std::put_time(&tmLocal, "%Y-%m-%d");
    return oss.str();
}

std::string ColaOperaciones::horaActual() const {
    auto now = std::chrono::system_clock::now();
    std::time_t t = std::chrono::system_clock::to_time_t(now);
    std::tm tmLocal{};
    localtime_r(&t, &tmLocal);
    std::ostringstream oss;
    oss << std::put_time(&tmLocal, "%H:%M:%S");
    return oss.str();
}

std::string ColaOperaciones::procesarComando(const ComandoOperacion& cmd) {
    RegistroOperaciones registro(db_);
    const std::string fecha = fechaActual();
    const std::string hora = horaActual();

    auto registrarGeneral = [&](const std::string& idOp, TipoOperacion tipo) {
        sqlite3_stmt* stmt = nullptr;
        const char* sql = "INSERT INTO registro_operaciones (id_operacion, tipo, fecha, hora) VALUES (?, ?, ?, ?);";
        if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) != SQLITE_OK) {
            throw std::runtime_error(sqlite3_errmsg(db_));
        }
        const std::string tipoStr = RegistroOperaciones::tipoToString(tipo);
        sqlite3_bind_text(stmt, 1, idOp.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 2, tipoStr.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 3, fecha.c_str(), -1, SQLITE_TRANSIENT);
        sqlite3_bind_text(stmt, 4, hora.c_str(), -1, SQLITE_TRANSIENT);
        if (sqlite3_step(stmt) != SQLITE_DONE) {
            sqlite3_finalize(stmt);
            throw std::runtime_error(sqlite3_errmsg(db_));
        }
        sqlite3_finalize(stmt);
    };

    return std::visit(overloaded{
        [&](const OperacionVenta& op) -> std::string {
            const std::string idOp = registro.generarId(TipoOperacion::Venta);
            {
                sqlite3_stmt* stmt = nullptr;
                if (sqlite3_prepare_v2(db_, "INSERT INTO ventas (id_operacion, fecha, hora) VALUES (?, ?, ?);", -1, &stmt, nullptr) != SQLITE_OK) {
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_bind_text(stmt, 1, idOp.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 2, fecha.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 3, hora.c_str(), -1, SQLITE_TRANSIENT);
                if (sqlite3_step(stmt) != SQLITE_DONE) {
                    sqlite3_finalize(stmt);
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_finalize(stmt);
            }
            for (const auto& item : op.items) {
                sqlite3_stmt* stmt = nullptr;
                if (sqlite3_prepare_v2(db_, "INSERT INTO venta_items (id_operacion, id_tabla_producto, cantidad, precio_unitario) VALUES (?, ?, ?, ?);", -1, &stmt, nullptr) != SQLITE_OK) {
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_bind_text(stmt, 1, idOp.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_int(stmt, 2, item.idTablaProducto);
                sqlite3_bind_double(stmt, 3, item.cantidad);
                sqlite3_bind_double(stmt, 4, item.precioUnitario);
                if (sqlite3_step(stmt) != SQLITE_DONE) {
                    sqlite3_finalize(stmt);
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_finalize(stmt);
            }
            registrarGeneral(idOp, TipoOperacion::Venta);
            return idOp;
        },
        [&](const OperacionDevolucion& op) -> std::string {
            const std::string idOp = registro.generarId(TipoOperacion::Devolucion);
            {
                sqlite3_stmt* stmt = nullptr;
                if (sqlite3_prepare_v2(db_, "INSERT INTO devoluciones (id_operacion, id_venta_origen, fecha, hora) VALUES (?, ?, ?, ?);", -1, &stmt, nullptr) != SQLITE_OK) {
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_bind_text(stmt, 1, idOp.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 2, op.idVentaOrigen.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 3, fecha.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 4, hora.c_str(), -1, SQLITE_TRANSIENT);
                if (sqlite3_step(stmt) != SQLITE_DONE) {
                    sqlite3_finalize(stmt);
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_finalize(stmt);
            }
            for (const auto& item : op.items) {
                sqlite3_stmt* stmt = nullptr;
                if (sqlite3_prepare_v2(db_, "INSERT INTO devolucion_items (id_operacion, id_tabla_producto, cantidad, precio_unitario) VALUES (?, ?, ?, ?);", -1, &stmt, nullptr) != SQLITE_OK) {
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_bind_text(stmt, 1, idOp.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_int(stmt, 2, item.idTablaProducto);
                sqlite3_bind_double(stmt, 3, item.cantidad);
                sqlite3_bind_double(stmt, 4, item.precioUnitario);
                if (sqlite3_step(stmt) != SQLITE_DONE) {
                    sqlite3_finalize(stmt);
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_finalize(stmt);
            }
            registrarGeneral(idOp, TipoOperacion::Devolucion);
            return idOp;
        },
        [&](const OperacionConsulta& op) -> std::string {
            const std::string idOp = registro.generarId(TipoOperacion::Consulta);
            sqlite3_stmt* stmt = nullptr;
            if (sqlite3_prepare_v2(db_, "INSERT INTO consultas (id_operacion, termino, fecha, hora) VALUES (?, ?, ?, ?);", -1, &stmt, nullptr) != SQLITE_OK) {
                throw std::runtime_error(sqlite3_errmsg(db_));
            }
            sqlite3_bind_text(stmt, 1, idOp.c_str(), -1, SQLITE_TRANSIENT);
            sqlite3_bind_text(stmt, 2, op.termino.c_str(), -1, SQLITE_TRANSIENT);
            sqlite3_bind_text(stmt, 3, fecha.c_str(), -1, SQLITE_TRANSIENT);
            sqlite3_bind_text(stmt, 4, hora.c_str(), -1, SQLITE_TRANSIENT);
            if (sqlite3_step(stmt) != SQLITE_DONE) {
                sqlite3_finalize(stmt);
                throw std::runtime_error(sqlite3_errmsg(db_));
            }
            sqlite3_finalize(stmt);
            registrarGeneral(idOp, TipoOperacion::Consulta);
            return idOp;
        },
        [&](const OperacionIngreso& op) -> std::string {
            const std::string idOp = registro.generarId(TipoOperacion::Ingreso);
            int idTablaProducto = 0;
            {
                sqlite3_stmt* stmt = nullptr;
                const char* sql = "INSERT INTO productos (id_producto, descripcion, marca, peso, precio) VALUES (?, ?, ?, ?, ?);";
                if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) != SQLITE_OK) {
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                bindTextOrNull(stmt, 1, op.producto.idProducto);
                sqlite3_bind_text(stmt, 2, op.producto.descripcion.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 3, op.producto.marca.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_double(stmt, 4, op.producto.peso);
                sqlite3_bind_double(stmt, 5, op.producto.precio);
                if (sqlite3_step(stmt) != SQLITE_DONE) {
                    sqlite3_finalize(stmt);
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_finalize(stmt);
                idTablaProducto = static_cast<int>(sqlite3_last_insert_rowid(db_));
            }
            {
                sqlite3_stmt* stmt = nullptr;
                if (sqlite3_prepare_v2(db_, "INSERT INTO ingresos (id_operacion, id_tabla_producto, fecha, hora) VALUES (?, ?, ?, ?);", -1, &stmt, nullptr) != SQLITE_OK) {
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_bind_text(stmt, 1, idOp.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_int(stmt, 2, idTablaProducto);
                sqlite3_bind_text(stmt, 3, fecha.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 4, hora.c_str(), -1, SQLITE_TRANSIENT);
                if (sqlite3_step(stmt) != SQLITE_DONE) {
                    sqlite3_finalize(stmt);
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_finalize(stmt);
            }
            registrarGeneral(idOp, TipoOperacion::Ingreso);
            return idOp;
        },
        [&](const OperacionActualizacion& op) -> std::string {
            const std::string idOp = registro.generarId(TipoOperacion::Actualizacion);
            {
                sqlite3_stmt* stmt = nullptr;
                const char* sql = "UPDATE productos SET id_producto = ?, descripcion = ?, marca = ?, peso = ?, precio = ? WHERE id_tabla = ?;";
                if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) != SQLITE_OK) {
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                bindTextOrNull(stmt, 1, op.producto.idProducto);
                sqlite3_bind_text(stmt, 2, op.producto.descripcion.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 3, op.producto.marca.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_double(stmt, 4, op.producto.peso);
                sqlite3_bind_double(stmt, 5, op.producto.precio);
                sqlite3_bind_int(stmt, 6, op.producto.idTabla);
                if (sqlite3_step(stmt) != SQLITE_DONE) {
                    sqlite3_finalize(stmt);
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_finalize(stmt);
            }
            {
                sqlite3_stmt* stmt = nullptr;
                if (sqlite3_prepare_v2(db_, "INSERT INTO actualizaciones (id_operacion, id_tabla_producto, fecha, hora) VALUES (?, ?, ?, ?);", -1, &stmt, nullptr) != SQLITE_OK) {
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_bind_text(stmt, 1, idOp.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_int(stmt, 2, op.producto.idTabla);
                sqlite3_bind_text(stmt, 3, fecha.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 4, hora.c_str(), -1, SQLITE_TRANSIENT);
                if (sqlite3_step(stmt) != SQLITE_DONE) {
                    sqlite3_finalize(stmt);
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_finalize(stmt);
            }
            registrarGeneral(idOp, TipoOperacion::Actualizacion);
            return idOp;
        },
        [&](const OperacionFactura& op) -> std::string {
            const std::string idOp = registro.generarId(TipoOperacion::Factura);
            double total = 0.0;
            for (const auto& item : op.items) {
                total += item.cantidad * item.precioUnitario;
            }
            {
                sqlite3_stmt* stmt = nullptr;
                const char* sql =
                    "INSERT INTO facturas (id_operacion, id_venta_origen, cliente_nombre, cliente_documento, cliente_contacto, notas, estilo, total, estado, fecha, hora) "
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'Emitida', ?, ?);";
                if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) != SQLITE_OK) {
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_bind_text(stmt, 1, idOp.c_str(), -1, SQLITE_TRANSIENT);
                if (!op.idVentaOrigen.empty()) {
                    sqlite3_bind_text(stmt, 2, op.idVentaOrigen.c_str(), -1, SQLITE_TRANSIENT);
                } else {
                    sqlite3_bind_null(stmt, 2);
                }
                sqlite3_bind_text(stmt, 3, op.clienteNombre.c_str(), -1, SQLITE_TRANSIENT);
                if (!op.clienteDocumento.empty()) {
                    sqlite3_bind_text(stmt, 4, op.clienteDocumento.c_str(), -1, SQLITE_TRANSIENT);
                } else {
                    sqlite3_bind_null(stmt, 4);
                }
                if (!op.clienteContacto.empty()) {
                    sqlite3_bind_text(stmt, 5, op.clienteContacto.c_str(), -1, SQLITE_TRANSIENT);
                } else {
                    sqlite3_bind_null(stmt, 5);
                }
                if (!op.notas.empty()) {
                    sqlite3_bind_text(stmt, 6, op.notas.c_str(), -1, SQLITE_TRANSIENT);
                } else {
                    sqlite3_bind_null(stmt, 6);
                }
                const std::string estilo = op.estilo.empty() ? "clasico" : op.estilo;
                sqlite3_bind_text(stmt, 7, estilo.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_double(stmt, 8, total);
                sqlite3_bind_text(stmt, 9, fecha.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 10, hora.c_str(), -1, SQLITE_TRANSIENT);
                if (sqlite3_step(stmt) != SQLITE_DONE) {
                    sqlite3_finalize(stmt);
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_finalize(stmt);
            }
            for (const auto& item : op.items) {
                sqlite3_stmt* stmt = nullptr;
                if (sqlite3_prepare_v2(db_, "INSERT INTO factura_items (id_operacion, id_tabla_producto, cantidad, precio_unitario) VALUES (?, ?, ?, ?);", -1, &stmt, nullptr) != SQLITE_OK) {
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_bind_text(stmt, 1, idOp.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_int(stmt, 2, item.idTablaProducto);
                sqlite3_bind_double(stmt, 3, item.cantidad);
                sqlite3_bind_double(stmt, 4, item.precioUnitario);
                if (sqlite3_step(stmt) != SQLITE_DONE) {
                    sqlite3_finalize(stmt);
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_finalize(stmt);
            }
            registrarGeneral(idOp, TipoOperacion::Factura);
            return idOp;
        },
        [&](const OperacionCompletarFactura& op) -> std::string {
            {
                sqlite3_stmt* stmt = nullptr;
                if (sqlite3_prepare_v2(db_, "SELECT 1 FROM facturas WHERE id_operacion = ?;", -1, &stmt, nullptr) != SQLITE_OK) {
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_bind_text(stmt, 1, op.idFactura.c_str(), -1, SQLITE_TRANSIENT);
                if (sqlite3_step(stmt) != SQLITE_ROW) {
                    sqlite3_finalize(stmt);
                    throw std::runtime_error("No existe la factura indicada: " + op.idFactura);
                }
                sqlite3_finalize(stmt);
            }
            {
                sqlite3_stmt* stmt = nullptr;
                const char* sql =
                    "UPDATE facturas SET cliente_nombre = ?, cliente_documento = ?, cliente_contacto = ?, notas = ?, estilo = ? "
                    "WHERE id_operacion = ?;";
                if (sqlite3_prepare_v2(db_, sql, -1, &stmt, nullptr) != SQLITE_OK) {
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_bind_text(stmt, 1, op.clienteNombre.c_str(), -1, SQLITE_TRANSIENT);
                if (!op.clienteDocumento.empty()) {
                    sqlite3_bind_text(stmt, 2, op.clienteDocumento.c_str(), -1, SQLITE_TRANSIENT);
                } else {
                    sqlite3_bind_null(stmt, 2);
                }
                if (!op.clienteContacto.empty()) {
                    sqlite3_bind_text(stmt, 3, op.clienteContacto.c_str(), -1, SQLITE_TRANSIENT);
                } else {
                    sqlite3_bind_null(stmt, 3);
                }
                if (!op.notas.empty()) {
                    sqlite3_bind_text(stmt, 4, op.notas.c_str(), -1, SQLITE_TRANSIENT);
                } else {
                    sqlite3_bind_null(stmt, 4);
                }
                const std::string estilo = op.estilo.empty() ? "clasico" : op.estilo;
                sqlite3_bind_text(stmt, 5, estilo.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 6, op.idFactura.c_str(), -1, SQLITE_TRANSIENT);
                if (sqlite3_step(stmt) != SQLITE_DONE) {
                    sqlite3_finalize(stmt);
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_finalize(stmt);
            }
            return op.idFactura;
        },
        [&](const OperacionAnulacion& op) -> std::string {
            {
                sqlite3_stmt* stmt = nullptr;
                if (sqlite3_prepare_v2(db_, "SELECT estado FROM facturas WHERE id_operacion = ?;", -1, &stmt, nullptr) != SQLITE_OK) {
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_bind_text(stmt, 1, op.idFacturaOrigen.c_str(), -1, SQLITE_TRANSIENT);
                if (sqlite3_step(stmt) != SQLITE_ROW) {
                    sqlite3_finalize(stmt);
                    throw std::runtime_error("No existe la factura indicada: " + op.idFacturaOrigen);
                }
                const auto* estText = sqlite3_column_text(stmt, 0);
                const std::string estadoActual = estText ? reinterpret_cast<const char*>(estText) : "";
                sqlite3_finalize(stmt);
                if (estadoActual == "Anulada") {
                    throw std::runtime_error("La factura ya se encuentra anulada: " + op.idFacturaOrigen);
                }
            }
            const std::string idOp = registro.generarId(TipoOperacion::Anulacion);
            {
                sqlite3_stmt* stmt = nullptr;
                if (sqlite3_prepare_v2(db_, "INSERT INTO anulaciones (id_operacion, id_factura_origen, motivo, fecha, hora) VALUES (?, ?, ?, ?, ?);", -1, &stmt, nullptr) != SQLITE_OK) {
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_bind_text(stmt, 1, idOp.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 2, op.idFacturaOrigen.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 3, op.motivo.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 4, fecha.c_str(), -1, SQLITE_TRANSIENT);
                sqlite3_bind_text(stmt, 5, hora.c_str(), -1, SQLITE_TRANSIENT);
                if (sqlite3_step(stmt) != SQLITE_DONE) {
                    sqlite3_finalize(stmt);
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_finalize(stmt);
            }
            {
                sqlite3_stmt* stmt = nullptr;
                if (sqlite3_prepare_v2(db_, "UPDATE facturas SET estado = 'Anulada' WHERE id_operacion = ?;", -1, &stmt, nullptr) != SQLITE_OK) {
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_bind_text(stmt, 1, op.idFacturaOrigen.c_str(), -1, SQLITE_TRANSIENT);
                if (sqlite3_step(stmt) != SQLITE_DONE) {
                    sqlite3_finalize(stmt);
                    throw std::runtime_error(sqlite3_errmsg(db_));
                }
                sqlite3_finalize(stmt);
            }
            registrarGeneral(idOp, TipoOperacion::Anulacion);
            return idOp;
        }
    }, cmd.payload);
}

} // namespace nexo::core
