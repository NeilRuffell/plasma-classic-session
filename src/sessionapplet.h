// SPDX-License-Identifier: GPL-2.0-or-later
#pragma once

#include <Plasma/Applet>
#include <QPointer>
#include <QVariant>

class QMenu;
class QQuickItem;

class SessionApplet : public Plasma::Applet
{
    Q_OBJECT
    Q_PROPERTY(QString accountName READ accountName CONSTANT)
    Q_PROPERTY(bool menuOpen READ menuOpen NOTIFY menuOpenChanged)

public:
    explicit SessionApplet(QObject *parent, const KPluginMetaData &data, const QVariantList &args);
    ~SessionApplet() override;
    QString accountName() const;
    bool menuOpen() const;
    Q_INVOKABLE void openMenu(QQuickItem *anchor, QObject *model, const QVariantList &entries, bool showIcons, int iconSize, int fontPercent);
    Q_INVOKABLE void closeMenu();

Q_SIGNALS:
    void menuOpenChanged();

private:
    QPointer<QMenu> m_menu;
};
