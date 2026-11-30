import Quickshell
import QtQuick

// Fills its parent with a pointing cursor. On click, a button runs its
// *Command (through `sh -c`) when set, then emits its *Clicked signal for
// in-QML actions:
//
//   ClickArea { leftCommand: "kitty -e btop" }
//   ClickArea { onLeftClicked: calendar.visible = !calendar.visible }
MouseArea {
    id: root

    property string leftCommand: ""
    property string rightCommand: ""
    property string middleCommand: ""

    signal leftClicked()
    signal rightClicked()
    signal middleClicked()

    function run(command) {
        if (command) Quickshell.execDetached(["sh", "-c", command])
    }

    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

    onClicked: mouse => {
        if (mouse.button === Qt.RightButton) {
            root.run(root.rightCommand)
            root.rightClicked()
            return
        }
        if (mouse.button === Qt.MiddleButton) {
            root.run(root.middleCommand)
            root.middleClicked()
            return
        }
        root.run(root.leftCommand)
        root.leftClicked()
    }
}
