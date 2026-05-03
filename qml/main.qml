import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Dialogs
import "./components"
import "./panels"
import "./controls"
Window {
    id: root
    width: 1920
    height: 1080
    minimumWidth: 1280
    minimumHeight: 720
    visible: true
    color: "#0f172a"
    title: "Navi-Trainer Pro Simulation"

    PanelManager {
        id: panelManager
    }



    // 1. BACKGROUND LAYER (Simulation/Map)
    SimulationView {
        id: simView
        anchors.fill: parent
        z: 0
    }

    MapController {
            id: mapActions
            targetMapModel: simView.mapModel
        }

    // 2. INTERLAYS (Dim background when panels are open)
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: (panelManager.leftOpen || panelManager.rightOpen) ? 0.5 : 0.0
        visible: opacity > 0
        z: 50

        Behavior on opacity { NumberAnimation { duration: 200 } }

        MouseArea {
            anchors.fill: parent
            onClicked: panelManager.closePanels()
        }
    }

    // 3. UI LAYER (TopBar and Sidebars - Always on top of the dim layer)
    TopBar {
        id: topBar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 100
        z: 150

        onZoomInRequested: mapActions.zoomIn()
        onZoomOutRequested: mapActions.zoomOut()
        onMeasureButtonClicked: topBar.rulerButton.checked ? simView.mapModel.activateRuler() : simView.mapModel.deactivateRuler()
        onAddMapButtonClicked: encFileDialog.open()

    }
    FileDialog {
        id: encFileDialog
        title: "Select ENC CATALOG.031"
        nameFilters: ["ENC Catalog (CATALOG.031)", "All files (*)"]
        fileMode: FileDialog.OpenFile

        onAccepted: {
            // Pass selected file path to C++
            simView.mapModel.loadEncChart(selectedFile)
        }
    }

    // LEFT MINI SIDEBAR
    Rectangle {
        id: leftSidebar
        width: 45
        anchors.top: topBar.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        color: "#ffffff"
        z: 150

        Column {
                    anchors.centerIn: parent
                    spacing: 15 // Tightened spacing to fit all 7 icons nicely

                    // Original Left Icons
                    SidebarButton {
                                    iconPath: "../../icons/weather.svg"
                                    onClicked: panelManager.openLeft("environment")
                                    toolTipText:"weather"
                                }
                    SidebarButton { iconPath: "../../icons/incident.svg"; onClicked: panelManager.openLeft("incidents") }
                    SidebarButton { iconPath: "../../icons/vessel.svg"; onClicked: panelManager.openLeft("traffic") }
                    SidebarButton { iconPath: "../../icons/camera.svg"; onClicked: panelManager.openLeft("camera") }

                    // Divider between groups
                    Rectangle { width: 30; height: 1; color: "#e2e8f0"; anchors.horizontalCenter: parent.horizontalCenter }

                    // Moved from Right Sidebar
                    SidebarButton { iconPath: "../../icons/monitor.svg"; onClicked: panelManager.openRight("monitoring");toolTipText:"monitoring" }
                    SidebarButton { iconPath: "../../icons/log.svg"; onClicked: panelManager.openRight("log") }
                    SidebarButton { iconPath: "../../icons/chat.svg"; onClicked: panelManager.openRight("chat") }
                }
    }

    // 4. SLIDING PANELS (Z: 100 - Below sidebars, above the map/dim)

    LeftPanel {
        id: leftPanel
        width: 340
        anchors.top: topBar.bottom
        anchors.bottom: parent.bottom
        // Slide out from behind the sidebar
        x: panelManager.leftOpen ? 60 : -width
        section: panelManager.leftSection
        z: 100
        Behavior on x {
            NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
        }

        onAddVessleClicked: {
                    // Open the new Editor UI instead of placing the vessel directly
                    vesselEditorDialog.open()
                }
    }

    RightPanel {
        id: rightPanel
        width: 350
        anchors.top: topBar.bottom
        anchors.bottom: parent.bottom
        // Slide out from the right side
        x: panelManager.rightOpen ? root.width - width - 60 : root.width

        // Convert the string section from Manager to the integer index for RightPanel
        activeTab: {
            if (panelManager.rightSection === "monitoring") return 0;
            if (panelManager.rightSection === "log") return 1;
            if (panelManager.rightSection === "chat") return 2;
            return 0;
        }

        z: 100

        Behavior on x {
            NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
        }
    }
    NetworkBridge{
        id:instructorRoot
        // property double animatedX: physicsBridge.shipX
        // property double animatedY: physicsBridge.shipY
        // property double animatedHeading: physicsBridge.shipHeading

        // // This is the "Magic" part
        // Behavior on animatedX { SmoothedAnimation { velocity: -1; duration: 100 } }
        // Behavior on animatedY { SmoothedAnimation { velocity: -1; duration: 100 } }
        // Behavior on animatedHeading { RotationAnimation { duration: 100; direction: RotationAnimation.Shortest } }
            Connections {
                target: physicsBridge
                function onPositionChanged() {
                    // Because of the 'Behavior' above, the animatedX/Y/Heading
                    // values will slide smoothly to the new coordinates.
                    simView.mapModel.movingWatercraft(physicsBridge.shipX,physicsBridge.shipY,physicsBridge.shipHeading)
                }
            }
        // id: shipManager

        //     // 1. These properties hold the 'target' from the network
        //     property double targetX: physicsBridge.shipX
        //     property double targetY: physicsBridge.shipY
        //     property double targetHeading: physicsBridge.shipHeading

        //     // 2. These properties smoothly 'chase' the target values
        //     // We use a simple NumberAnimation for perfectly linear movement
        //     property double smoothX: targetX
        //     property double smoothY: targetY
        //     property double smoothHeading: targetHeading

        //     Behavior on smoothX { NumberAnimation { duration: 150; easing.type: Easing.Linear } }
        //     Behavior on smoothY { NumberAnimation { duration: 150; easing.type: Easing.Linear } }
        //     Behavior on smoothHeading { RotationAnimation { duration: 150; direction: RotationAnimation.Shortest } }

        //     // 3. THE HEARTBEAT: This runs at 60 FPS
        //     // It constantly tells ArcGIS where the ship is RIGHT NOW during the animation
        //     Timer {
        //         id: refreshTimer
        //         interval: 16 // ~60 Frames Per Second
        //         running: true
        //         repeat: true
        //         onTriggered: {
        //             simView.mapModel.movingWatercraft(
        //                 shipManager.smoothX,
        //                 shipManager.smoothY,
        //                 shipManager.smoothHeading
        //             )
        //         }
        //     }
    }
    VesselProfileEditor {
            id: vesselEditorDialog

            onApplyVesselRequested: function(shipName, shipType,shipColor) {

                leftPanel.vesselListModel.append({ "shipName": shipName, "shipType": shipType ,"shipColor": shipColor})
                // This runs when the blue "ADD VESSEL" button in the dialog is pressed.
                // It executes your original placement logic.
                if (simView.mapModel.placingWatercraft) {
                    simView.mapModel.cancelPlacing()
                } else {
                    // You can eventually pass shipName or shipType to this C++ function
                    // if you update your C++ backend to accept them!
                    //simView.mapModel.startPlacingWatercraft("KVLCC2-01",shipColor)
                    simView.mapModel.startPlacingWatercraft(shipName, shipColor)
                }
            }
        }
}

