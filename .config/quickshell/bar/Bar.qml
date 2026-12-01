import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../config"

// Top bar: left has temp, wifi and windows; center workspaces; right has tray and status modules
PanelWindow {
    implicitHeight: Config.bar.height
    color: Theme.background

    anchors.top: true
    anchors.left: true
    anchors.right: true

    property int horizontalPadding: Config.bar.horizontalPadding
    property int sectionsSpacing: Config.bar.sectionsSpacing

    Item {
        anchors.fill: parent
        anchors.leftMargin: horizontalPadding
        anchors.rightMargin: horizontalPadding

        // --- Left section ---
        RowLayout {
            id: leftSection
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: sectionsSpacing

            CpuTemp {}
            Wifi {}
            WorkspaceWindows {}
        }

        // --- Center section ---
        RowLayout {
            id: centerSection
            anchors.centerIn: parent
            spacing: sectionsSpacing

            Workspaces {}
        }

        // --- Right section ---
        RowLayout {
            id: rightSection
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: sectionsSpacing

            SystemTray {}

            Microphone {}
            Bluetooth {}
            Battery {}
            DateTime {}
            Notifications {}
        }
    }
}
