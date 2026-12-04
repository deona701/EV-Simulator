import QtQuick
import QtQuick3D

// CAR
Item {
    View3D {
        id: view3d
        anchors.fill: parent

        environment: SceneEnvironment {
            backgroundMode: SceneEnvironment.Transparent
            antialiasingMode: SceneEnvironment.MSAA
            antialiasingQuality: SceneEnvironment.High
            tonemapMode: SceneEnvironment.TonemapModeFilmic
        }

        PerspectiveCamera {
            id: camera
            position: Qt.vector3d(0, 145, 440)
            eulerRotation.x: -14
            fieldOfView: 38
        }

        DirectionalLight {
            eulerRotation.x: -35
            eulerRotation.y: -45
            brightness: 1.4
            castsShadow: true
            shadowFactor: 60
            shadowFilter: 15
        }

        DirectionalLight {
            eulerRotation.x: -15
            eulerRotation.y: 65
            brightness: 0.55
            color: "#b8dcff"
        }

        DirectionalLight {
            eulerRotation.x: -20
            eulerRotation.y: 165
            brightness: 0.8
            color: currentAccent
        }

        Model {
            source: "#Rectangle"
            eulerRotation.x: -90
            y: -1
            scale: Qt.vector3d(8, 8, 1)
            receivesShadows: true
            materials: PrincipledMaterial {
                baseColor: "#06090c"
                roughness: 0.85
            }
        }

        TeslaModelS {
            id: carModel
            scale: Qt.vector3d(1, 1, 1)
            eulerRotation.y: -35

            FrameAnimation {
                id: spinAnimation
                running: true
                onTriggered: {
                    carModel.eulerRotation.y = (carModel.eulerRotation.y + frameTime * 24) % 360
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        property real lastX: 0

        onPressed: (mouse) => {
            spinAnimation.running = false
            lastX = mouse.x
        }
        onPositionChanged: (mouse) => {
            var delta = mouse.x - lastX
            carModel.eulerRotation.y += delta * 0.5
            lastX = mouse.x
        }
        onReleased: {
            spinAnimation.running = true
        }
    }
}