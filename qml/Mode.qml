import QtQuick
import ev_simulator

Rectangle {
    width: parent.width * 0.85
    height: parent.height * 0.25
    anchors.horizontalCenter: parent.horizontalCenter
    radius: 10
    color: bgPrimary
    border.color: currentAccent
    border.width: 2

    Text {
        property string currentMode: {
            if (vehicle.driveMode === VehicleSimulator.Eco) return "ECO";
            if (vehicle.driveMode === VehicleSimulator.Sport) return "SPORT";
            return "NORMAL";
        }

        text: currentMode
        color: currentAccent
        font.pixelSize: 48
        font.bold: true
        anchors.centerIn: parent
    }
}