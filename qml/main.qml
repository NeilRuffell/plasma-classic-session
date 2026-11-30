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
    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    property Item menuAnchor: null
    implicitWidth: fullRepresentationItem ? fullRepresentationItem.implicitWidth : 24
    implicitHeight: fullRepresentationItem ? fullRepresentationItem.implicitHeight : 24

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

    fullRepresentation: Item {
        id: panelContent
        readonly property int dividerSlot: 5
        readonly property bool rtl: Qt.application.layoutDirection === Qt.RightToLeft
        implicitWidth: heading.implicitWidth + (root.vertical ? 0 : dividerSlot)
        implicitHeight: heading.implicitHeight + (root.vertical ? dividerSlot : 0)

        SystemPalette {
            id: dividerPalette
            colorGroup: SystemPalette.Active
        }

        // A distinct, non-interactive divider keeps native menu highlighting
        // and popup anchoring confined to the actual session heading.
        Rectangle {
            width: root.vertical ? Math.max(0, panelContent.width - 6) : 1
            height: root.vertical ? 1 : Math.max(0, panelContent.height - 6)
            x: root.vertical ? 3 : (panelContent.rtl ? panelContent.width - 3 : 2)
            y: root.vertical ? 2 : 3
            color: dividerPalette.mid
        }

        MenuDelegate {
            id: heading
            Component.onCompleted: root.menuAnchor = heading
            x: root.vertical || panelContent.rtl ? 0 : panelContent.dividerSlot
            y: root.vertical ? panelContent.dividerSlot : 0
            width: Math.max(0, panelContent.width - (root.vertical ? 0 : panelContent.dividerSlot))
            height: Math.max(0, panelContent.height - (root.vertical ? panelContent.dividerSlot : 0))
            text: Plasmoid.configuration.showUserName ? Plasmoid.accountName.replace(/&/g, "&&") : ""
            trailingIcon: Plasmoid.configuration.panelIcon || "system-shutdown"
            requestedIconSize: Plasmoid.configuration.panelIconSize
            LayoutMirroring.enabled: panelContent.rtl
            down: Plasmoid.menuOpen
            menuIsOpen: Plasmoid.menuOpen
            onActivated: root.openSessionMenu()
            Accessible.name: i18n("Session Menu")
        }
    }

    Connections {
        target: Plasmoid
        function onActivated() { root.openSessionMenu() }
    }
}
