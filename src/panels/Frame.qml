import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import "../theme"
import "../layout"
import "../components"

// Периметральная рамка: внешние углы 0, внутренний вырез со скруглением r.
// Одно окно на монитор, полностью click-through: это только визуальный слой.
PanelWindow {
    id: root

    required property var screenData
    property var layout: null
    property int thickness: root.layout ? root.layout.f : 0
    property int innerRadius: root.layout ? root.layout.r : 0
    property real reveal: 0
    readonly property real drawnThickness: root.thickness * root.reveal

    NumberAnimation on reveal {
        from: 0
        to: 1
        duration: Motion.duration(Motion.slow)
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.emphasizedDecelerate
    }

    screen: root.screenData
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "stylishshell-frame"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}
    visible: root.thickness > 0

    FestiveFrameDecor {
        anchors.fill: parent
    }

    Shape {
        anchors.fill: parent
        antialiasing: true
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: MaterialTheme.surfaceContainerLow
            strokeColor: "transparent"
            fillRule: ShapePath.OddEvenFill

            PathRectangle {
                x: 0
                y: 0
                width: root.width
                height: root.height
            }

            PathRectangle {
                x: root.drawnThickness
                y: root.drawnThickness
                width: Math.max(0, root.width - root.drawnThickness * 2)
                height: Math.max(0, root.height - root.drawnThickness * 2)
                radius: root.innerRadius
            }
        }
    }
}