// import QtQuick 2.15
// import QtQuick.Controls 2.15
// import Esri.display_s57_chart 1.0

// ApplicationWindow {
//     visible: true
//     width: 800
//     height: 600

//     // ── C++ backend ──────────────────────────────────────────────────────────
//     Display_s57_chart {
//         id: displayChart
//         mapView: mapView

//         onRulerMeasured: function(meters, nm) {
//             distanceLabel.text = nm.toFixed(2) + " NM  (" + (meters / 1000).toFixed(2) + " km)"
//             resultPanel.visible = true
//         }

//         onWatercraftInfoReady: function(info) {
//             infoText.text = info
//             infoPanel.visible = true
//         }

//         onShowContextMenu: {
//             shipContextMenu.popup()   // ← triggered from C++
//         }
//     }

//     // ── Map ──────────────────────────────────────────────────────────────────
//     MapView {
//         id: mapView
//         anchors.fill: parent
//     }

    // MouseArea {
    //     anchors.fill: mapView
    //     hoverEnabled: true
    //     acceptedButtons: Qt.NoButton   // ← key: never consumes clicks
    //     z: 0

    //     onPositionChanged: function(mouse) {
    //         var point = displayChart.screenToLocation(mouse.x, mouse.y)
    //         coordDisplay.lat = point.y
    //         coordDisplay.lon = point.x

    //         if (displayChart.placingWatercraft)
    //             displayChart.updatePendingPreview(mouse.x, mouse.y)

    //         if (displayChart.movingWatercraft || displayChart.rotatingWatercraft)
    //             displayChart.updateMovingOrRotating(mouse.x, mouse.y)
    //     }
    // }

    // // ── Context menu ─────────────────────────────────────────────────────────
    // Menu {
    //     id: shipContextMenu

    //     MenuItem {
    //         text: "Move"
    //         onTriggered: displayChart.startMovingWatercraft()
    //     }
    //     MenuItem {
    //         text: "Rotate"
    //         onTriggered: displayChart.startRotatingWatercraft()
    //     }
    //     MenuSeparator {}
    //     MenuItem {
    //         text: "Rename object"
    //         onTriggered: {
    //             renameInput.text = displayChart.selectedWatercraft
    //                                ? displayChart.selectedWatercraft.name : ""
    //             renameDialog.open()
    //         }
    //     }
    //     MenuItem {
    //         text: "Delete object"
    //         onTriggered: {
    //             if (displayChart.selectedWatercraft)
    //                 displayChart.selectedWatercraft.deleteObject()
    //         }
    //     }
    //     MenuSeparator {}
    //     MenuItem {
    //         text: "Object information"
    //         onTriggered: {
    //             if (displayChart.selectedWatercraft)
    //                 displayChart.selectedWatercraftInfo()
    //         }
    //     }
    // }

    // // ── Rename dialog ────────────────────────────────────────────────────────
    // Dialog {
    //     id: renameDialog
    //     title: "Rename Object"
    //     anchors.centerIn: parent
    //     standardButtons: Dialog.Ok | Dialog.Cancel

    //     TextField {
    //         id: renameInput
    //         placeholderText: "Enter new name"
    //         width: 200
    //     }

    //     onAccepted: {
    //         if (displayChart.selectedWatercraft)
    //             displayChart.selectedWatercraft.name = renameInput.text
    //     }
    // }

    // // ── Info panel ───────────────────────────────────────────────────────────
    // Rectangle {
    //     id: infoPanel
    //     visible: false
    //     anchors { top: parent.top; left: parent.left; margins: 10 }
    //     width: 220
    //     height: infoText.implicitHeight + 20
    //     radius: 8
    //     color: "#CC000000"
    //     border.color: "#446688"
    //     border.width: 1
    //     z: 2

    //     Text {
    //         id: infoText
    //         anchors { fill: parent; margins: 10 }
    //         color: "white"
    //         font.family: "Courier New"
    //         font.pixelSize: 12
    //     }

    //     MouseArea {
    //         anchors.fill: parent
    //         onClicked: infoPanel.visible = false
    //     }
    // }

    // // ── Coordinate display ───────────────────────────────────────────────────
    // Rectangle {
    //     id: coordDisplay
    //     anchors {
    //         bottom: mapView.bottom
    //         bottomMargin: 40
    //         left: mapView.left
    //         leftMargin: 10
    //     }
    //     width: 240
    //     height: 36
    //     radius: 6
    //     color: "#CC000000"
    //     border.color: "#446688"
    //     border.width: 1
    //     z: 1

    //     property real lat: 0
    //     property real lon: 0

    //     Text {
    //         anchors.centerIn: parent
    //         text: "Lat: " + coordDisplay.lat.toFixed(6) + "   Lon: " + coordDisplay.lon.toFixed(6)
    //         color: "white"
    //         font.pixelSize: 12
    //         font.family: "Courier New"
    //     }
    // }

