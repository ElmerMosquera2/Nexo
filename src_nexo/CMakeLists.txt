cmake_minimum_required(VERSION 3.16)

project(nexo VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Threads REQUIRED)
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 PrintSupport Test)

qt_standard_project_setup(REQUIRES 6.10)

# Content of downloaded design from Figma to Qt or similar
if(EXISTS "${CMAKE_CURRENT_LIST_DIR}/importedcontent/CMakeLists.txt")
    add_subdirectory(${CMAKE_CURRENT_LIST_DIR}/importedcontent)
endif()

find_library(SQLITE3_LIB NAMES sqlite3 libsqlite3.so.0 REQUIRED)

add_library(nexo_core STATIC
    core/entities/TiposOperacion.hpp
    core/persistence/sqlite3_api.hpp
    core/ColaOperaciones.hpp
    core/ColaOperaciones.cpp
    core/RegistroOperaciones.hpp
    core/RegistroOperaciones.cpp
    core/ModuloVentas.hpp
    core/ModuloVentas.cpp
    core/ModuloInventario.hpp
    core/ModuloInventario.cpp
    core/ModuloFacturacion.hpp
    core/ModuloFacturacion.cpp
)
target_include_directories(nexo_core PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(nexo_core PUBLIC ${SQLITE3_LIB} Threads::Threads)

add_library(nexo_bridge STATIC
    bridge/ProductosModel.hpp
    bridge/ProductosModel.cpp
    bridge/OperacionesModel.hpp
    bridge/OperacionesModel.cpp
    bridge/NotificacionesModel.hpp
    bridge/NotificacionesModel.cpp
    bridge/ConfiguracionController.hpp
    bridge/ConfiguracionController.cpp
    bridge/ExtensionesModel.hpp
    bridge/ExtensionesModel.cpp
    bridge/FacturasModel.hpp
    bridge/FacturasModel.cpp
    bridge/FacturacionController.hpp
    bridge/FacturacionController.cpp
    bridge/ImpresionController.hpp
    bridge/ImpresionController.cpp
    bridge/VentasController.hpp
    bridge/VentasController.cpp
    bridge/InventarioController.hpp
    bridge/InventarioController.cpp
)
target_include_directories(nexo_bridge PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(nexo_bridge PUBLIC nexo_core Qt6::Quick Qt6::PrintSupport)

qt_add_executable(appnexo
    main.cpp
)

set_source_files_properties(
    qml/Theme.qml
    PROPERTIES
        QT_QML_SINGLETON_TYPE TRUE
        QT_RESOURCE_ALIAS Theme.qml
)
set_source_files_properties(
    qml/GlassSurface.qml
    PROPERTIES QT_RESOURCE_ALIAS GlassSurface.qml
)
set_source_files_properties(
    qml/NexoIcon.qml
    PROPERTIES QT_RESOURCE_ALIAS NexoIcon.qml
)
set_source_files_properties(
    qml/NexoButton.qml
    PROPERTIES QT_RESOURCE_ALIAS NexoButton.qml
)
set_source_files_properties(
    qml/NexoInput.qml
    PROPERTIES QT_RESOURCE_ALIAS NexoInput.qml
)
set_source_files_properties(
    qml/SegmentedControl.qml
    PROPERTIES QT_RESOURCE_ALIAS SegmentedControl.qml
)
set_source_files_properties(
    qml/StatusChip.qml
    PROPERTIES QT_RESOURCE_ALIAS StatusChip.qml
)
set_source_files_properties(
    qml/CommandPalette.qml
    PROPERTIES QT_RESOURCE_ALIAS CommandPalette.qml
)
set_source_files_properties(
    qml/NexoToast.qml
    PROPERTIES QT_RESOURCE_ALIAS NexoToast.qml
)
set_source_files_properties(
    qml/CobrarVentaDialog.qml
    PROPERTIES QT_RESOURCE_ALIAS CobrarVentaDialog.qml
)
set_source_files_properties(
    qml/ConfirmarImpresionDialog.qml
    PROPERTIES QT_RESOURCE_ALIAS ConfirmarImpresionDialog.qml
)
set_source_files_properties(
    qml/VentasView.qml
    PROPERTIES QT_RESOURCE_ALIAS VentasView.qml
)
set_source_files_properties(
    qml/InventarioView.qml
    PROPERTIES QT_RESOURCE_ALIAS InventarioView.qml
)
set_source_files_properties(
    qml/NotificacionesView.qml
    PROPERTIES QT_RESOURCE_ALIAS NotificacionesView.qml
)
set_source_files_properties(
    qml/ConfiguracionView.qml
    PROPERTIES QT_RESOURCE_ALIAS ConfiguracionView.qml
)
set_source_files_properties(
    qml/ExtensionesView.qml
    PROPERTIES QT_RESOURCE_ALIAS ExtensionesView.qml
)
set_source_files_properties(
    qml/FacturacionView.qml
    PROPERTIES QT_RESOURCE_ALIAS FacturacionView.qml
)

qt_add_qml_module(appnexo
    URI nexo
    QML_FILES
        Main.qml
        qml/Theme.qml
        qml/GlassSurface.qml
        qml/NexoIcon.qml
        qml/NexoButton.qml
        qml/NexoInput.qml
        qml/SegmentedControl.qml
        qml/StatusChip.qml
        qml/CommandPalette.qml
        qml/NexoToast.qml
        qml/CobrarVentaDialog.qml
        qml/ConfirmarImpresionDialog.qml
        qml/VentasView.qml
        qml/InventarioView.qml
        qml/FacturacionView.qml
        qml/NotificacionesView.qml
        qml/ConfiguracionView.qml
        qml/ExtensionesView.qml
)

set_target_properties(appnexo PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appnexo
    PRIVATE nexo_bridge Qt6::Quick Qt6::QuickControls2
)

enable_testing()

add_executable(test_core tests/test_core.cpp)
target_link_libraries(test_core PRIVATE nexo_core)
add_test(NAME test_core COMMAND test_core)

add_executable(test_bridge tests/test_bridge.cpp)
target_link_libraries(test_bridge PRIVATE nexo_bridge Qt6::Test)
add_test(NAME test_bridge COMMAND test_bridge)
set_tests_properties(test_bridge PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")

install(TARGETS appnexo
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
