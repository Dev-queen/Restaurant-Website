import QtQuick
import QtQuick.Controls
import Esri.display_s57_chart 1.0
import PlaceableObjects.Watercraft 1.0
Item {
    id: root
    anchors.fill: parent
    property alias mapControl: mapView
    property alias mapModel: displayChart

    Rectangle {
        anchors.fill: parent
        color: "#1e293b"

        // Text {
        //     text: "Simulation Viewport"
        //     anchors.centerIn: parent
        //     color: "#94a3b8"
        //     font.pixelSize: 28
        // }
        Display_s57_chart {
            id: displayChart
            mapView: mapView
            onRulerMeasured: function(meters, nm) {
                distanceLabel.text = nm.toFixed(2) + " NM  (" + (meters / 1000).toFixed(2) + " km)"
                resultPanel.visible = true
            }

            onWatercraftInfoReady: function(info) {
                infoText.text = info
                infoPanel.visible = true
            }

            onShowContextMenu: {
                shipContextMenu.popup()   // ← triggered from C++
            }
        }
        MapView{
            id: mapView
            anchors.fill: parent
        }
        MouseArea {
            anchors.fill: mapView
            hoverEnabled: true
            acceptedButtons: Qt.NoButton   // ← key: never consumes clicks
            z: 0

            onPositionChanged: function(mouse) {
                var point = displayChart.screenToLocation(mouse.x, mouse.y)
                coordDisplay.lat = point.y
                coordDisplay.lon = point.x

                if (displayChart.placingWatercraft)
                    displayChart.updatePendingPreview(mouse.x, mouse.y)

                if (displayChart.replacingWatercraft || displayChart.rotatingWatercraft)
                    displayChart.updateReplacingOrRotating(mouse.x, mouse.y)
            }
        }

        // ── Context menu ─────────────────────────────────────────────────────────
        Menu {
            id: shipContextMenu

            MenuItem {
                text: "Replace"
                onTriggered: displayChart.startReplacingWatercraft()
            }
            MenuItem {
                text: "Rotate"
                onTriggered: displayChart.startRotatingWatercraft()
            }
            MenuSeparator {}
            MenuItem {
                text: "Rename object"
                onTriggered: {
                    renameInput.text = displayChart.selectedWatercraft
                                       ? displayChart.selectedWatercraft.name : ""
                    renameDialog.open()
                }
            }
            //Test
            MenuItem {
                text: "Set primary ship"
                onTriggered: {
                    if (displayChart.selectedWatercraft)
                        displayChart.makeMainShip(displayChart.selectedWatercraft.name)
                }
            }
            MenuItem {
                text: "Delete object"
                onTriggered: {
                    if (displayChart.selectedWatercraft)
                        displayChart.selectedWatercraft.deleteObject()
                }
            }
            MenuSeparator {}
            MenuItem {
                text: "Object information"
                onTriggered: {
                    if (displayChart.selectedWatercraft)
                    {
                        displayChart.selectedWatercraftInfo()
                        console.log(displayChart.primaryShip.currentLocation)
                    }

                }
            }
        }

        // ── Rename dialog ────────────────────────────────────────────────────────
        Dialog {
            id: renameDialog
            title: "Rename Object"
            anchors.centerIn: parent
            standardButtons: Dialog.Ok | Dialog.Cancel

            TextField {
                id: renameInput
                placeholderText: "Enter new name"
                width: 200
            }

            onAccepted: {
                if (displayChart.selectedWatercraft)
                    displayChart.selectedWatercraft.name = renameInput.text
            }
        }

        // ── Info panel ───────────────────────────────────────────────────────────
        Rectangle {
            id: infoPanel
            visible: false
            anchors { top: parent.top; left: parent.left; margins: 10 }
            width: 220
            height: infoText.implicitHeight + 20
            radius: 8
            color: "#CC000000"
            border.color: "#446688"
            border.width: 1
            z: 2

            Text {
                id: infoText
                anchors { fill: parent; margins: 10 }
                color: "white"
                font.family: "Courier New"
                font.pixelSize: 12
            }

            MouseArea {
                anchors.fill: parent
                onClicked: infoPanel.visible = false
            }
        }

        // ── Coordinate display ───────────────────────────────────────────────────
        Rectangle {
            id: coordDisplay
            anchors {
                bottom: mapView.bottom
                bottomMargin: 40
                left: mapView.left
                leftMargin: 50
            }
            width: 240
            height: 36
            radius: 6
            color: "#CC000000"
            border.color: "#446688"
            border.width: 1
            z: 1

            property real lat: 0
            property real lon: 0

            Text {
                anchors.centerIn: parent
                text: "Lat: " + coordDisplay.lat.toFixed(6) + "   Lon: " + coordDisplay.lon.toFixed(6)
                color: "white"
                font.pixelSize: 12
                font.family: "Courier New"
            }
        }
        Rectangle {
            id: resultPanel
            visible: false
            anchors {
                bottom: parent.bottom
                horizontalCenter: parent.horizontalCenter
                bottomMargin: 20
            }
            width: 280
            height: 44
            radius: 8
            color: "#CC000000"
            z: 1

            Text {
                id: distanceLabel
                anchors.centerIn: parent
                color: "white"
                font.pixelSize: 16
            }

            MouseArea {
                anchors.fill: parent
                onClicked: resultPanel.visible = false
            }
        }
        Connections {
            target: displayChart
            function onEncLoadSuccess() {
                loadStatusLabel.text = "✅ Chart loaded successfully"
                loadStatusLabel.visible = true
            }

            function onEncLoadFailed(message) {
                loadStatusLabel.text = "❌ " + message
                loadStatusLabel.visible = true
            }
        }

        Text {
            id: loadStatusLabel
            visible: false
            color: "white"
            font.pixelSize: 13
            anchors {
                bottom: parent.bottom
                horizontalCenter: parent.horizontalCenter
                bottomMargin: 70
            }

            // Auto hide after 3 seconds
            onVisibleChanged: {
                if (visible) hideTimer.restart()
            }

            Timer {
                id: hideTimer
                interval: 3000
                onTriggered: loadStatusLabel.visible = false
            }
        }

    }
}