//     Item {
//         id: scalebarRoot
//         x: 16
//         y: 400
//         width: 200
//         height: 50
//         visible: true
//         z: 10

//         // ← explicit property to track scale changes
//         property real currentScale: mapView && mapView.mapScale ? mapView.mapScale : 0

//         property real barMeters: {
//             var scale = scalebarRoot.currentScale
//             if (!scale || scale <= 0) return 1000
//             var metersPerPixel = scale * 0.0254 / 96.0
//             var rawMeters = metersPerPixel * 150
//             var niceValues = [
//                 10, 20, 50, 100, 200, 500,
//                 1000, 2000, 5000, 10000, 20000,
//                 50000, 100000, 200000, 500000
//             ]
//             var best = niceValues[0]
//             for (var i = 0; i < niceValues.length; i++) {
//                 if (niceValues[i] <= rawMeters) best = niceValues[i]
//             }
//             return best
//         }

//         property real barPixels: {
//             var scale = scalebarRoot.currentScale
//             if (!scale || scale <= 0) return 100
//             var metersPerPixel = scale * 0.0254 / 96.0
//             return Math.max(20, Math.min(barMeters / metersPerPixel, 200))
//         }

//         property string barLabel: {
//             if (barMeters >= 1852)
//                 return (barMeters / 1852).toFixed(1) + " NM"
//             return barMeters + " m"
//         }

