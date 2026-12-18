# Guía de Instalación de Nexo (Linux)

Esta guía detalla cómo instalar las dependencias, compilar, verificar y ejecutar **Nexo** en distribuciones Linux, con instrucciones específicas para **Fedora** y **Ubuntu** (y derivados).

---

## Requisitos previos

Para compilar y ejecutar Nexo necesitas:

- **Compilador C++20:** `g++` 11+ o `clang++` 14+
- **Qt 6.10 o superior** (módulos `Quick`, `QuickControls2`, `QuickEffects`, `Shapes`, `PrintSupport` y `Test`)
- **SQLite 3** (`libsqlite3`)
- **CMake 3.16+** y **Ninja**
- **Git**

> **Nota sobre la versión de Qt:** `src_nexo/CMakeLists.txt` exige `Qt 6.10+` (`qt_standard_project_setup(REQUIRES 6.10)`). Si tu distribución incluye una versión anterior en sus repositorios oficiales (por ejemplo, Ubuntu 24.04 LTS incluye Qt 6.4), sigue las instrucciones de instalación de Qt con `aqtinstall` o el instalador oficial más abajo.

---

## 1. Instalar dependencias del sistema

### Fedora (Workstation / KDE, Fedora 43+)

En versiones actuales de Fedora los repositorios oficiales ya incluyen Qt 6.10+ y todas las dependencias necesarias:

```bash
sudo dnf install -y \
  git \
  cmake \
  ninja-build \
  gcc-c++ \
  qt6-qtbase-devel \
  qt6-qtdeclarative-devel \
  qt6-qtshadertools-devel \
  sqlite-devel
```

Si usas sesión **Wayland**, asegúrate también de tener el plugin de Wayland para Qt 6:

```bash
sudo dnf install -y qt6-qtwayland
```

Verifica la versión de Qt instalada:

```bash
qmake6 --version
```

---

### Ubuntu (24.04 LTS / 25.x / 26.04 LTS) y derivados (Debian, Linux Mint, Pop!_OS)

#### Paso A: Herramientas base y SQLite

```bash
sudo apt update
sudo apt install -y \
  git \
  build-essential \
  cmake \
  ninja-build \
  libsqlite3-dev \
  libgl1-mesa-dev \
  libxkbcommon-dev \
  libxcb-cursor0
```

#### Paso B: Instalar Qt 6.10+

Primero puedes comprobar qué versión de Qt 6 ofrece tu versión de Ubuntu:

```bash
apt-cache policy qt6-base-dev
```

- **Opción 1 — Si `apt` ofrece Qt 6.10 o superior (ej. Ubuntu 26.04+):**

  ```bash
  sudo apt install -y \
    qt6-base-dev \
    qt6-declarative-dev \
    qt6-shadertools-dev \
    qml6-module-qtquick \
    qml6-module-qtquick-controls \
    qml6-module-qtquick-layouts \
    qml6-module-qtquick-effects \
    qml6-module-qtquick-shapes
  ```

