// panels/ShipTrackingEditor.qml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs

Popup {
    id: trackingPopup
    width: 680
    height: 720
    modal: true
    focus: true
    anchors.centerIn: Overlay.overlay
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    property color trackingLineColor: "#ef4444" 

    Overlay.modal: Rectangle { color: "#80000000" }

    signal applyTrackingRequested(int duration, int period, double timestamp, color trackColor)

    background: Rectangle {
        color: "#f8fafc" 
        radius: 8
        border.color: "#cbd5e1"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 30
        spacing: 20

        // Header Section
        ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 4
            Text {
                text: "Vessel Track & Plotting Parameters"
                font.pixelSize: 18
                font.bold: true
                color: "#1e293b"
                Layout.alignment: Qt.AlignHCenter
            }
            Text {
                text: "Configure path history length, plot intervals, and vector mapping aesthetics."
                font.pixelSize: 13
                color: "#64748b"
                Layout.alignment: Qt.AlignHCenter
            }
        }

        // Main Card Base
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "#ffffff"
            radius: 8
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 25
                spacing: 20

                // Graphic Vector/Contour Placeholder
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 160
                    color: "#cbd5e1"
                    radius: 6
                    clip: true
                    
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            text: "Vessel Predictor & Past-Track Vectors"
                            font.bold: true
                            font.pixelSize: 13
                            color: "#475569"
                            Layout.alignment: Qt.AlignHCenter
                        }
                        Text {
                            text: "(Displaying contour series, path histories, and historical intervals)"
                            font.pixelSize: 11
                            color: "#64748b"
                            Layout.alignment: Qt.AlignHCenter
                        }
                    }
                }

                // Dual Inputs: Duration and Period with Custom Enterprise Styling
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 20

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 5
                        Text { text: "DURATION (MAX 120 MIN)"; font.pixelSize: 10; font.bold: true; color: "#94a3b8" }
                        SpinBox {
                            id: durationSpin
                            from: 0
                            to: 120
                            value: 30
                            Layout.fillWidth: true
                            editable: true
                            
                            // Clean Enterprise Styling Override
                            background: Rectangle {
                                implicitWidth: 140
                                implicitHeight: 40
                                border.color: "#e2e8f0"
                                radius: 4
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 5
                        Text { text: "PLOT INTERVAL / PERIOD (MAX 240 SEC)"; font.pixelSize: 10; font.bold: true; color: "#94a3b8" }
                        SpinBox {
                            id: periodSpin
                            from: 0
                            to: 240
                            value: 10
                            Layout.fillWidth: true
                            editable: true
                            
                            background: Rectangle {
                                implicitWidth: 140
                                implicitHeight: 40
                                border.color: "#e2e8f0"
                                radius: 4
                            }
                        }
                    }
                }

                // Time Stamp Interval Custom ComboBox Dropdown
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 5
                    Text { text: "TIME TAG STAMP INTERVAL"; font.pixelSize: 10; font.bold: true; color: "#94a3b8" }
                    ComboBox {
                        id: timestampCombo
                        Layout.fillWidth: true
                        model: ["0 min", "1.5 min", "10 min"]
                        currentIndex: 1
                        
                        delegate: ItemDelegate {
                            width: timestampCombo.width
                            text: modelData
                            highlighted: timestampCombo.highlightedIndex === index
                            background: Rectangle {
                                color: highlighted ? "#f1f5f9" : "transparent"
                            }
                        }

                        background: Rectangle { 
                            implicitHeight: 40
                            border.color: "#e2e8f0"
                            radius: 4 
                        }
                    }
                }

                // Modernized Color Swatch Selector
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 5
                    Text { text: "TRACK PIPELINE COLOR REPRESENTATION"; font.pixelSize: 10; font.bold: true; color: "#94a3b8" }

                    RowLayout {
                        spacing: 15
                        Rectangle {
                            id: colorPreviewSwatch
                            width: 36
                            height: 36
                            radius: 6
                            color: trackingPopup.trackingLineColor
                            border.color: "#cbd5e1"
                            border.width: 1

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: trackColorDialog.open()
                            }
                        }
                        Text {
                            text: "Click swatch box to alter current path render color mapping"
                            color: "#64748b"
                            font.pixelSize: 12
                        }
                    }
                }
            }
        }

        // Action Buttons Setup
        RowLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignRight
            spacing: 12

            Rectangle {
                width: 100
                height: 42
                color: "transparent"
                border.color: "#cbd5e1"
                radius: 4
                Text {
                    text: "CANCEL"
                    color: "#64748b"
                    font.bold: true
                    anchors.centerIn: parent
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: trackingPopup.close()
                }
            }

            Rectangle {
                width: 150
                height: 42
                color: applyBtnMouse.pressed ? "#1d4ed8" : "#2563eb"
                radius: 4
                Text {
                    text: "SAVE CHANGES"
                    color: "white"
                    font.bold: true
                    anchors.centerIn: parent
                }
                MouseArea {
                    id: applyBtnMouse
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        let tsVal = 0.0;
                        if (timestampCombo.currentIndex === 1) tsVal = 1.5;
                        if (timestampCombo.currentIndex === 2) tsVal = 10.0;

                        trackingPopup.applyTrackingRequested(
                            durationSpin.value, 
                            periodSpin.value, 
                            tsVal, 
                            trackingPopup.trackingLineColor
                        )
                        trackingPopup.close()
                    }
                }
            }
        }
    }

    ColorDialog {
        id: trackColorDialog
        title: "Pick a vessel tracking path color"
        selectedColor: trackingPopup.trackingLineColor
        onAccepted: {
            trackingPopup.trackingLineColor = selectedColor
        }
    }
}