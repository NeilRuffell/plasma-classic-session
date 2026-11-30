// SPDX-License-Identifier: GPL-2.0-or-later
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.kicker as Kicker
import plasma.applet.org.local.plasma.classicsession

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Layout.fillWidth: false
    Layout.fillHeight: false
    Layout.minimumWidth: implicitWidth
    Layout.preferredWidth: implicitWidth
    Layout.maximumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    Layout.preferredHeight: implicitHeight
    Layout.maximumHeight: implicitHeight
    property Item menuAnchor: null
    implicitWidth: menuAnchor ? menuAnchor.implicitWidth : 24
    implicitHeight: menuAnchor ? menuAnchor.implicitHeight : 24

    Plasmoid.status: Plasmoid.menuOpen ? PlasmaCore.Types.NeedsAttentionStatus : PlasmaCore.Types.ActiveStatus

    Kicker.SystemModel {
        id: sessionModel
        onCountChanged: Plasmoid.closeMenu()
    }

    function openSessionMenu() {
        const entries = []
        for (let row = 0; row < sessionModel.count; ++row) {
            entries.push({
                row: row,
                text: sessionModel.labelForRow(row),
                icon: sessionModel.data(sessionModel.index(row, 0), Qt.DecorationRole)
            })
        }
        if (menuAnchor) Plasmoid.openMenu(menuAnchor, sessionModel, entries, Plasmoid.configuration.showMenuIcons,
                                         Plasmoid.configuration.menuIconSize, Plasmoid.configuration.menuFontPercent)
    }

    fullRepresentation: MenuDelegate {
        id: heading
        Component.onCompleted: root.menuAnchor = heading
        text: Plasmoid.configuration.showUserName ? Plasmoid.accountName.replace(/&/g, "&&") : ""
        leadingIcon: Plasmoid.configuration.panelIcon || "system-shutdown"
        requestedIconSize: Plasmoid.configuration.panelIconSize
        down: Plasmoid.menuOpen
        menuIsOpen: Plasmoid.menuOpen
        onActivated: root.openSessionMenu()
        Accessible.name: i18n("Session Menu")
    }

    Connections {
        target: Plasmoid
        function onActivated() { root.openSessionMenu() }
    }
}
