import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"

ScrollView {
    id: leftPanel
    clip: true
    ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
    ScrollBar.vertical.policy: ScrollBar.AsNeeded

    signal addVessleClicked()

    property string section: "environment"
    contentWidth: availableWidth

    Rectangle {
        id: backgroundRect
        implicitWidth: 320
        implicitHeight: contentColumn.implicitHeight + 40
        color: "#f8fafc"
        border.color: "#cbd5e1"

        ColumnLayout {
            id: contentColumn
            anchors.fill: parent
            anchors.margins: 16
            spacing: 20

            Text {
                text: section.toUpperCase()
                font.bold: true
                color: "#64748b"
                font.pixelSize: 12
                Layout.bottomMargin: -10
            }

            Loader {
                id: panelLoader
                Layout.fillWidth: true
                sourceComponent: {
                    if (section === "environment") return environmentComponent;
                    if (section === "incidents") return incidentsPanel;
                    if (section === "traffic") return trafficPanel;
                    if (section === "camera") return cameraPanel;
                    return null;
                }
                Connections{
                    target: panelLoader.item
                    ignoreUnknownSignals: true
                    function onAddVessleClicked(){
                        leftPanel.addVessleClicked()
                    }
                }
            }

            Item { Layout.fillHeight: true }
        }
    }

    // --- SHARED REUSABLE "PURE" COMPONENTS ---

    component IncidentButton : Rectangle {
        id: incBtn
        property string icon: ""
        property string label: ""
        property color baseColor: "#fff1f2"
        property color activeColor: "#ef4444"
        property color hoverBorder: "#fca5a5"

        Layout.fillWidth: true
        Layout.preferredHeight: 70
        radius: 6
        color: incBtnMouse.pressed ? "#1d4ed8" : (incBtnMouse.containsMouse ? "#F9A290" : baseColor)
        border.color: incBtnMouse.pressed ? "#3b82f6" : (incBtnMouse.containsMouse ? "#F67D65" : hoverBorder)

        scale: incBtnMouse.pressed ? 0.95 : 1.0
        Behavior on scale { NumberAnimation { duration: 100 } }
        Behavior on color { ColorAnimation { duration: 150 } }

        Column {
            anchors.centerIn: parent
            spacing: 4
            Text { text: incBtn.icon; anchors.horizontalCenter: parent.horizontalCenter; font.pixelSize: 16 }
            Text {
                text: incBtn.label
                color: incBtnMouse.pressed ? "white" : (incBtnMouse.containsMouse ? "white" : activeColor)
                font.pixelSize: 11; font.bold: true; anchors.horizontalCenter: parent.horizontalCenter
            }
        }

        MouseArea { id: incBtnMouse; anchors.fill: parent; hoverEnabled: true }
    }

    // --- PANELS ---

    Component {
        id: environmentComponent
        EnvironmentPanel { }
    }

    Component {
        id: incidentsPanel
        GridLayout {
            columns: 2
            rowSpacing: 10
            columnSpacing: 10

            IncidentButton { icon: "⚠️"; label: "Engine Fail" }
            IncidentButton {
                icon: "📡"; label: "GPS Lost";
                activeColor: "#d97706"; hoverBorder: "#fcd34d"
            }
            IncidentButton {
                icon: "🚢"; label: "Steering Fail";
                activeColor: "#1e293b"; baseColor: "white"; hoverBorder: "#cbd5e1"
            }
            IncidentButton {
                icon: "🔥"; label: "Fire Alarm";
                activeColor: "#1e293b"; baseColor: "white"; hoverBorder: "#cbd5e1"
            }
        }
    }

    Component {
        id: trafficPanel
        ColumnLayout {
            spacing: 10

            // Add Vessel Text Link
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 30
                Text {
                    anchors.right: parent.right
                    text: "+ Add Vessel"
                    color: addVesselMouse.containsMouse ? "#0090cc" : "#0ea5e9"
                    font.bold: true
                    font.pixelSize: 13
                }
                MouseArea {
                    id: addVesselMouse;
                    anchors.fill: parent;
                    hoverEnabled: true
                    onClicked: leftPanel.addVessleClicked()
                }
            }

            Rectangle {
                Layout.fillWidth: true; implicitHeight: 45; radius: 6; border.color: "#e2e8f0"; color: "white"
                RowLayout {
                    anchors.fill: parent; anchors.margins: 10
                    Rectangle { width: 8; height: 8; radius: 4; color: "#22c55e" }
                    Text { text: "CMA CGM ONE"; Layout.fillWidth: true; font.bold: true; font.pixelSize: 12 }
                    Text { text: "✎"; color: "#64748b" }
                }
            }
        }
    }

    Component {
        id: cameraPanel
        ColumnLayout {
            spacing: 15
            RowLayout {
                spacing: 5
                Repeater {
                    model: ["Bridge", "Wing (P)", "Wing (S)"]
                    Rectangle {
                        id: camBtn
                        Layout.fillWidth: true
                        Layout.preferredHeight: 35
                        radius: 4
                        color: camMouse.containsMouse ? "#e2e8f0" : "#f1f5f9"
                        border.color: "#cbd5e1"
                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            font.pixelSize: 11
                            color: "#334155"
                        }
                        MouseArea { id: camMouse; anchors.fill: parent; hoverEnabled: true }
                    }
                }
            }

            Text { text: "Elevation Control"; color: "#64748b"; font.pixelSize: 11 }

            // Pure QML Slider
            Item {
                id: elevSlider
                Layout.fillWidth: true
                Layout.preferredHeight: 30
                property real value: 50

                Rectangle {
                    width: parent.width; height: 6; radius: 3; color: "#e2e8f0"
                    anchors.verticalCenter: parent.verticalCenter
                    Rectangle {
                        width: (elevSlider.value / 100) * parent.width
                        height: parent.height; color: "#0ea5e9"; radius: 3
                    }
                }
                Rectangle {
                    width: 20; height: 20; radius: 10; color: "white"
                    border.color: "#0ea5e9"; border.width: 4
                    x: (elevSlider.value / 100) * (parent.width - width)
                    anchors.verticalCenter: parent.verticalCenter
                }
                MouseArea {
                    anchors.fill: parent
                    onPositionChanged: (mouse) => {
                        let pos = Math.max(0, Math.min(mouse.x, width))
                        elevSlider.value = (pos / width) * 100
                    }
                }
            }
        }
    }
}
