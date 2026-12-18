#include "../core/ColaOperaciones.hpp"
#include "../core/ModuloInventario.hpp"
#include "../core/ModuloVentas.hpp"
#include "../core/RegistroOperaciones.hpp"

#include <cassert>
#include <cstdio>
#include <iostream>
#include <string>
#include <vector>

using namespace nexo::core;

int main() {
    const std::string dbPath = "/tmp/nexo_test_core.db";
    std::remove(dbPath.c_str());
    std::remove((dbPath + "-wal").c_str());
    std::remove((dbPath + "-shm").c_str());

    {
        ColaOperaciones cola(dbPath);
        ModuloInventario inventario(cola);
        ModuloVentas ventas(cola);
        RegistroOperaciones registro(cola.db());

        // 1. Ingresar producto con idProducto
        Producto p1;
        p1.idProducto = "SKU-001";
        p1.descripcion = "Arroz Integral";
        p1.marca = "Nexo";
        p1.peso = 1.0;
        p1.precio = 3.50;

        std::string idIng1;
        bool okIng1 = false;
        inventario.ingresarProducto(p1, [&](bool exito, const std::string& idOp, const std::string&) {
            okIng1 = exito;
            idIng1 = idOp;
        });

        // 2. Ingresar producto sin idProducto (ej. legumbres)
        Producto p2;
        p2.descripcion = "Lenteja";
        p2.marca = "Granel";
        p2.peso = 0.5;
        p2.precio = 2.00;

        std::string idIng2;
        bool okIng2 = false;
        inventario.ingresarProducto(p2, [&](bool exito, const std::string& idOp, const std::string&) {
            okIng2 = exito;
            idIng2 = idOp;
        });

        cola.esperarVacio();
        assert(okIng1 && idIng1 == "INGRESO-1");
        assert(okIng2 && idIng2 == "INGRESO-2");

        auto productos = inventario.listarProductos();
        assert(productos.size() == 2);
        assert(productos[0].idTabla == 1);
        assert(productos[0].idProducto.has_value() && *productos[0].idProducto == "SKU-001");
        assert(productos[1].idTabla == 2);
        assert(!productos[1].idProducto.has_value());

        // 3. Actualizar producto
        productos[1].precio = 2.25;
        std::string idAct1;
        bool okAct1 = false;
        inventario.actualizarProducto(productos[1], [&](bool exito, const std::string& idOp, const std::string&) {
            okAct1 = exito;
            idAct1 = idOp;
        });
        cola.esperarVacio();
        assert(okAct1 && idAct1 == "ACTUALIZACION-1");

        // 4. Buscar producto por descripcion y por idProducto
        auto resDesc = ventas.buscarProducto("Lenteja");
        assert(resDesc.size() == 1);
        assert(resDesc[0].precio == 2.25);

        auto resSku = ventas.buscarProducto("SKU-001");
        assert(resSku.size() == 1);
        assert(resSku[0].descripcion == "Arroz Integral");

        // 5. Registrar venta, devolucion y consulta
        std::string idVenta1;
        bool okVenta1 = false;
        ventas.registrarVenta({ItemOperacion{1, 2.0, 3.50}}, [&](bool exito, const std::string& idOp, const std::string&) {
            okVenta1 = exito;
            idVenta1 = idOp;
        });

        std::string idDev1;
        bool okDev1 = false;
        ventas.registrarDevolucion("VENTA-1", {ItemOperacion{1, 1.0, 3.50}}, [&](bool exito, const std::string& idOp, const std::string&) {
            okDev1 = exito;
            idDev1 = idOp;
        });

        std::string idCons1;
        bool okCons1 = false;
        ventas.registrarConsulta("Arroz", [&](bool exito, const std::string& idOp, const std::string&) {
            okCons1 = exito;
            idCons1 = idOp;
        });

        cola.esperarVacio();
        assert(okVenta1 && idVenta1 == "VENTA-1");
        assert(okDev1 && idDev1 == "DEVOLUCION-1");
        assert(okCons1 && idCons1 == "CONSULTA-1");

        // 6. Verificar registro general de operaciones
        auto historial = registro.listarHistorial();
        assert(historial.size() == 6);
        assert(!historial[0].fecha.empty());
        assert(!historial[0].hora.empty());
    }

    std::remove(dbPath.c_str());
    std::remove((dbPath + "-wal").c_str());
    std::remove((dbPath + "-shm").c_str());

    std::cout << "All core tests passed!" << std::endl;
    return 0;
}
