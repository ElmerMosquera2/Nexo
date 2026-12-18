#include "ExtensionesModel.hpp"

#include <QSettings>
#include <algorithm>
#include <memory>

namespace nexo::bridge {

namespace {

std::unique_ptr<QSettings> crearSettingsExt(const QString& archivoSettings) {
    if (!archivoSettings.isEmpty()) {
        return std::make_unique<QSettings>(archivoSettings, QSettings::IniFormat);
    }
    return std::make_unique<QSettings>(QStringLiteral("nexo"), QStringLiteral("nexo"));
}

} // namespace

ExtensionesModel::ExtensionesModel(const QString& archivoSettings, QObject* parent)
    : QAbstractListModel(parent)
    , archivoSettings_(archivoSettings) {
    inicializarCatalogo();
    reconstruirVisibles();
}

void ExtensionesModel::inicializarCatalogo() {
    auto settings = crearSettingsExt(archivoSettings_);

    todas_ = {
        ExtensionInfo{
            QStringLiteral("nexo.facturacion"),
            QStringLiteral("Facturación"),
            QStringLiteral("0.1.0"),
            QStringLiteral("Extensión obligatoria de emisión, consulta, anulación y selección de estilo de facturas comerciales."),
            QStringLiteral("Comercial"),
            QStringLiteral("Nexo"),
            true,
            true,
            true,
            true,
            true
        },
        ExtensionInfo{
            QStringLiteral("nexo.paleta-comandos"),
            QStringLiteral("Paleta de comandos"),
            QStringLiteral("0.1.0"),
            QStringLiteral("Acceso rápido a vistas, tema y ajustes de accesibilidad con Ctrl+K."),
            QStringLiteral("Productividad"),
            QStringLiteral("Nexo Core"),
            true,
            settings->value(QStringLiteral("extensiones/nexo.paleta-comandos"), true).toBool(),
            true,
            true,
            false
        },
        ExtensionInfo{
            QStringLiteral("nexo.atajos-teclado"),
            QStringLiteral("Atajos operativos"),
            QStringLiteral("0.1.0"),
            QStringLiteral("Navegación rápida por módulos y pestañas mediante Ctrl+1…5 y Alt+1…4."),
            QStringLiteral("Productividad"),
            QStringLiteral("Nexo Core"),
            true,
            settings->value(QStringLiteral("extensiones/nexo.atajos-teclado"), true).toBool(),
            true,
            true,
            false
        },
        ExtensionInfo{
            QStringLiteral("nexo.exportar-csv"),
            QStringLiteral("Exportación CSV"),
            QStringLiteral("0.1.0-propuesta"),
            QStringLiteral("Exportación de catálogo de inventario e historial general a archivos CSV (próximamente)."),
            QStringLiteral("Reportes"),
            QStringLiteral("Nexo"),
            false,
            false,
            false,
            false,
            false
        }
    };
}

int ExtensionesModel::rowCount(const QModelIndex& parent) const {
    if (parent.isValid()) return 0;
    return static_cast<int>(visibles_.size());
}

QVariant ExtensionesModel::data(const QModelIndex& index, int role) const {
    if (!index.isValid() || index.row() < 0 || static_cast<size_t>(index.row()) >= visibles_.size()) {
        return {};
    }
    const auto& ext = todas_[visibles_[static_cast<size_t>(index.row())]];
    switch (role) {
        case IdRole: return ext.id;
        case NombreRole: return ext.nombre;
        case VersionRole: return ext.version;
        case DescripcionRole: return ext.descripcion;
        case CategoriaRole: return ext.categoria;
        case AutorRole: return ext.autor;
        case InstaladaRole: return ext.instalada;
        case ActivaRole: return ext.activa;
        case IntegradaRole: return ext.esIntegrada;
        case DisponibleRole: return ext.disponible;
        case ObligatoriaRole: return ext.obligatoria;
        default: return {};
    }
}

QHash<int, QByteArray> ExtensionesModel::roleNames() const {
    return {
        {IdRole, "extId"},
        {NombreRole, "nombre"},
        {VersionRole, "version"},
        {DescripcionRole, "descripcion"},
        {CategoriaRole, "categoria"},
        {AutorRole, "autor"},
        {InstaladaRole, "instalada"},
        {ActivaRole, "activa"},
        {IntegradaRole, "esIntegrada"},
        {DisponibleRole, "disponible"},
        {ObligatoriaRole, "obligatoria"}
    };
}

int ExtensionesModel::filtroVista() const { return filtroVista_; }
void ExtensionesModel::setFiltroVista(int valor) {
    const int clamped = std::clamp(valor, 0, 2);
    if (filtroVista_ == clamped) return;
    beginResetModel();
    filtroVista_ = clamped;
    reconstruirVisibles();
    endResetModel();
    emit filtroChanged();
}

QString ExtensionesModel::terminoBusqueda() const { return terminoBusqueda_; }
void ExtensionesModel::setTerminoBusqueda(const QString& termino) {
    if (terminoBusqueda_ == termino) return;
    beginResetModel();
    terminoBusqueda_ = termino;
    reconstruirVisibles();
    endResetModel();
    emit filtroChanged();
}

int ExtensionesModel::instaladasCount() const {
    int count = 0;
    for (const auto& ext : todas_) {
        if (ext.instalada) ++count;
    }
    return count;
}

int ExtensionesModel::activasCount() const {
    int count = 0;
    for (const auto& ext : todas_) {
        if (ext.instalada && ext.activa) ++count;
    }
    return count;
}

void ExtensionesModel::alternarActiva(const QString& id) {
    for (size_t i = 0; i < todas_.size(); ++i) {
        if (todas_[i].id == id) {
            if (!todas_[i].instalada || !todas_[i].disponible || todas_[i].obligatoria) {
                return;
            }
            todas_[i].activa = !todas_[i].activa;
            guardarEstado(todas_[i].id, todas_[i].activa);

            beginResetModel();
            reconstruirVisibles();
            endResetModel();

            emit contadoresChanged();
            const QString estado = todas_[i].activa ? QStringLiteral("activada") : QStringLiteral("desactivada");
            emit extensionActualizada(QStringLiteral("Extensión ") + todas_[i].nombre + QStringLiteral(" ") + estado);
            return;
        }
    }
}

void ExtensionesModel::guardarEstado(const QString& id, bool activa) {
    auto settings = crearSettingsExt(archivoSettings_);
    settings->setValue(QStringLiteral("extensiones/") + id, activa);
    settings->sync();
}

void ExtensionesModel::reconstruirVisibles() {
    visibles_.clear();
    const QString q = terminoBusqueda_.trimmed().toLower();
    for (size_t i = 0; i < todas_.size(); ++i) {
        const auto& ext = todas_[i];
        bool pasaVista = false;
        if (filtroVista_ == 0) {
            pasaVista = ext.instalada;
        } else if (filtroVista_ == 1) {
            pasaVista = ext.instalada && ext.activa;
        } else {
            pasaVista = !ext.instalada;
        }
        if (!pasaVista) continue;

        if (!q.isEmpty()) {
            const QString texto = (ext.nombre + " " + ext.id + " " + ext.descripcion + " " + ext.categoria).toLower();
            if (!texto.contains(q)) continue;
        }
        visibles_.push_back(i);
    }
}

} // namespace nexo::bridge
