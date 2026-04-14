import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../components"

ColumnLayout {
    id: envRoot
    spacing: 24
    width: parent.width

    // --- COLOR PALETTE ---
    readonly property color accentColor: "#00bfff"
    readonly property color textColor: "#334155"
    readonly property color textMuted: "#64748b"
    readonly property color borderColor: "#cbd5e1"
    readonly property color cardBg: "#ffffff"

    function applyAll() {
        var payload = {
            "datetime": { "date": dateInput.text, "time": timeInput.text, "season": seasonCombo.currentText },
            "weather": { "type": weatherCombo.currentText, "visibility_nm": visibilitySlider.value },
            "wind_wave": {
                "wind_speed_knt": windSpeedSlider.value,
                "wind_dir_deg": windDirSpin.value,
                "wave_height_m": waveHeightSlider.value,
                "wave_dir_deg": sameDirCheck.checked ? windDirSpin.value : waveDirSpin.value
            },
            "current": { "speed": currentSpeedSlider.value, "direction": currentDirSpin.value },
            "sea_visuals": {
                "whitecaps": whitecapsCheck.checked,
                "foam": foamCheck.checked,
                "drops_on_glass": dropsCheck.checked
            }
        };
        console.log("Publishing Full Environment:\n", JSON.stringify(payload, null, 2));
    }

    // --- 1. PURE QML COMBOBOX (No Styling Errors) ---
    // --- 1. PURE QML COMBOBOX (Fixed Line 55) ---
    component PureComboBox : Item {
        id: cbRoot
        property var model: []
        property string currentText: model.length > 0 ? model[currentIndex] : ""
        property int currentIndex: 0
        implicitWidth: 140
        implicitHeight: 38

        Rectangle {
            anchors.fill: parent
            border.color: cbMouse.pressed ? envRoot.accentColor : envRoot.borderColor
            border.width: cbMouse.pressed ? 2 : 1
            radius: 6
            color: "white"

            Text {
                // FIXED: Using leftMargin instead of leftPadding
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                text: cbRoot.currentText
                color: envRoot.textColor
                font.pixelSize: 13
            }

            Text {
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: "▼"
                font.pixelSize: 10
                color: envRoot.textMuted
            }

            MouseArea {
                id: cbMouse
                anchors.fill: parent
                onClicked: cbPopup.open()
            }
        }

        Popup {
            id: cbPopup
            y: cbRoot.height + 5
            width: cbRoot.width
            padding: 5
            background: Rectangle { border.color: envRoot.borderColor; radius: 8 }

            contentItem: ListView {
                implicitHeight: Math.min(contentHeight, 200)
                clip: true
                model: cbRoot.model
                delegate: ItemDelegate {
                    width: parent.width
                    text: modelData
                    onClicked: {
                        cbRoot.currentIndex = index
                        cbPopup.close()
                    }
                }
            }
        }
    }

    // --- 2. PURE QML SLIDER (Smooth & Vivid) ---
    component PureSlider : Item {
        id: sldRoot
        property real from: 0
        property real to: 100
        property real value: 0
        implicitWidth: 200
        implicitHeight: 30

        Rectangle {
            id: track
            width: parent.width; height: 6
            radius: 3; color: "#e2e8f0"
            anchors.verticalCenter: parent.verticalCenter

            Rectangle {
                width: ((sldRoot.value - sldRoot.from) / (sldRoot.to - sldRoot.from)) * parent.width
                height: parent.height; color: envRoot.accentColor; radius: 3
            }
        }

        Rectangle {
            id: handle
            width: 22; height: 22; radius: 11; color: "white"
            border.color: envRoot.accentColor; border.width: 4
            x: ((sldRoot.value - sldRoot.from) / (sldRoot.to - sldRoot.from)) * (parent.width - width)
            anchors.verticalCenter: parent.verticalCenter
        }

        MouseArea {
            anchors.fill: parent
            function updateValue(mouse) {
                let pos = Math.max(0, Math.min(mouse.x, width))
                sldRoot.value = sldRoot.from + (pos / width) * (sldRoot.to - sldRoot.from)
            }
            onPressed: updateValue(mouse)
            onPositionChanged: updateValue(mouse)
        }
    }

    // --- 3. PURE QML CHECKBOX ---
    component PureCheckBox : Item {
        id: chkRoot
        property string text: ""
        property bool checked: false
        implicitWidth: 150; implicitHeight: 24

        RowLayout {
            anchors.fill: parent; spacing: 10
            Rectangle {
                width: 20; height: 20; radius: 4
                border.color: envRoot.borderColor; border.width: 1.5
                Text {
                    anchors.centerIn: parent; text: "✔"
                    visible: chkRoot.checked; color: envRoot.accentColor; font.bold: true
                }
            }
            Text { text: chkRoot.text; font.pixelSize: 13; color: envRoot.textColor }
        }
        MouseArea { anchors.fill: parent; onClicked: chkRoot.checked = !chkRoot.checked }
    }

    // --- UI LAYOUT START ---

    // GroupBox Replacement (To avoid styling errors)
    Rectangle {
        Layout.fillWidth: true; height: timeGrid.implicitHeight + 50
        color: envRoot.cardBg; border.color: envRoot.borderColor; radius: 8
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 15
            Text { text: "TIME & SEASON"; font.bold: true; color: envRoot.textColor; font.pixelSize: 12 }
            GridLayout {
                id: timeGrid; columns: 2; Layout.fillWidth: true; rowSpacing: 10
                Text { text: "Date:"; color: envRoot.textMuted }
                TextField { id: dateInput; text: "13.04.2026"; Layout.fillWidth: true }
                Text { text: "Season:"; color: envRoot.textMuted }
                PureComboBox { id: seasonCombo; model: ["Summer", "Autumn", "Winter", "Spring"]; Layout.fillWidth: true }
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true; height: 200
        color: envRoot.cardBg; border.color: envRoot.borderColor; radius: 8
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 15; spacing: 15
            Text { text: "WEATHER CONDITIONS"; font.bold: true; color: envRoot.textColor; font.pixelSize: 12 }

            PureComboBox {
                id: weatherCombo
                Layout.fillWidth: true
                model: ["Calm (Force 0)", "Light Breeze (Force 2)", "Strong Gale (Force 9)", "Storm (Force 10)"]
            }

            RowLayout {
                Text { text: "Visibility"; color: envRoot.textMuted; Layout.fillWidth: true }
                Text { text: visibilitySlider.value.toFixed(1) + " nm"; color: envRoot.accentColor; font.bold: true }
            }
            PureSlider { id: visibilitySlider; from: 0.1; to: 20.0; value: 10.0; Layout.fillWidth: true }
        }
    }

    // --- APPLY BUTTON (Pure QML Version) ---
    Rectangle {
        id: updateBtn
        Layout.fillWidth: true; Layout.preferredHeight: 52
        radius: 8; color: btnMouse.pressed ? "#0090cc" : (btnMouse.containsMouse ? "#00a8ff" : envRoot.accentColor)

        Text {
            anchors.centerIn: parent
            text: "UPDATE SIMULATION"
            color: "white"; font.bold: true; font.letterSpacing: 1.2
        }

        MouseArea {
            id: btnMouse
            anchors.fill: parent; hoverEnabled: true
            onClicked: envRoot.applyAll()
        }
    }
}
