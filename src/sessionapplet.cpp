// SPDX-License-Identifier: GPL-2.0-or-later
#include "sessionapplet.h"

#include <KPluginMetaData>
#include <KUser>
#include <QAction>
#include <QIcon>
#include <QMenu>
#include <QQuickItem>
#include <QQuickWindow>
#include <QScreen>
#include <QTimer>
#include <QWindow>

SessionApplet::SessionApplet(QObject *parent, const KPluginMetaData &data, const QVariantList &args)
    : Plasma::Applet(parent, data, args)
{
    m_menu = new QMenu;
    connect(m_menu, &QMenu::aboutToShow, this, &SessionApplet::menuOpenChanged);
    connect(m_menu, &QMenu::aboutToHide, this, [this] {
        QTimer::singleShot(0, this, [this] { Q_EMIT menuOpenChanged(); });
    });
}

SessionApplet::~SessionApplet()
{
    delete m_menu.data();
}

QString SessionApplet::accountName() const
{
    const KUser user;
    const QString fullName = user.property(KUser::FullName).toString();
    return fullName.isEmpty() ? user.loginName() : fullName;
}

bool SessionApplet::menuOpen() const
{
    return m_menu && m_menu->isVisible();
}

void SessionApplet::closeMenu()
{
    if (m_menu) m_menu->hide();
}

void SessionApplet::openMenu(QQuickItem *anchor, QObject *model, const QVariantList &entries, bool showIcons)
{
    if (!anchor || !anchor->window() || !anchor->window()->screen() || !model || !m_menu) return;
    if (m_menu->isVisible()) return;

    m_menu->clear();
    const QPointer<QObject> guard(model);
    for (const QVariant &entry : entries) {
        const QVariantMap item = entry.toMap();
        QString text = item.value(QStringLiteral("text")).toString();
        if (text.trimmed().isEmpty()) {
            if (!m_menu->isEmpty() && !m_menu->actions().constLast()->isSeparator())
                m_menu->addSeparator();
            continue;
        }
        text.replace(QLatin1Char('&'), QStringLiteral("&&"));
        QAction *action = m_menu->addAction(text);
        const QVariant icon = item.value(QStringLiteral("icon"));
        if (showIcons) {
            action->setIcon(icon.canConvert<QIcon>() ? icon.value<QIcon>() : QIcon::fromTheme(icon.toString()));
        }
        const int row = item.value(QStringLiteral("row")).toInt();
        connect(action, &QAction::triggered, this, [guard, row] {
            if (!guard) return;
            bool triggered = false;
            QMetaObject::invokeMethod(guard.data(), "trigger", Qt::DirectConnection,
                                      Q_RETURN_ARG(bool, triggered),
                                      Q_ARG(int, row),
                                      Q_ARG(QString, QString()),
                                      Q_ARG(QVariant, QVariant()));
        });
    }
    if (m_menu->isEmpty()) return;

    QQuickWindow *window = anchor->window();
    const QRect available = window->screen()->availableGeometry();
    const QPoint topLeft = window->mapToGlobal(anchor->mapToScene(QPointF()).toPoint());
    const QPoint bottomRight = window->mapToGlobal(anchor->mapToScene(QPointF(anchor->width(), anchor->height())).toPoint());

    Qt::Edges edges;
    const QSize size = m_menu->sizeHint();
    QPoint pos(bottomRight.x() - size.width(), bottomRight.y());
    switch (location()) {
    case Plasma::Types::TopEdge:
        edges = Qt::TopEdge;
        break;
    case Plasma::Types::BottomEdge:
        edges = Qt::BottomEdge;
        pos.setY(topLeft.y() - size.height());
        break;
    case Plasma::Types::LeftEdge:
        edges = Qt::LeftEdge;
        pos = QPoint(bottomRight.x(), topLeft.y());
        break;
    case Plasma::Types::RightEdge:
        edges = Qt::RightEdge;
        pos = QPoint(topLeft.x() - size.width(), topLeft.y());
        break;
    default:
        break;
    }
    m_menu->setProperty("_breeze_menu_seamless_edges", QVariant::fromValue(edges));
    pos.setX(qBound(available.left(), pos.x(), qMax(available.left(), available.right() - size.width() + 1)));
    pos.setY(qBound(available.top(), pos.y(), qMax(available.top(), available.bottom() - size.height() + 1)));

    QTimer::singleShot(0, anchor, [anchor] {
        if (anchor->window() && anchor->window()->mouseGrabberItem())
            anchor->window()->mouseGrabberItem()->ungrabMouse();
    });
    m_menu->winId();
    m_menu->windowHandle()->setTransientParent(window);
    m_menu->popup(pos);
    Q_EMIT menuOpenChanged();
}

K_PLUGIN_CLASS_WITH_JSON(SessionApplet, "../metadata.json")
#include "sessionapplet.moc"
#include "moc_sessionapplet.cpp"
