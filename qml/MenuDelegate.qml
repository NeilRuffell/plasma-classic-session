/*
 * SPDX-FileCopyrightText: 2020 Carson Black <uhhadd@gmail.com>
 *
 * SPDX-License-Identifier: GPL-2.0-or-later
 */

import QtQuick
import QtQuick.Controls

import org.kde.kirigami as Kirigami
import org.kde.qqc2desktopstyle.private as StylePrivate

AbstractButton {
    id: controlRoot

    property bool menuIsOpen: false
    property string trailingIcon: ""
    property int requestedIconSize: 0

    signal activated()

    // Preserve the native QMenu press and mouse-grab switching lifecycle.
    hoverEnabled: true
    onPressed: activated()

    enum State {
        Rest,
        Hover,
        Down
    }

    readonly property int menuState: {
        if (down) {
            return MenuDelegate.State.Down;
        } else if (hovered && !menuIsOpen) {
            return MenuDelegate.State.Hover;
        }
        return MenuDelegate.State.Rest;
    }

    Kirigami.MnemonicData.controlType: Kirigami.MnemonicData.SecondaryControl
    Kirigami.MnemonicData.label: text

    // The Plasma shell's Kirigami theme can have a different palette from
    // Qt Widgets. Supply the application palette's menu-relevant roles to
    // the desktop-style bridge without changing the panel's own theme.
    SystemPalette {
        id: applicationPalette
        colorGroup: SystemPalette.Active
    }

    SystemPalette {
        id: disabledPalette
        colorGroup: SystemPalette.Disabled
    }

    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.Window
    Kirigami.Theme.textColor: enabled ? applicationPalette.windowText : disabledPalette.windowText
    Kirigami.Theme.backgroundColor: applicationPalette.window
    Kirigami.Theme.highlightColor: applicationPalette.highlight
    Kirigami.Theme.highlightedTextColor: applicationPalette.highlightedText
    Kirigami.Theme.disabledTextColor: disabledPalette.windowText

    // Use the font and CT_MenuBarItem size hint supplied by the active
    // application style, not Plasma's menubar SVG margins.
    font: nativeItem.font
    implicitWidth: nativeItem.implicitWidth
    implicitHeight: nativeItem.implicitHeight
    padding: 0
    spacing: 0

    TextMetrics {
        id: labelMetrics
        font: nativeItem.font
        text: controlRoot.Kirigami.MnemonicData.plainTextLabel + controlRoot.iconTextSuffix
    }

    TextMetrics {
        id: iconSpaceMetrics
        font: nativeItem.font
        text: "\u00a0"
    }

    FontMetrics {
        id: menuFontMetrics
        font: nativeItem.font
    }

    readonly property real panelIconSize: requestedIconSize > 0
        ? requestedIconSize : Kirigami.Units.iconSizes.sizeForLabels
    readonly property real panelIconSpace: trailingIcon.length > 0
        ? panelIconSize + (controlRoot.Kirigami.MnemonicData.plainTextLabel.length > 0
            ? Math.max(2, Math.round(iconSpaceMetrics.advanceWidth / 2)) : 0)
        : 0

    // Reserve the trailing icon in the native text layout. The direction
    // mark preceding the label keeps the slot at its logical trailing edge.
    readonly property string iconTextSuffix: panelIconSpace > 0
        ? "\u00a0".repeat(Math.ceil(panelIconSpace / Math.max(1, iconSpaceMetrics.advanceWidth)))
        : ""

    Accessible.description: i18nc("@info:usagetip", "Open a menu")

    background: StylePrivate.StyleItem {
        id: nativeItem
        control: controlRoot
        elementType: "menubaritem"
        text: (controlRoot.mirrored ? "\u200f" : "\u200e")
            + controlRoot.Kirigami.MnemonicData.mnemonicLabel + controlRoot.iconTextSuffix
        hints: ({ "showUnderlined": controlRoot.Kirigami.MnemonicData.active })
        active: true
        enabled: controlRoot.enabled
        hover: controlRoot.menuState === MenuDelegate.State.Hover
        selected: controlRoot.menuState !== MenuDelegate.State.Rest
        sunken: controlRoot.menuState === MenuDelegate.State.Down

        // Include the trailing icon reservation only once in the native size hint.
        contentWidth: Math.ceil(labelMetrics.advanceWidth)
        contentHeight: Math.ceil(Math.max(menuFontMetrics.height,
            controlRoot.panelIconSpace > 0 ? controlRoot.panelIconSize : 0))
    }

    // The native StyleItem paints the entire heading and its text. This
    // overlay adds only the session icon, never a second label.
    contentItem: Item {
        Kirigami.Icon {
            id: menuIcon
            visible: controlRoot.trailingIcon.length > 0
            source: controlRoot.trailingIcon
            width: controlRoot.panelIconSize
            height: width
            anchors.verticalCenter: parent.verticalCenter

            readonly property real nativeMargin: Math.max(0,
                (nativeItem.implicitWidth - nativeItem.contentWidth) / 2)
            x: controlRoot.mirrored
                ? nativeMargin
                : parent.width - width - nativeMargin
        }
    }
}
