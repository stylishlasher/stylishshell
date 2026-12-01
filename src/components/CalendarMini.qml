import QtQuick
import "../theme"
import "."

// Календарь для сайдбара: компактный, с крупными цифрами и сворачиванием.
Rectangle {
    id: root

    property date today: new Date()
    property color cardColor: MaterialTheme.surfaceContainerHigh
    property bool collapsed: false
    property bool collapsible: true
    property real scale: 1

    signal toggleRequested()

    readonly property int expandedHeight: 214
    readonly property int collapsedHeight: 44
    implicitHeight: root.px(root.collapsed ? root.collapsedHeight : root.expandedHeight)
    height: root.implicitHeight
    Behavior on height {
        NumberAnimation {
            duration: Motion.duration(Motion.normal)
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.emphasizedDecelerate
        }
    }

    radius: Tokens.radius12
    color: root.cardColor
    clip: true

    readonly property int year: root.today.getFullYear()
    readonly property int month: root.today.getMonth()
    readonly property int firstOffset: (new Date(root.year, root.month, 1).getDay() + 6) % 7
    readonly property int days: new Date(root.year, root.month + 1, 0).getDate()

    function px(v) { return Math.round(v * root.scale); }

    Column {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: root.px(10)
        spacing: root.px(6)

        Row {
            width: parent.width - root.px(8)
            height: root.px(22)

            Lb {
                anchors.verticalCenter: parent.verticalCenter
                text: Qt.locale("en_US").monthName(root.month).toUpperCase() + " " + root.year
                color: MaterialTheme.surfaceInk
                px: root.px(12)
            }

            Item { width: Math.max(0, parent.width - root.px(240)); height: 1 }

            Lb {
                anchors.verticalCenter: parent.verticalCenter
                text: "today " + Qt.locale("en_US").toString(root.today, "d MMM").toUpperCase()
                color: MaterialTheme.primary
                px: root.px(10)
            }

            Item {
                width: root.px(20)
                height: root.px(22)

                Text {
                    anchors.centerIn: parent
                    text: root.collapsed ? "▾" : "▴"
                    font.pixelSize: root.px(13)
                    color: MaterialTheme.primary
                }

                HoverHandler { cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: root.toggleRequested() }
            }
        }

        Column {
            id: body
            width: parent.width
            spacing: root.px(6)
            opacity: root.collapsed ? 0 : 1
            visible: opacity > 0.01
            Behavior on opacity {
                NumberAnimation {
                    duration: Motion.duration(Motion.normal)
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Motion.emphasizedDecelerate
                }
            }

            Row {
                width: parent.width
                spacing: 2
                Repeater {
                    model: ["M", "T", "W", "T", "F", "S", "S"]
                    Lb {
                        required property string modelData
                        width: (parent.width - 12) / 7
                        text: modelData
                        horizontalAlignment: Text.AlignHCenter
                        color: MaterialTheme.surfaceVariantInk
                        px: root.px(10)
                    }
                }
            }

            Grid {
                id: calGrid
                width: parent.width
                columns: 7
                spacing: 2
                readonly property real cellW: (width - spacing * 6) / 7

                Repeater {
                    model: 42
                    Item {
                        required property int index
                        readonly property int day: index - root.firstOffset + 1
                        visible: day >= 1 && day <= root.days
                        width: calGrid.cellW
                        height: root.px(22)

                        Rectangle {
                            anchors.centerIn: parent
                            width: root.px(19)
                            height: width
                            radius: width / 2
                            color: day === root.today.getDate() ? MaterialTheme.primary : "transparent"
                        }

                        Text {
                            anchors.centerIn: parent
                            text: day >= 1 && day <= root.days ? day : ""
                            font.family: Tokens.fontMono
                            font.pixelSize: root.px(11)
                            font.weight: Font.Medium
                            color: day === root.today.getDate() ? MaterialTheme.primaryInk : MaterialTheme.surfaceInk
                        }
                    }
                }
            }
        }
    }
}
