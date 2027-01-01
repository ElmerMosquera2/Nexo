#include "../extensiones/Printing.h"
#include "../pos/Store.h"
#include <QApplication>
#include <QPrinterInfo>
#include <QFileInfo>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include <QQuickItem>
#include <QTemporaryDir>
#include <QSettings>
#include <QFont>

static void check(bool ok, const QString &message) {
    if (!ok) qFatal("%s",qPrintable(message));
}

static QQuickItem *namedItem(QQuickItem *item, const QString &name) {
    if (item->objectName()==name) return item;
    for (auto *child : item->childItems())
        if (auto *label=namedItem(child,name)) return label;
    return nullptr;
}

static QQuickItem *findItem(QQuickItem *parent,const QString &text,bool field=false) {
    if (!parent->isVisible()) return nullptr;
    const auto children=parent->childItems();
    for (auto it=children.crbegin();it!=children.crend();++it)
        if(auto hit=findItem(*it,text,field)) return hit;
    if (field) return parent->property("placeholderText").toString()==text ? parent : nullptr;
    if(parent->property("text").toString()==text && parent->metaObject()->indexOfMethod("click()")>=0)
        return parent;
    return nullptr;
}

int main(int argc,char **argv) {
    QTemporaryDir temp;
    check(temp.isValid(),"Directorio temporal");
    qputenv("XDG_CONFIG_HOME",temp.path().toUtf8());
    QApplication app(argc,argv);
    app.setOrganizationName("NexoTest");
    Store store(temp.filePath("test.sqlite"));
    Printing printing;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("printing", &printing);
    engine.rootContext()->setContextProperty("pos",&store);
    engine.load(QUrl("qrc:/qt/qml/nexo/Main.qml"));
    check(!engine.rootObjects().isEmpty(),"Carga de la interfaz");
    auto window=qobject_cast<QQuickWindow*>(engine.rootObjects().first());
    QStringList results;
    QObject::connect(&store,&Store::completed,[&](QString,QString error){ results.append(error); });
    auto send=[&](QString action,QVariantMap data,bool success=true){
        results.clear();
        store.submit(action,data);
        app.processEvents();
        check(results.size()==1 && results.first().isEmpty()==success,action+" "+results.join(","));
    };
    auto stock=[&](){ return store.products().first().toMap()["stock"].toInt(); };
    QVariantMap item{{"name","Café"},{"price",2500},{"stock",6},{"code","ABC"}};
    send("Registrar",item);
    send("Registrar",item,false);
    send("Registro rápido",{{"name","Pan"},{"price",1200}});
    check(store.products().size()==2,"Alta rápida");
    store.submit("Registrar entrada",{{"id",1},{"qty",3}});
    store.submit("Registrar salida",{{"id",1},{"qty",1}});
    app.processEvents();
    check(stock()==8,"Movimientos");
    send("Ajustar existencias",{{"id",1},{"qty",5}});
    item["id"]=1;
    item["qty"]=2;
    QVariantMap ticket{{"cart",QVariantList{item}},{"paid",4000}};
    send("Cobrar",ticket,false);
    check(stock()==5 && store.sales().isEmpty(),"Reversión del cobro");
    send("Cancelar venta",ticket);
    check(stock()==5,"Cancelación");
    ticket["paid"]=6000;
    send("Cobrar",ticket);
    check(stock()==3 && store.sales().size()==2,"Cobro");
    send("Devolución",{{"line",1}},false);
    send("Devolución",{{"line",2}});
    send("Cambio",{{"line",2},{"replacement",1}},false);
    check(stock()==4,"Reversión del cambio");
    send("Cambio",{{"line",2},{"replacement",2}});
    send("Devolución",{{"line",2}},false);
    check(stock()==5 && store.lines(2).size()==2,"Cambio");
    send("Modificar",{{"id",2},{"name","Pan"},{"code","P"},{"price",1500}});
    check(store.lines(2).last().toMap()["price"]==1200,"Precio histórico");
    window->resize(780,540);
    const QStringList menu{"Ventas","Inventario","Registros","Gestión de extensiones","Configuración","Notificaciones"};
    auto items=window->property("menuItems").value<QJSValue>().toVariant().toList();
    check(items.size()==menu.size(),"Cantidad de módulos");
    for(int i=0;i<menu.size();++i) {
        check(items[i].toList().first().toString()==menu[i],"Menú "+menu[i]);
        window->setProperty("page",i);
        app.processEvents();
        auto image=window->grabWindow();
        check(!image.isNull(),"Renderizado");
        if(argc>1) image.save(QString::fromLocal8Bit(argv[1])+QString::number(i)+".png");
    }
    auto click=[&](QString text) {
        app.processEvents();
        auto item=findItem(window->contentItem(),text);
        check(item && item->isEnabled() && QMetaObject::invokeMethod(item,"click"),"Botón "+text);
        app.processEvents();
        app.processEvents();
    };
    check(!printing.enabled() && !Printing(":/missing").enabled(),"Sin permisos o manifiesto");
    window->setProperty("page",3);
    click("Autorizar y activar");
    if (QPrinterInfo::availablePrinterNames().isEmpty())
        check(printing.print({},{}).contains("No hay impresoras"),"Impresora ausente");
    const QStringList formats{"Térmica 58 mm","Térmica 80 mm","Media A4 (A5)","A4"};
    for (const auto &format : formats) {
        click(format);
        check(Printing().format()==format,"Persistir formato");
        for (const auto &value : store.operations()) {
            const auto op = value.toMap();
            if (op["id"].toInt()!=2) continue;
            QPrinter printer;
            printer.setOutputFormat(QPrinter::PdfFormat);
            const auto file = (argc>1 ? QString::fromLocal8Bit(argv[1]) : temp.path()+"/")
                              + format + "-" + op["kind"].toString() + ".pdf";
            printer.setOutputFileName(file);
            const auto error = printing.render(printer,op,store.lines(2));
            check(error.isEmpty() && QFileInfo(file).size()>500,"PDF "+format+" "+error);
            const auto mm = printer.pageLayout().fullRect(QPageLayout::Millimeter);
            check(qAbs(mm.width()-QList<int>{58,80,148,210}.at(formats.indexOf(format)))<1,"Ancho del papel");
        }
    }
    window->setProperty("page",0);
    auto fill=[&](QString name,QString value) {
        auto field=findItem(window->contentItem(),name,true);
        check(field && field->setProperty("text",value),"Campo "+name);
    };
    click("Café");
    click("Consultar");
    check(!findItem(window->contentItem(),"Cerrar"),"La consulta se abre sin modal");
    click("Venta");
    click("Cobrar");
    click("Cobrar");
    check(stock()==4,"Ticket desde la interfaz");
    click("Consultar");
    if(argc>1) window->grabWindow().save(QString::fromLocal8Bit(argv[1])+"sales.png");
    const QString search="ID del ticket, producto vendido o devuelto";
    fill(search,"#3");
    click("Venta · #3 · Café");
    check(findItem(window->contentItem(),"Imprimir"),"Botón de impresión");
    printing.setEnabled(false);
    check(!findItem(window->contentItem(),"Imprimir") && !printing.print({},{}).isEmpty(),"Revocar impresión");
    if(argc>1) window->grabWindow().save(QString::fromLocal8Bit(argv[1])+"lines.png");
    click("Café");
    click("Devolución");
    check(stock()==5,"Devolución desde la interfaz");
    click("Cerrar");
    check(findItem(window->contentItem(),search,true)->property("text")=="#3","Conservar la búsqueda");
    check(!findItem(window->contentItem(),"Venta · #2 · Café"),"Filtro por ticket");
    fill(search,"CAFÉ");
    click("Devolución · #3 · Café");
    check(!findItem(window->contentItem(),"Café")->isEnabled(),"Devolución de solo lectura");
    click("Cerrar");
    fill(search,"Pan");
    click("Cambio · #2 · Café → Pan");
    click("Cerrar");
    check(store.operations().size()==6,"Separar ventas, devoluciones y cambios");
    window->setProperty("page",1);
    click("Café");
    const auto original=store.products().first();
    click("Desactivar");
    click("Desactivar");
    send("Cobrar",ticket,false);
    check(store.products().size()==2 && stock()==5,"Desactivación lógica");
    click("Reactivar");
    click("Cancelar");
    check(!store.products().first().toMap()["active"].toBool(),"Cancelar reactivación");
    click("Reactivar");
    click("Reactivar");
    check(store.products().first()==original && store.products().size()==2,"Reactivar sin alterar el producto");
    check(store.events().first().toMap()["action"]=="Reactivar","Registro de reactivación");
    send("Reactivar",{{"id",1}},false);
    window->setProperty("page",0);
    click("Venta");
    click("Registro rápido");
    fill("Descripción","Té");
    fill("Precio en pesos","900");
    click("Registrar");
    check(store.products().size()==3,"Registro rápido en caja");
    click("Cancelar venta");
    click("Cancelar venta");
    check(store.sales().size()==4,"Cancelar desde caja");
    window->setProperty("page",1);
    click("Té");
    click("Modificar");
    fill("Código de barras (opcional)","TE");
    click("Modificar");
    check(store.products().last().toMap()["code"]=="TE","Regularización");
    click("Registrar entrada");
    fill("Unidades","12");
    click("Registrar entrada");
    check(store.products().last().toMap()["stock"]==12,"Entrada");
    window->setProperty("page",0);
    click("Café");
    click("Cobrar");
    click("Cobrar");
    check(stock()==4,"Venta tras reactivar");
    window->setProperty("page",1);
    click("Registrar producto");
    fill("Descripción","Zumo");
    fill("Precio en pesos","2000");
    click("Registrar");
    const auto juice=store.products().last().toMap();
    check(juice["name"]=="Zumo" && juice["code"].toString().isEmpty() && juice["id"].toInt()>3,
          "Alta sin código con ID automático");
    click("Té");
    click("Modificar");
    fill("Código de barras (opcional)","   ");
    click("Modificar");
    check(store.products().at(2).toMap()["code"].toString().isEmpty(),"Quitar código");
    send("Modificar",{{"id",2},{"name","Pan"},{"price",1500},{"code",""}});
    send("Modificar",{{"id",juice["id"]},{"name","Zumo"},{"price",2000},{"code","abc"}},false);
    check(store.products().last().toMap()==juice,"Unicidad de código");
    window->setProperty("page",0);
    click("Zumo");
    click("Cobrar");
    click("Cobrar");
    check(store.lines(store.sales().first().toMap()["id"].toInt()).first().toMap()["product"]==juice["id"],
          "Venta por ID interno sin código");
    window->setProperty("page",4);
    click("Oscuro");
    auto choose=[&](const char *name,int index) {
        auto selector=window->findChild<QObject*>(name);
        check(selector && QMetaObject::invokeMethod(selector,"activated",Q_ARG(int,index)),name);
        app.processEvents();
        app.processEvents();
        check(selector->property("currentIndex").toInt()==index,name);
    };
    for (const auto &accent : {"Azul","Verde","Naranja","Rosa","Violeta"}) click(accent);
    for (int i=0;i<=4;++i) choose("transparency",i);
    choose("transparency",3);
    for (int i=0;i<=8;++i) {
        choose("fontScale",i);
        check(window->property("scaledSize").toInt()==20+5*i,"Escala relativa");
        window->setProperty("page",1);
        app.processEvents();
        auto *product=findItem(window->contentItem(),"Café");
        check(product,"Producto visible en Inventario");
        auto *title=namedItem(product,"entryTitle");
        auto *price=namedItem(product,"entryDetail");
        check(title && price,"Nombre y precio del producto");
        const int titleSize=title->property("font").value<QFont>().pixelSize();
        const int priceSize=price->property("font").value<QFont>().pixelSize();
        check(titleSize==20+2*i && titleSize<window->property("headingSize").toInt(),
              "El nombre debe conservar la jerarquía de la lista");
        check(priceSize<titleSize && priceSize*4>=titleSize*3,"Proporción del precio");
        if(argc>1 && i==3) {
            window->resize(1200,720);
            app.processEvents();
            window->grabWindow().save(QString::fromLocal8Bit(argv[1])+"inventory.png");
            window->resize(780,540);
        }
        window->setProperty("page",4);
        app.processEvents();
        if(argc>1 && (i==0 || i==4 || i==8)) {
            window->resize(1100,720);
            window->setProperty("page",0);
            app.processEvents();
            window->grabWindow().save(QString::fromLocal8Bit(argv[1])+"desk"+QString::number(i)+".png");
            window->setProperty("page",4);
            window->resize(780,540);
            app.processEvents();
        }
        auto image=window->grabWindow();
        if(argc>1) image.save(QString::fromLocal8Bit(argv[1])+"level"+QString::number(i)+".png");
        for(int j=0;j<menu.size();++j) {
            auto *label=namedItem(window->contentItem(),"menuTitle"+QString::number(j));
            check(label && label->property("font").value<QFont>().pixelSize()==20+2*i,"Escala de "+menu[j]);
        }
    }
    check(window->property("scaledSize").toInt()==60,"Escala máxima");
    if(argc>1) window->grabWindow().save(QString::fromLocal8Bit(argv[1])+"scale.png");
    check(window->property("font").value<QFont>().pixelSize()==20,"Tamaño de fuente");
    const QStringList labels{"Nombre comercial","NIT","Dirección","Teléfono","Correo electrónico"};
    const QStringList values{"Tienda Ñ","00123-4","Calle 1 # 2","+57 0123","tienda@example.org"};
    click("Configurar");
    fill("Correo electrónico","invalido");
    click("Guardar");
    for (int i=0; i<labels.size(); ++i) fill(labels[i],values[i]);
    if(argc>1) window->grabWindow().save(QString::fromLocal8Bit(argv[1])+"modal.png");
    click("Guardar");
    click("Editar información");
    for (const auto &label: labels) fill(label,"Descartar");
    click("Cancelar");
    if(argc>1) window->grabWindow().save(QString::fromLocal8Bit(argv[1])+"dark.png");

    delete window;
    QSettings saved;
    saved.sync();
    check(saved.value("tint").toInt()==4 && saved.value("transparency").toInt()==75,"Acento y transparencia");
    check(saved.value("zoomIndex").toInt()==8,"Escala guardada");
    check(saved.value("Negocio/nit").toString()==values[1],"NIT persistido");
    engine.load(QUrl("qrc:/qt/qml/nexo/Main.qml"));
    window=qobject_cast<QQuickWindow*>(engine.rootObjects().last());
    window->setProperty("page",4);
    check(window->property("scaledSize").toInt()==60,"Fuente al reabrir");
    click("Editar información");
    for (int i=0; i<labels.size(); ++i) {
        auto field=findItem(window->contentItem(),labels[i],true);
        check(field && field->property("text").toString()==values[i],"Persistencia de "+labels[i]);
    }
    click("Cancelar");
    check(window->property("card").value<QColor>()==QColor("#2c2c2e"),"Modo oscuro");
    click("Claro");
    choose("fontScale",0);
    check(window->property("scaledSize").toInt()==20,"Fuente mínima");
    check(window->property("card").value<QColor>()==QColor("#ffffff"),"Modo claro");
    window->setProperty("page",5);
    click("Marcar como leídas");
    check(window->property("unread").toInt()==0,"Lectura");
}
