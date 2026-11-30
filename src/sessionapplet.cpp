// SPDX-License-Identifier: GPL-2.0-or-later
#include "sessionapplet.h"

#include <KPluginMetaData>
#include <KUser>
#include <QAction>
#include <QApplication>
#include <QCoreApplication>
#include <QEvent>
#include <QFont>
#include <QStyle>
#include <QAbstractItemModel>
#include <QPersistentModelIndex>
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

void SessionApplet::openMenu(QQuickItem *anchor, QObject *model, const QVariantList &entries, bool showIcons, int iconSize, int fontPercent)
{
    if (!anchor || !anchor->window() || !anchor->window()->screen() || !model || !m_menu) return;
    if (m_menu->isVisible()) return;

    m_menu->clear();
    iconSize = iconSize >= 8 && iconSize <= 64 ? iconSize : 0;
    fontPercent = qBound(100, fontPercent, 200);
    if (m_menu->property("menuIconSize").toInt() != iconSize) {
        m_menu->setStyleSheet(QString());
        m_menu->setProperty("menuIconSize", iconSize);
        QEvent change(QEvent::StyleChange);
        QCoreApplication::sendEvent(m_menu.data(), &change);
        if (iconSize > 0 && m_menu->style()->pixelMetric(QStyle::PM_SmallIconSize, nullptr, m_menu.data()) != iconSize) {
            m_menu->setStyleSheet(QStringLiteral("QMenu { icon-size: %1px; }").arg(iconSize));
        }
    }
    if (fontPercent == 100) {
        m_menu->setFont(QFont());
    } else {
        QFont font = QApplication::font("QMenu");
        const qreal factor = fontPercent / 100.0;
        if (font.pointSizeF() > 0) font.setPointSizeF(font.pointSizeF() * factor);
        else if (font.pixelSize() > 0) font.setPixelSize(qMax(1, qRound(font.pixelSize() * factor)));
        m_menu->setFont(font);
    }
    const QPointer<QObject> guard(model);
    auto *source = qobject_cast<QAbstractItemModel *>(model);
    if (!source) return;
    const auto roles = source->roleNames();
    const int groupRole = roles.key(QByteArrayLiteral("group"), -1);
    const int disabledRole = roles.key(QByteArrayLiteral("disabled"), -1);
    QString previousGroup;
    connect(source, &QAbstractItemModel::modelAboutToBeReset, this, &SessionApplet::closeMenu, Qt::UniqueConnection);
    connect(source, &QAbstractItemModel::rowsAboutToBeRemoved, this, &SessionApplet::closeMenu, Qt::UniqueConnection);
    for (const QVariant &entry : entries) {
        const QVariantMap item = entry.toMap();
        QString text = item.value(QStringLiteral("text")).toString();
        if (text.trimmed().isEmpty()) {
            if (!m_menu->isEmpty() && !m_menu->actions().constLast()->isSeparator())
                m_menu->addSeparator();
            continue;
        }
        const QModelIndex index = source->index(item.value(QStringLiteral("row")).toInt(), 0);
        if (!index.isValid()) continue;
        const QString group = groupRole >= 0 ? index.data(groupRole).toString() : QString();
        if (!previousGroup.isEmpty() && !group.isEmpty() && previousGroup != group
            && !m_menu->isEmpty() && !m_menu->actions().constLast()->isSeparator()) {
            m_menu->addSeparator();
        }
        previousGroup = group;
        text.replace(QLatin1Char('&'), QStringLiteral("&&"));
        QAction *action = m_menu->addAction(text);
        if (disabledRole >= 0) action->setEnabled(!index.data(disabledRole).toBool());
        const QVariant icon = item.value(QStringLiteral("icon"));
        if (showIcons) {
            action->setIcon(icon.canConvert<QIcon>() ? icon.value<QIcon>() : QIcon::fromTheme(icon.toString()));
        }
        const QPersistentModelIndex persistent(index);
        connect(action, &QAction::triggered, this, [guard, persistent, disabledRole] {
            if (!guard || !persistent.isValid() || (disabledRole >= 0 && persistent.data(disabledRole).toBool())) return;
            bool triggered = false;
            QMetaObject::invokeMethod(guard.data(), "trigger", Qt::DirectConnection,
                                      Q_RETURN_ARG(bool, triggered),
                                      Q_ARG(int, persistent.row()),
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
