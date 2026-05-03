import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"
import Esri.display_s57_chart 1.0

ColumnLayout {
    id: envRoot
    spacing: 24
    width: parent.width

    // --- COLOR PALETTE ---
    readonly property color accentColor: "#00bfff" // Light blue from your images
    readonly property color accentLight: "#e0f7fa"
    readonly property color textColor: "#334155"
    readonly property color textMuted: "#64748b"
    readonly property color borderColor: "#cbd5e1"
    readonly property color cardBg: "#ffffff"

    // --- COMPLETE JSON PUBLISHER ---
    function applyAll() {
        var payload = {
            "datetime": {
                "date": dateInput.text,
                "time": timeInput.text,
                "season": seasonCombo.currentValue
            },
            "weather": {
                "type": weatherCombo.currentValue,
                "precipitation": precipCombo.currentValue,
                "visibility_nm": visibilitySlider.value
            },
            "wind_wave": {
                "wind_speed_knt": windSpeedSlider.value,
                "wind_dir_deg": windDirSpin.value,
                "wave_height_m": waveHeightSlider.value,
                "wave_dir_deg": sameDirCheck.checked ? windDirSpin.value : waveDirSpin.value
            },
            "current": {
                "speed": currentSpeedSlider.value,
                "direction": currentDirSpin.value
            },
            "tide": { "height": tideSlider.value },
            "sonic": { "speed": sonicSpeedSlider.value },
            "sea_visuals": {
                "whitecaps": whitecapsCheck.checked,
                "foam": foamCheck.checked,
                "drops_on_glass": dropsCheck.checked
            },
            "atmosphere": {
                "temp_c": atmosphereTempSlider.value,
                "pressure_hpa": pressureSlider.value,
                "humidity_pct": humiditySlider.value
            },
            "fog": {
                "height_m": fogHeightSlider.value,
                "visibility_range_nm": fogVisibilitySlider.value,
                "use_absolute_time": fogTimeCheck.checked
            },
            "muddy_strata": {
                "thickness_m": muddyThicknessSlider.value,
                "density_kg_m3": muddyDensitySlider.value
            },
            "seabed": {
                "type": seabedCombo.currentValue
            }

        };

        console.log("Publishing Full Environment:\n", JSON.stringify(payload, null, 2));
        EnvironmentController.publishEnvironment(payload);
    }

    // --- REUSABLE MODERN COMBOBOX COMPONENT ---
    component ModernComboBox: ComboBox {
        id: control
        font.pixelSize: 13

        delegate: ItemDelegate {
            width: control.width
            contentItem: Text {
                text: modelData
                color: control.highlightedIndex === index ? "white" : envRoot.textColor
                font: control.font
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }
            background: Rectangle {
                radius: 4
                color: control.highlightedIndex === index ? envRoot.accentColor : "transparent"
                anchors.margins: 4
            }
            highlighted: control.highlightedIndex === index
        }

        contentItem: Text {
            leftPadding: 12
            rightPadding: control.indicator.width + control.spacing
            text: control.displayText
            font: control.font
            color: envRoot.textColor
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        background: Rectangle {
            implicitWidth: 140
            implicitHeight: 38
            border.color: control.pressed ? envRoot.accentColor : envRoot.borderColor
            border.width: control.pressed ? 2 : 1
            radius: 6
            color: "white"
        }

        popup: Popup {
            y: control.height - 1
            width: control.width
            implicitHeight: contentItem.implicitHeight
            padding: 4

            contentItem: ListView {
                clip: true
                implicitHeight: contentHeight
                model: control.popup.visible ? control.delegateModel : null
                currentIndex: control.highlightedIndex
            }

            background: Rectangle {
                color: "white"
                border.color: envRoot.borderColor
                radius: 8
                // Simulate a drop shadow using an outer rectangle
                Rectangle {
                    z: -1; anchors.fill: parent; anchors.margins: -2; anchors.topMargin: 2
                    color: "#1A000000"; radius: 8
                }
            }
        }
    }

    // --- REUSABLE MODERN SLIDER COMPONENT ---
    component ModernSlider: Slider {
        id: mSlider
        background: Rectangle {
            x: mSlider.leftPadding
            y: mSlider.topPadding + mSlider.availableHeight / 2 - height / 2
            implicitWidth: 200; implicitHeight: 6
            width: mSlider.availableWidth; height: implicitHeight
            radius: 3; color: "#e2e8f0"
            Rectangle {
                width: mSlider.visualPosition * parent.width
                height: parent.height; color: envRoot.accentColor; radius: 3
            }
        }
        handle: Rectangle {
            x: mSlider.leftPadding + mSlider.visualPosition * (mSlider.availableWidth - width)
            y: mSlider.topPadding + mSlider.availableHeight / 2 - height / 2
            implicitWidth: 24; implicitHeight: 24
            radius: 12; color: "white"
            border.color: envRoot.accentColor; border.width: 5
        }
    }

    // --- REUSABLE MODERN CHECKBOX COMPONENT ---
    component ModernCheckBox: CheckBox {
        id: mCheck
        font.pixelSize: 13
        indicator: Rectangle {
            implicitWidth: 20; implicitHeight: 20
            x: mCheck.leftPadding; y: parent.height / 2 - height / 2
            radius: 4; border.color: envRoot.borderColor; border.width: 1.5; color: "white"
            Text {
                anchors.centerIn: parent
                text: "✔"
                color: envRoot.accentColor
                font.pixelSize: 14; font.bold: true
                visible: mCheck.checked
            }
        }
        contentItem: Text {
            text: mCheck.text; font: mCheck.font; color: envRoot.textColor
            verticalAlignment: Text.AlignVCenter
            leftPadding: mCheck.indicator.width + mCheck.spacing + 6
        }
    }

    // --- 1. TIME & SEASON ---
    GroupBox {
        title: "Time & Season"
        Layout.fillWidth: true
        font.pixelSize: 14; font.bold: true
        background: Rectangle { color: envRoot.cardBg; border.color: envRoot.borderColor; radius: 8 }

        GridLayout {
            columns: 2; anchors.fill: parent; rowSpacing: 16; columnSpacing: 12
            Text { text: "Date:"; font.pixelSize: 12; color: envRoot.textMuted }
            TextField {
                id: dateInput; text: "12.04.2026"; Layout.fillWidth: true
                background: Rectangle { border.color: envRoot.borderColor; radius: 6; implicitHeight: 38 }
                leftPadding: 12; color: envRoot.textColor
            }

            Text { text: "Time:"; font.pixelSize: 12; color: envRoot.textMuted }
            TextField {
                id: timeInput; text: "14:20"; Layout.fillWidth: true
                background: Rectangle { border.color: envRoot.borderColor; radius: 6; implicitHeight: 38 }
                leftPadding: 12; color: envRoot.textColor
            }

            Text { text: "Season:"; font.pixelSize: 12; color: envRoot.textMuted }
            ModernComboBox { id: seasonCombo; model: ["Summer", "Autumn", "Winter", "Spring"]; Layout.fillWidth: true }
        }
    }

    // --- 2. WEATHER & VISIBILITY ---
    GroupBox {
        title: "Weather Conditions"
        Layout.fillWidth: true
        font.pixelSize: 14; font.bold: true
        background: Rectangle { color: envRoot.cardBg; border.color: envRoot.borderColor; radius: 8 }

        ColumnLayout {
            anchors.fill: parent; spacing: 14

            Text { text: "Weather Type"; font.pixelSize: 12; color: envRoot.textMuted }
            ModernComboBox {
                id: weatherCombo
                Layout.fillWidth: true
                // Expanded model with all force levels based on the documentation provided
                model: [
                    "Calm (Force 0)",
                    "Very Light (Force 1)",
                    "Light Breeze (Force 2)",
                    "Gentle Breeze (Force 3)",
                    "Moderate Breeze (Force 4)",
                    "Fresh Breeze (Force 5)",
                    "Strong Breeze (Force 6)",
                    "Near Gale (Force 7)",
                    "Gale (Force 8)",
                    "Strong Gale (Force 9)",
                    "Storm (Force 10)",
                    "Violent Storm (Force 11)"
                ]
            }

            Text { text: "Precipitation"; font.pixelSize: 12; color: envRoot.textMuted }
            ModernComboBox { id: precipCombo; model: ["None", "Rain", "Snow"]; Layout.fillWidth: true }

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Visibility"; font.pixelSize: 12; color: envRoot.textMuted; Layout.fillWidth: true }
                Text { text: visibilitySlider.value.toFixed(1) + " nm"; font.pixelSize: 13; font.bold: true; color: envRoot.accentColor }
            }
            ModernSlider { id: visibilitySlider; from: 0.1; to: 20.0; value: 10.0; Layout.fillWidth: true }
        }
    }

    GroupBox {
        title: "Atmosphere & Fog"
        Layout.fillWidth: true
        background: Rectangle { color: envRoot.cardBg; border.color: envRoot.borderColor; radius: 8 }

        ColumnLayout {
            anchors.fill: parent; spacing: 14
            RowLayout {
                Text { text: "Humidity (%)"; Layout.fillWidth: true; font.pixelSize: 12; color: envRoot.textMuted }
                Text { text: humiditySlider.value.toFixed(0); font.bold: true; color: envRoot.accentColor }
            }
            ModernSlider { id: humiditySlider; from: 0; to: 100; value: 70 } // This defines the ID

            Rectangle { Layout.fillWidth: true; height: 1; color: envRoot.borderColor }

            // Atmosphere Parameters
            RowLayout {
                Text { text: "Temp (°C)"; Layout.fillWidth: true; font.pixelSize: 12; color: envRoot.textMuted }
                Text { text: atmosphereTempSlider.value.toFixed(1); font.bold: true; color: envRoot.accentColor }
            }
            ModernSlider { id: atmosphereTempSlider; from: -50; to: 50; value: 15 }

            RowLayout {
                Text { text: "Pressure (hPa)"; Layout.fillWidth: true; font.pixelSize: 12; color: envRoot.textMuted }
                Text { text: pressureSlider.value.toFixed(0); font.bold: true; color: envRoot.accentColor }
            }
            ModernSlider { id: pressureSlider; from: 900; to: 1100; value: 1013 }

            Rectangle { Layout.fillWidth: true; height: 1; color: envRoot.borderColor }

            // Fog Parameters
            RowLayout {
                Text { text: "Fog Height (m)"; Layout.fillWidth: true; font.pixelSize: 12; color: envRoot.textMuted }
                Text { text: fogHeightSlider.value.toFixed(0); font.bold: true; color: envRoot.accentColor }
            }
            ModernSlider { id: fogHeightSlider; from: 0; to: 500; value: 50 }
            RowLayout {
                Text { text: "Fog Visibility (nm)"; Layout.fillWidth: true; font.pixelSize: 12; color: envRoot.textMuted }
                Text { text: fogVisibilitySlider.value.toFixed(1); font.bold: true; color: envRoot.accentColor }
            }
                ModernSlider { id: fogVisibilitySlider; from: 0; to: 10; value: 2.0 }

            ModernCheckBox { id: fogTimeCheck; text: "Use Absolute Time for Fog Changes" }
        }
    }

    // --- 3. WIND & WAVES (Detailed) ---
    GroupBox {
        title: "Wind & Waves"
        Layout.fillWidth: true
        font.pixelSize: 14; font.bold: true
        background: Rectangle { color: envRoot.cardBg; border.color: envRoot.borderColor; radius: 8 }

        ColumnLayout {
            anchors.fill: parent; spacing: 14

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Wind Speed"; font.pixelSize: 12; color: envRoot.textMuted; Layout.fillWidth: true }
                Text { text: windSpeedSlider.value.toFixed(1) + " kts"; font.pixelSize: 13; font.bold: true; color: envRoot.accentColor }
            }
            ModernSlider { id: windSpeedSlider; from: 0; to: 60; value: 5.0; Layout.fillWidth: true }

            RowLayout {
                Text { text: "Wind Dir (°):"; Layout.fillWidth: true; font.pixelSize: 12; color: envRoot.textMuted }
                SpinBox { id: windDirSpin; from: 0; to: 359; value: 0 }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: envRoot.borderColor; Layout.margins: 4 }

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Wave Height"; font.pixelSize: 12; color: envRoot.textMuted; Layout.fillWidth: true }
                Text { text: waveHeightSlider.value.toFixed(1) + " m"; font.pixelSize: 13; font.bold: true; color: envRoot.accentColor }
            }
            ModernSlider { id: waveHeightSlider; from: 0; to: 15; value: 0.3; Layout.fillWidth: true }

            ModernCheckBox { id: sameDirCheck; text: "Waves follow wind"; checked: true }

            RowLayout {
                enabled: !sameDirCheck.checked; opacity: enabled ? 1.0 : 0.5
                Text { text: "Wave Dir (°):"; Layout.fillWidth: true; font.pixelSize: 12; color: envRoot.textMuted }
                SpinBox { id: waveDirSpin; from: 0; to: 359; value: 0 }
            }
        }
    }

    // --- 4. HYDRO-ACOUSTICS & TIDES ---
    GroupBox {
        title: "Currents & Hydro-Acoustics"
        Layout.fillWidth: true
        font.pixelSize: 14; font.bold: true
        background: Rectangle { color: envRoot.cardBg; border.color: envRoot.borderColor; radius: 8 }

        ColumnLayout {
            anchors.fill: parent; spacing: 14

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Current Speed"; font.pixelSize: 12; color: envRoot.textMuted; Layout.fillWidth: true }
                Text { text: currentSpeedSlider.value.toFixed(1) + " kn"; font.pixelSize: 13; font.bold: true; color: envRoot.accentColor }
            }
            ModernSlider { id: currentSpeedSlider; from: 0; to: 10; value: 1.2; Layout.fillWidth: true }

            RowLayout {
                Text { text: "Current Dir (°):"; Layout.fillWidth: true; font.pixelSize: 12; color: envRoot.textMuted }
                SpinBox { id: currentDirSpin; from: 0; to: 359; value: 180; editable: true }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: envRoot.borderColor; Layout.margins: 4 }

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Tide Height"; font.pixelSize: 12; color: envRoot.textMuted; Layout.fillWidth: true }
                Text { text: tideSlider.value.toFixed(1) + " m"; font.pixelSize: 13; font.bold: true; color: envRoot.accentColor }
            }
            ModernSlider { id: tideSlider; from: -5; to: 15; value: 2.5; Layout.fillWidth: true }

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Sonic Speed"; font.pixelSize: 12; color: envRoot.textMuted; Layout.fillWidth: true }
                Text { text: sonicSpeedSlider.value.toFixed(0) + " m/s"; font.pixelSize: 13; font.bold: true; color: envRoot.accentColor }
            }
            ModernSlider { id: sonicSpeedSlider; from: 1400; to: 1600; value: 1500; Layout.fillWidth: true }
        }
    }

    GroupBox {
        title: "Seabed & Bottom Conditions"
        Layout.fillWidth: true
        background: Rectangle { color: envRoot.cardBg; border.color: envRoot.borderColor; radius: 8 }

        ColumnLayout {
            anchors.fill: parent; spacing: 14

            Text { text: "Seabed Type"; font.pixelSize: 12; color: envRoot.textMuted }
            ModernComboBox {
                id: seabedCombo
                model: ["Sand", "Mud", "Rock", "Clay", "Gravel"] // Common maritime seabed types
                Layout.fillWidth: true
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: envRoot.borderColor }

            Text { text: "Muddy Strata"; font.bold: true; font.pixelSize: 13 }

            RowLayout {
                Text { text: "Thickness (m)"; Layout.fillWidth: true; font.pixelSize: 12; color: envRoot.textMuted }
                Text { text: muddyThicknessSlider.value.toFixed(1); font.bold: true; color: envRoot.accentColor }
            }
            ModernSlider { id: muddyThicknessSlider; from: 0; to: 10; value: 0 }

            RowLayout {
                Text { text: "Density (kg/m³)"; Layout.fillWidth: true; font.pixelSize: 12; color: envRoot.textMuted }
                Text { text: muddyDensitySlider.value.toFixed(0); font.bold: true; color: envRoot.accentColor }
            }
            ModernSlider { id: muddyDensitySlider; from: 1000; to: 2000; value: 1200 }
        }
    }

    // --- 5. SEA VISUALS ---
    GroupBox {
        title: "Visual Effects"
        Layout.fillWidth: true
        font.pixelSize: 14; font.bold: true
        background: Rectangle { color: envRoot.cardBg; border.color: envRoot.borderColor; radius: 8 }

        GridLayout {
            columns: 2; anchors.fill: parent; rowSpacing: 12
            ModernCheckBox { id: whitecapsCheck; text: "Whitecaps"; checked: true }
            ModernCheckBox { id: foamCheck; text: "Foam"; checked: true }
            ModernCheckBox { id: dropsCheck; text: "Rain on Glass"; checked: false }
        }
    }

    // --- 6. GLOBAL APPLY BUTTON ---
    Button {
        id: updateBtn
        text: "UPDATE SIMULATION"
        Layout.fillWidth: true
        Layout.preferredHeight: 52
        Layout.topMargin: 10

        scale: down ? 0.98 : 1.0
        Behavior on scale { NumberAnimation { duration: 100 } }

        background: Rectangle {
            color: updateBtn.down ? "#0090cc" : (updateBtn.hovered ? "#00a8ff" : envRoot.accentColor)
            radius: 8
            Behavior on color { ColorAnimation { duration: 150 } }
        }

        contentItem: Text {
            text: updateBtn.text
            color: "white"
            font.bold: true
            font.pixelSize: 14
            font.letterSpacing: 1.2
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            opacity: updateBtn.down ? 0.8 : 1.0
        }

        onClicked: envRoot.applyAll()
    }
}
