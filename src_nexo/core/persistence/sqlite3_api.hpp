/**
 * @file sqlite3_api.hpp
 * @brief Declaraciones mínimas de la API C de SQLite 3 usadas por la capa de persistencia (ADR-1).
 */
#pragma once

#include <cstdint>

extern "C" {

struct sqlite3;
struct sqlite3_stmt;

constexpr int SQLITE_OK = 0;                ///< Código de éxito de SQLite.
constexpr int SQLITE_ROW = 100;             ///< `sqlite3_step()` obtuvo una fila de resultado.
constexpr int SQLITE_DONE = 101;            ///< `sqlite3_step()` finalizó la ejecución de la sentencia.
constexpr int SQLITE_OPEN_READWRITE = 0x00000002; ///< Abrir base de datos en modo lectura/escritura.
constexpr int SQLITE_OPEN_CREATE = 0x00000004;    ///< Crear el archivo de base de datos si no existe.
constexpr int SQLITE_OPEN_FULLMUTEX = 0x00010000; ///< Modo serializado thread-safe de SQLite.

using sqlite3_destructor_type = void (*)(void*);
#define SQLITE_TRANSIENT ((sqlite3_destructor_type)-1)

int sqlite3_open_v2(const char* filename, sqlite3** ppDb, int flags, const char* zVfs);
int sqlite3_close(sqlite3* db);
int sqlite3_exec(sqlite3* db, const char* sql, int (*callback)(void*, int, char**, char**), void* arg, char** errmsg);
void sqlite3_free(void* ptr);
const char* sqlite3_errmsg(sqlite3* db);

int sqlite3_prepare_v2(sqlite3* db, const char* zSql, int nByte, sqlite3_stmt** ppStmt, const char** pzTail);
int sqlite3_step(sqlite3_stmt* pStmt);
int sqlite3_finalize(sqlite3_stmt* pStmt);

int sqlite3_bind_int(sqlite3_stmt* pStmt, int idx, int val);
int sqlite3_bind_double(sqlite3_stmt* pStmt, int idx, double val);
int sqlite3_bind_text(sqlite3_stmt* pStmt, int idx, const char* val, int nBytes, sqlite3_destructor_type destructor);
int sqlite3_bind_null(sqlite3_stmt* pStmt, int idx);

int sqlite3_column_int(sqlite3_stmt* pStmt, int iCol);
double sqlite3_column_double(sqlite3_stmt* pStmt, int iCol);
const unsigned char* sqlite3_column_text(sqlite3_stmt* pStmt, int iCol);
int sqlite3_column_type(sqlite3_stmt* pStmt, int iCol);

int64_t sqlite3_last_insert_rowid(sqlite3* db);

constexpr int SQLITE_NULL = 5; ///< Tipo de columna nulo en SQLite.

} // extern "C"
