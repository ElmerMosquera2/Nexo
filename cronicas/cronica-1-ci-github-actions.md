---
tipo: "cronica"
id: "cronica-1"
version: 0.1
fecha: "2026-12-17"
descripcion: "Postergación de GitHub Actions hasta versión estable probada, guía de instalación en Linux y diagnóstico de compatibilidad en Windows"
estado: "pendiente"
---

# Crónica 1: Postergación de GitHub Actions y notas de portabilidad

## Contexto

Durante la preparación operativa y documental del proyecto se realizaron tres acciones principales:

1. Se creó la guía de instalación para Linux ([`INSTALACION.md`](../INSTALACION.md)) cubriendo **Fedora**, **Ubuntu/Debian** (incluyendo el manejo de Qt `< 6.10` en Ubuntu LTS) y Arch Linux.
2. Se analizó la compatibilidad de la versión actual de Nexo en **Windows**.
3. Se diseñó un borrador inicial de flujo de CI en GitHub Actions (`.github/workflows/ci.yml`).

## Decisión

**No agregar todavía el workflow de GitHub Actions al repositorio.**

Se mantiene únicamente la carpeta preparada (`.github/workflows/.gitkeep`) y se difiere la incorporación de CI/CD hasta contar con una **versión estable y probada** de Nexo.

## Alcance acordado para cuando se reactive GitHub Actions

Cuando el proyecto alcance su primera versión estable probada, el flujo de CI en `.github/workflows/ci.yml` deberá contemplar:

- **Disparadores:** `push` y `pull_request` hacia `main`, más ejecución manual (`workflow_dispatch`).
- **Entorno Linux (`ubuntu-24.04`):**
  - Dependencias del sistema: `cmake`, `ninja-build`, `libsqlite3-dev`, librerías gráficas/XCB (`libgl1-mesa-dev`, `libegl1`, `libxkbcommon-dev`, `libxcb-cursor0`, `libfontconfig1`, `libdbus-1-3`).
  - **Qt 6.10+** mediante `jurplel/install-qt-action@v4` (con módulo `qtshadertools` y caché activada).
- **Compilación y verificación:**
  - Configuración y compilación con CMake + Ninja en modo `Release`.
  - Ejecución de `ctest --test-dir build --output-on-failure` con `QT_QPA_PLATFORM=offscreen`.
  - *Smoke test* de arranque QML (`timeout 2s ./build/appnexo`) verificando código de salida `124`.
- **Artefactos / Releases:** Subida del binario `build/appnexo` y posterior empaquetado de releases.

## Diagnóstico de portabilidad a Windows (pendiente para futuras iteraciones)

La arquitectura actual (C++20, Qt 6/QML, `QStandardPaths`, `QSettings`, `QPrinter` y `WIN32_EXECUTABLE TRUE`) es casi totalmente multiplataforma, pero requiere 3 ajustes antes de compilar y probar nativamente en Windows (MSVC):

1. **`src_nexo/core/ColaOperaciones.cpp`:** Reemplazar `localtime_r(&t, &tmLocal)` por una alternativa portable (`localtime_s(&tmLocal, &t)` bajo `#ifdef _WIN32`).
2. **`src_nexo/CMakeLists.txt`:** Ajustar la búsqueda/enlace de SQLite 3 (`find_library(SQLITE3_LIB ...)`) para soportar `vcpkg`, `find_package(SQLite3)` o amalgamación `sqlite3.c`.
3. **`src_nexo/tests/test_core.cpp` y `src_nexo/tests/test_bridge.cpp`:** Sustituir las rutas fijas `/tmp/...` por rutas temporales portables (`std::filesystem::temp_directory_path()` o `QStandardPaths::TempLocation` / `QTemporaryDir`).

## Criterio de cierre

Esta crónica pasará a estado `cerrada` cuando exista una versión estable probada de Nexo y se incorpore oficialmente el flujo de GitHub Actions al repositorio.
