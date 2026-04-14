// MapController.qml
import QtQuick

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