//         // rest of Column unchanged...
//     }

//     // ── Ruler button ─────────────────────────────────────────────────────────
//     Button {
//         id: rulerBtn
//         z: 1
//         anchors { top: parent.top; right: parent.right; margins: 10 }
//         text: checked ? "✏ Measuring..." : "📏 Ruler"
        // checkable: true
        // onCheckedChanged: checked ? displayChart.activateRuler() : displayChart.deactivateRuler()
//     }

//     // ── Place ship button ─────────────────────────────────────────────────────
//     Button {
//         id: addShipBtn
//         z: 1
//         anchors { top: rulerBtn.bottom; right: parent.right; margins: 10 }
//         text: displayChart.placingWatercraft ? "❌ Cancel" : "🚢 Place KVLCC2"
//         onClicked: {
            // if (displayChart.placingWatercraft)
            //     displayChart.cancelPlacing()
            // else
            //     displayChart.startPlacingWatercraft("KVLCC2-01")
//         }
    // }

//     // ── Mode indicator ────────────────────────────────────────────────────────
//     Rectangle {
//         id: modeIndicator
//         visible: displayChart.movingWatercraft || displayChart.rotatingWatercraft
//         anchors {
//             top: addShipBtn.bottom
//             right: parent.right
//             margins: 10
//         }
//         width: 160
//         height: 30
//         radius: 6
//         color: "#CC1A3A5C"
//         border.color: "cyan"
//         border.width: 1
//         z: 1

//         Text {
//             anchors.centerIn: parent
//             text: displayChart.movingWatercraft ? "🚢 Moving — click to place"
//                                                 : "🔄 Rotating — click to confirm"
//             color: "white"
//             font.pixelSize: 11
//         }
//     }

//     // ── Ruler result panel ────────────────────────────────────────────────────
//     Rectangle {
//         id: resultPanel
//         visible: false
//         anchors {
//             bottom: parent.bottom
//             horizontalCenter: parent.horizontalCenter
//             bottomMargin: 20
//         }
//         width: 280
//         height: 44
//         radius: 8
//         color: "#CC000000"
//         z: 1

//         Text {
//             id: distanceLabel
//             anchors.centerIn: parent
//             color: "white"
//             font.pixelSize: 16
//         }

//         MouseArea {
//             anchors.fill: parent
//             onClicked: resultPanel.visible = false
//         }
//     }
// }
