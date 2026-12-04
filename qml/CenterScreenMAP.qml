import QtQuick
import QtLocation
import QtPositioning

// NAVIGATION
Rectangle {
    id: root
    color: "#05070a"
    radius: 18
    border.color: "#1b2731"
    border.width: 1

    Plugin {
        id: mapPlugin
        name: "osm"

        PluginParameter {
            name: "osm.mapping.cache.disk.size"
            value: 0
        }

        PluginParameter {
            name: "osm.mapping.custom.host"
            value: "http://127.0.0.1:8080/"
        }

        PluginParameter {
            name: "osm.mapping.custom.mapcopyright"
            value: "© OpenStreetMap contributors"
        }

        PluginParameter {
            name: "osm.useragent"
            value: "EV_Simulator"
        }

        PluginParameter {
            name: "osm.mapping.providersrepository.disabled"
            value: true
        }
    }

    Rectangle {
        id: mapMask
        anchors.fill: parent
        anchors.margins: 2
        radius: 16
        color: "black"
        visible: false
        layer.enabled: true
    }

    Map {
        id: navMap
        color: "#05070a"
        anchors.fill: parent
        anchors.margins: 2
        plugin: mapPlugin
        zoomLevel: 14
        center: QtPositioning.coordinate(40.7128, -74.0060)

        activeMapType: {
            for (var i = 0; i < supportedMapTypes.length; ++i) {
                if (supportedMapTypes[i].style === MapType.CustomMap) {
                    return supportedMapTypes[i]
                }
            }
            return supportedMapTypes.length > 0 ? supportedMapTypes[supportedMapTypes.length - 1] : null
        }

        layer.enabled: true
        layer.effect: ShaderEffect {
            property var maskSource: mapMask
            fragmentShader: "qrc:/shaders/dark_map.frag.qsb"
        }

        DragHandler {
            id: drag
            target: null
            property point previousTranslation: Qt.point(0, 0)

            onTranslationChanged: {
                const delta = Qt.point(translation.x - previousTranslation.x,
                                        translation.y - previousTranslation.y)
                navMap.pan(-delta.x, -delta.y)
                previousTranslation = translation
            }

            onActiveChanged: {
                if (!active)
                    previousTranslation = Qt.point(0, 0)
            }
        }

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

            onWheel: function(event) {
                navMap.zoomLevel = Math.max(navMap.minimumZoomLevel,
                                            Math.min(navMap.maximumZoomLevel,
                                                     navMap.zoomLevel + event.angleDelta.y / 120))
            }
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 14
        width: locationLabel.implicitWidth + 40
        height: 38
        radius: 10
        color: "#e3090d12"
        border.color: "#293640"
        border.width: 1

        Rectangle {
            width: 6
            height: 6
            radius: 3
            color: currentAccent
            anchors.left: parent.left
            anchors.leftMargin: 13
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            id: locationLabel
            anchors.left: parent.left
            anchors.leftMargin: 27
            anchors.verticalCenter: parent.verticalCenter
            text: "NEW YORK CITY"
            color: "#e4e9ee"
            font.pixelSize: 10
            font.weight: Font.DemiBold
            font.letterSpacing: 1.5
        }
    }

    Rectangle {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 14
        width: zoomLabel.implicitWidth + 22
        height: 30
        radius: 8
        color: "#e3090d12"
        border.color: "#293640"
        border.width: 1

        Text {
            id: zoomLabel
            anchors.centerIn: parent
            text: "ZOOM  " + navMap.zoomLevel.toFixed(1)
            color: "#9eabb6"
            font.pixelSize: 9
            font.weight: Font.Medium
            font.letterSpacing: 1
        }
    }

    Item {
        anchors.centerIn: parent
        width: 30
        height: 30

        Rectangle {
            anchors.fill: parent
            radius: 15
            color: "#33070a0e"
            border.color: "#779eabb6"
            border.width: 1
        }

        Rectangle {
            anchors.centerIn: parent
            width: 8
            height: 8
            radius: 4
            color: currentAccent
            border.color: "#f4f7fa"
            border.width: 1
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 8
        radius: 5
        color: "#cc090d12"
        border.color: "#334754"
        border.width: 1
        implicitWidth: statusText.implicitWidth + 12
        implicitHeight: statusText.implicitHeight + 6
        visible: navMap.error !== Map.NoError

        Text {
            id: statusText
            anchors.centerIn: parent
            text: "Local tiles: 127.0.0.1:8080"
            color: "#b0b8c4"
            font.pixelSize: 11
        }
    }

}
