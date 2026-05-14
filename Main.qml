import QtQuick
import QtQuick.Window

Window {
    width: Screen.width
    height: Screen.height
    visible: true

    Text {
        id: helloText

        x: 50
        y: 50
        font.pixelSize: 32
        text: "Hello reMarkable!"
    }

    MouseArea {
        anchors.fill: parent

        onPressed: {
            helloText.visible = !helloText.visible
        }
    }
}
