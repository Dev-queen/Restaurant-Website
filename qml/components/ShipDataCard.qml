import QtQuick
import QtQuick.Layouts

Rectangle {
    id: card
    width: 150
    height: 80
    radius: 10
    color: "#ffffff"
    border.color: "#cbd5e1"

    property string title: ""
    property string value: ""

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 4

        Text {
            text: card.title
            font.pixelSize: 12
            color: "#64748b"
            font.bold: true
        }

        Text {
            text: card.value
            font.pixelSize: 20
            font.bold: true
            color: "#0f172a"
        }
    }
}