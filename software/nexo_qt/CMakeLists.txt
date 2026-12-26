cmake_minimum_required(VERSION 3.16)

project(nexo VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick Sql PrintSupport)

qt_standard_project_setup(REQUIRES 6.10)

# Content of downloaded design from Figma to Qt or similar
if(EXISTS "${CMAKE_CURRENT_LIST_DIR}/importedcontent/CMakeLists.txt")
    add_subdirectory(${CMAKE_CURRENT_LIST_DIR}/importedcontent)
endif()

qt_add_executable(appnexo
    main.cpp
    pos/Store.cpp pos/Store.h pos/Inventory.cpp pos/Sales.cpp
)

set(screens
    ui/ActionButton.qml
    ui/Caption.qml
    ui/Card.qml
    ui/Entry.qml
    ui/Field.qml
    ui/Glass.qml
    ui/GroupList.qml
    ui/Panel.qml
    ui/Toolbar.qml
    espacio/Activity.qml
    espacio/Preferences.qml
    inventario/Inventory.qml
    inventario/ProductForm.qml
    ventas/History.qml
    ventas/Sales.qml
)
foreach(file IN LISTS screens)
    get_filename_component(name "${file}" NAME)
    set_source_files_properties("${file}" PROPERTIES QT_RESOURCE_ALIAS "${name}")
endforeach()

qt_add_qml_module(appnexo
    URI nexo
    QML_FILES
    Main.qml ${screens}
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(appnexo PROPERTIES
    #    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appnexo
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appnexo
    PRIVATE Qt6::Quick Qt6::Sql
)

install(TARGETS appnexo
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

include(CTest)
if(BUILD_TESTING)
    qt_add_executable(check_pos tests/check.cpp
        pos/Store.cpp pos/Store.h pos/Inventory.cpp pos/Sales.cpp)
    target_link_libraries(check_pos PRIVATE Qt6::Quick Qt6::Sql)
    qt_add_resources(check_pos screens_test PREFIX "/qt/qml/nexo" FILES Main.qml ${screens})
    add_test(NAME operations COMMAND check_pos)
    set_tests_properties(operations PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_FORCE_STDERR_LOGGING=1")
endif()

function(add_printing target)
    target_sources(${target} PRIVATE extensiones/Printing.cpp extensiones/Printing.h)
    target_link_libraries(${target} PRIVATE Qt6::PrintSupport)
    qt_add_resources(${target} printing_manifest PREFIX "/" FILES extensiones/impresion/extension.json)
endfunction()
add_printing(appnexo)
if(BUILD_TESTING)
    add_printing(check_pos)
endif()