- **Opción 2 — Si `apt` ofrece Qt menor a 6.10 (ej. Ubuntu 24.04 LTS con Qt 6.4):**

  Instala Qt 6.10+ en tu carpeta de usuario usando [`aqtinstall`](https://github.com/miurahr/aqtinstall) (método rápido desde terminal) o mediante el [Qt Online Installer](https://www.qt.io/download-qt-installer-oss):

  ```bash
  sudo apt install -y python3-pip python3-venv
  python3 -m venv ~/.venvs/aqt
  ~/.venvs/aqt/bin/pip install aqtinstall

  # Instala Qt 6.10.x (Desktop gcc_64) en ~/Qt
  ~/.venvs/aqt/bin/aqt install-qt linux desktop 6.10.0 linux_gcc_64 -O ~/Qt
  ```

  > Si instalaste Qt con `aqtinstall` o el instalador oficial, recuerda indicar la ruta de Qt a CMake en el paso de compilación usando `-DCMAKE_PREFIX_PATH="$HOME/Qt/6.10.0/gcc_64"` (ajusta la versión exacta instalada).

---

### Arch Linux / Manjaro (referencia rápida)

```bash
sudo pacman -S --needed \
  git \
  base-devel \
  cmake \
  ninja \
  qt6-base \
  qt6-declarative \
  qt6-shadertools \
  sqlite
```

---

## 2. Clonar y compilar Nexo

Desde el directorio donde quieras descargar el proyecto:

```bash
git clone <URL_DEL_REPOSITORIO> Nexo
cd Nexo
```

### Compilación usando Qt del sistema (Fedora, Arch, Ubuntu con Qt 6.10+)

```bash
cmake -S src_nexo -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build
```

### Compilación usando Qt instalado manualmente (`~/Qt/...`, ej. Ubuntu 24.04 LTS)

```bash
cmake -S src_nexo -B build -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_PREFIX_PATH="$HOME/Qt/6.10.0/gcc_64"
cmake --build build
```

---

## 3. Ejecutar Nexo

Una vez terminada la compilación, ejecuta el binario generado:

```bash
./build/appnexo
```

### Instalación local opcional (para ejecutar `appnexo` desde cualquier carpeta)

```bash
cmake --install build --prefix ~/.local
```

Si `~/.local/bin` está en tu `PATH`, podrás iniciar Nexo simplemente ejecutando `appnexo`.

---

## 4. Verificar la instalación (pruebas)

Puedes ejecutar la suite de pruebas unitarias (`test_core` y `test_bridge`) para confirmar que el núcleo, SQLite y los controladores funcionan correctamente:

```bash
ctest --test-dir build --output-on-failure
```

Para comprobar la carga de la interfaz QML sin abrir ventana (útil en servidores o CI):

```bash
QT_QPA_PLATFORM=offscreen timeout 2s ./build/appnexo
```

---

## 5. Ubicación de datos, configuración e impresiones

En Linux, Nexo almacena sus archivos siguiendo los estándares XDG (`QStandardPaths`):

- **Base de datos (`nexo.db`):** `~/.local/share/nexo/nexo/nexo.db`
- **Respaldos PDF de tickets (80 mm):** `~/.local/share/nexo/nexo/impresiones/`
- **Preferencias de usuario (`QSettings`):** `~/.config/nexo/nexo.conf`

### Impresión de tickets en Linux

Nexo delega la impresión al spooler del sistema operativo (**CUPS**).

- Si tienes una impresora predeterminada configurada en CUPS (térmica de 80 mm o convencional), Nexo enviará el ticket directamente a ella.
- Puedes comprobar tu impresora predeterminada con:
  ```bash
  lpstat -d
  ```
- Si no hay ninguna impresora predeterminada configurada, Nexo genera automáticamente un respaldo en **PDF (80 mm)** dentro de `~/.local/share/nexo/nexo/impresiones/`.

---

## 6. Solución de problemas frecuentes

- **`Qt 6.10 is required` o `Could not find a package configuration file provided by "Qt6"`:**
  Tu sistema no tiene Qt 6.10+ o CMake no lo encuentra. Instala Qt 6.10+ (ver sección de Ubuntu Opción 2) y pasa `-DCMAKE_PREFIX_PATH=/ruta/a/Qt/6.10.x/gcc_64` al configurar CMake.
- **`Could NOT find SQLITE3_LIB`:**
  Asegúrate de haber instalado `sqlite-devel` (Fedora) o `libsqlite3-dev` (Ubuntu/Debian).
- **Error al cargar módulos QML (`QtQuick.Effects` o `QtQuick.Shapes` no encontrados):**
  Instala los paquetes `qt6-qtdeclarative-devel` y `qt6-qtshadertools-devel` en Fedora, o `qml6-module-qtquick-effects`, `qml6-module-qtquick-shapes` y `qt6-shadertools-dev` en Ubuntu.

---

## Estado de compatibilidad con Windows

La versión actual está diseñada y probada principalmente en Linux y **no compila directamente en Windows con MSVC** sin pequeños ajustes previos (principalmente el uso de `localtime_r` en `src_nexo/core/ColaOperaciones.cpp`, la búsqueda de `SQLITE3_LIB` en `src_nexo/CMakeLists.txt` y las rutas `/tmp/` en las pruebas unitarias).
