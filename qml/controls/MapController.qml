// MapController.qml

import QtQuick

QtObject {
    id: controller

    // Linked to simView.mapModel in main.qml
    property var targetMapModel: null

    function zoomIn() {
        if (targetMapModel) {
            console.log("MapController: Executing Zoom In...");
            targetMapModel.zoomIn();
        } else {
            console.warn("MapController Error: targetMapModel is null! Check your main.qml binding.");
        }
    }

    function zoomOut() {
        if (targetMapModel) {
            console.log("MapController: Executing Zoom Out...");
            targetMapModel.zoomOut();
        } else {
            console.warn("MapController Error: targetMapModel is null!");
        }
    }
}
/*import QtQuick

QtObject {
    id: controller

    // This MUST be here so the rest of the app can send the C++ model to it
    property var targetMapModel: null

    function zoomIn() {
        if (targetMapModel) {
            targetMapModel.zoomIn();
        } else {
            console.log("MapController: No model linked yet!");
        }
    }

    function zoomOut() {
        if (targetMapModel) {
            targetMapModel.zoomOut();
        }
    }
}
*/
