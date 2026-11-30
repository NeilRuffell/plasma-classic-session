import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.iconthemes as KIconThemes
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: root
    property alias cfg_showUserName: userName.checked
    property alias cfg_panelIcon: iconName.text
    property alias cfg_showMenuIcons: menuIcons.checked
    property int cfg_panelIconSize: 0
    property int cfg_menuIconSize: 0
    property int cfg_menuFontPercent: 100
    readonly property var iconSizes: [0, 16, 22, 24, 32]

    QQC2.CheckBox {
        id: userName
        text: i18n("Show account name")
    }
    RowLayout {
        Kirigami.FormData.label: i18n("Panel icon:")
        Kirigami.Icon {
            source: iconName.text || "system-shutdown"
            implicitWidth: Kirigami.Units.iconSizes.medium
            implicitHeight: implicitWidth
        }
        QQC2.TextField {
            id: iconName
            Layout.fillWidth: true
            placeholderText: "system-shutdown"
        }
        QQC2.Button {
            text: i18n("Choose…")
            onClicked: iconDialog.open()
        }
    }
    KIconThemes.IconDialog {
        id: iconDialog
        onAccepted: {
            if (iconDialog.iconName !== "") root.cfg_panelIcon = iconDialog.iconName
        }
    }
    QQC2.ComboBox {
        Kirigami.FormData.label: i18n("Panel icon size:")
        model: root.iconSizes.map(size => size === 0 ? i18n("Default") : i18n("%1 px", size))
        currentIndex: Math.max(0, root.iconSizes.indexOf(root.cfg_panelIconSize))
        onActivated: root.cfg_panelIconSize = root.iconSizes[currentIndex]
    }
    QQC2.CheckBox {
        id: menuIcons
        text: i18n("Show icons in session menu")
    }
    QQC2.ComboBox {
        Kirigami.FormData.label: i18n("Dropdown icon size:")
        enabled: menuIcons.checked
        model: root.iconSizes.map(size => size === 0 ? i18n("Default") : i18n("%1 px", size))
        currentIndex: Math.max(0, root.iconSizes.indexOf(root.cfg_menuIconSize))
        onActivated: root.cfg_menuIconSize = root.iconSizes[currentIndex]
    }
    QQC2.ComboBox {
        Kirigami.FormData.label: i18n("Dropdown font size:")
        readonly property var percentages: [100, 110, 125, 150]
        model: percentages.map(value => value === 100 ? i18n("System default (100%)") : i18n("%1%", value))
        currentIndex: Math.max(0, percentages.indexOf(root.cfg_menuFontPercent))
        onActivated: root.cfg_menuFontPercent = percentages[currentIndex]
    }
}
