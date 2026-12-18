#include "NotificacionesModel.hpp"

#include <QTime>

namespace nexo::bridge {

NotificacionesModel::NotificacionesModel(QObject* parent)
    : QAbstractListModel(parent) {}

int NotificacionesModel::rowCount(const QModelIndex& parent) const {
    if (parent.isValid()) {
        return 0;
    }
    return static_cast<int>(visibles_.size());
}

QVariant NotificacionesModel::data(const QModelIndex& index, int role) const {
    if (!index.isValid() || index.row() < 0 || static_cast<size_t>(index.row()) >= visibles_.size()) {
        return {};
    }

    // Orden cronológico inverso: la entrada más reciente se muestra en la fila 0
    const size_t idxReal = visibles_[visibles_.size() - 1 - static_cast<size_t>(index.row())];
    const auto& notif = todas_[idxReal];
    switch (role) {
        case NivelRole: return notif.nivel;
        case ModuloRole: return notif.modulo;
        case MensajeRole: return notif.mensaje;
        case HoraRole: return notif.hora;
        case LeidaRole: return notif.leida;
        default: return {};
    }
}

QHash<int, QByteArray> NotificacionesModel::roleNames() const {
    return {
        {NivelRole, "nivel"},
        {ModuloRole, "modulo"},
        {MensajeRole, "mensaje"},
        {HoraRole, "hora"},
        {LeidaRole, "leida"}
    };
}

int NotificacionesModel::noLeidas() const {
    return noLeidas_;
}

int NotificacionesModel::erroresNoLeidos() const {
    return erroresNoLeidos_;
}

bool NotificacionesModel::tieneErroresNoLeidos() const {
    return erroresNoLeidos_ > 0;
}

int NotificacionesModel::totalCount() const {
    return static_cast<int>(todas_.size());
}

int NotificacionesModel::erroresCount() const {
    return erroresCount_;
}

bool NotificacionesModel::soloErrores() const {
    return soloErrores_;
}

void NotificacionesModel::setSoloErrores(bool valor) {
    if (soloErrores_ == valor) {
        return;
    }
    beginResetModel();
    soloErrores_ = valor;
    reconstruirVisibles();
    endResetModel();
    emit soloErroresChanged();
}

QString NotificacionesModel::formatearConfirmacion(const QString& idOperacion) {
    if (idOperacion.startsWith(QStringLiteral("VENTA-"))) {
        return QStringLiteral("Venta cobrada · ") + idOperacion;
    }
    if (idOperacion.startsWith(QStringLiteral("DEVOLUCION-"))) {
        return QStringLiteral("Devolución registrada · ") + idOperacion;
    }
    if (idOperacion.startsWith(QStringLiteral("CONSULTA-"))) {
        return QStringLiteral("Consulta registrada · ") + idOperacion;
    }
    if (idOperacion.startsWith(QStringLiteral("INGRESO-"))) {
        return QStringLiteral("Ingreso registrado · ") + idOperacion;
    }
    if (idOperacion.startsWith(QStringLiteral("ACTUALIZACION-"))) {
        return QStringLiteral("Actualización registrada · ") + idOperacion;
    }
    if (idOperacion.startsWith(QStringLiteral("FACTURA-"))) {
        return QStringLiteral("Factura emitida · ") + idOperacion;
    }
    if (idOperacion.startsWith(QStringLiteral("ANULACION-"))) {
        return QStringLiteral("Factura anulada · ") + idOperacion;
    }
    return QStringLiteral("Operación confirmada · ") + idOperacion;
}

void NotificacionesModel::registrarConfirmacion(const QString& modulo, const QString& idOperacion) {
    Notificacion notif;
    notif.nivel = QStringLiteral("Exito");
    notif.modulo = modulo;
    notif.mensaje = formatearConfirmacion(idOperacion);
    notif.hora = QTime::currentTime().toString(QStringLiteral("HH:mm:ss"));
    notif.leida = false;
    agregarNotificacion(std::move(notif));
}

void NotificacionesModel::registrarInfo(const QString& modulo, const QString& mensaje) {
    Notificacion notif;
    notif.nivel = QStringLiteral("Exito");
    notif.modulo = modulo;
    notif.mensaje = mensaje;
    notif.hora = QTime::currentTime().toString(QStringLiteral("HH:mm:ss"));
    notif.leida = false;
    agregarNotificacion(std::move(notif));
}

void NotificacionesModel::registrarError(const QString& modulo, const QString& mensaje) {
    Notificacion notif;
    notif.nivel = QStringLiteral("Error");
    notif.modulo = modulo;
    notif.mensaje = mensaje;
    notif.hora = QTime::currentTime().toString(QStringLiteral("HH:mm:ss"));
    notif.leida = false;
    agregarNotificacion(std::move(notif));
}

void NotificacionesModel::agregarNotificacion(Notificacion notif) {
    const bool esError = notif.nivel == QStringLiteral("Error");
    const bool visible = !soloErrores_ || esError;
    const QString nivel = notif.nivel;
    const QString modulo = notif.modulo;
    const QString mensaje = notif.mensaje;

    const size_t idxNuevo = todas_.size();
    todas_.push_back(std::move(notif));

    ++noLeidas_;
    if (esError) {
        ++erroresCount_;
        ++erroresNoLeidos_;
    }

    if (visible) {
        beginInsertRows(QModelIndex(), 0, 0);
        visibles_.push_back(idxNuevo);
        endInsertRows();
    }

    emit contadoresChanged();
    emit notificacionRecibida(nivel, modulo, mensaje);
}

void NotificacionesModel::marcarTodasLeidas() {
    if (noLeidas_ == 0 && erroresNoLeidos_ == 0) {
        return;
    }

    for (auto& notif : todas_) {
        notif.leida = true;
    }
    noLeidas_ = 0;
    erroresNoLeidos_ = 0;

    if (!visibles_.empty()) {
        emit dataChanged(
            index(0),
            index(static_cast<int>(visibles_.size()) - 1),
            {LeidaRole}
        );
    }
    emit contadoresChanged();
}

void NotificacionesModel::limpiar() {
    if (todas_.empty()) {
        return;
    }

    beginResetModel();
    todas_.clear();
    visibles_.clear();
    noLeidas_ = 0;
    erroresNoLeidos_ = 0;
    erroresCount_ = 0;
    endResetModel();

    emit contadoresChanged();
}

void NotificacionesModel::reconstruirVisibles() {
    visibles_.clear();
    visibles_.reserve(todas_.size());
    for (size_t i = 0; i < todas_.size(); ++i) {
        if (!soloErrores_ || todas_[i].nivel == QStringLiteral("Error")) {
            visibles_.push_back(i);
        }
    }
}

} // namespace nexo::bridge
