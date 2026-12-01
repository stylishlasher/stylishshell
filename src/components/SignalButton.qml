import QtQuick
import "../theme"

// Базовая кнопка SIGNAL: плотная Surface, state layer, без тени и без «прыжков».
Rectangle {
    id: root

    property string label: ""
    property bool selected: false
    property bool accent: false
    property bool danger: false
    property bool active: true
    property int cornerRadius: Tokens.radius12

    signal clicked()

    implicitWidth: labelText.implicitWidth + Tokens.space32
    implicitHeight: 40
    radius: root.cornerRadius
    color: root.selected
        ? (root.danger ? MaterialTheme.errorContainer : root.accent ? MaterialTheme.primaryContainer : MaterialTheme.secondaryContainer)
        : MaterialTheme.surfaceContainerHigh
    border.width: root.selected || root.accent ? 1 : 0
    border.color: root.danger ? MaterialTheme.error : root.accent ? MaterialTheme.primary : MaterialTheme.outlineVariant
    opacity: root.active ? 1 : 0.38
    antialiasing: true
    Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }

    StateLayer {
        anchors.fill: parent
        radius: parent.radius
        hovered: hover.hovered
        pressed: tap.pressed
        selected: root.selected
        focused: root.activeFocus
        active: root.active
        danger: root.danger
    }

    Text {
        id: labelText
        anchors.centerIn: parent
        text: root.label
        textFormat: Text.PlainText
        font.family: Tokens.fontUi
        font.pixelSize: Tokens.font14
        font.weight: Font.Medium
        color: root.selected
            ? (root.danger ? MaterialTheme.errorContainerInk : root.accent ? MaterialTheme.primaryContainerInk : MaterialTheme.secondaryContainerInk)
            : (root.danger ? MaterialTheme.error : MaterialTheme.surfaceInk)
    }

    HoverHandler {
        id: hover
        cursorShape: root.active ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    TapHandler {
        id: tap
        enabled: root.active
        onTapped: root.clicked()
    }

    Keys.onReturnPressed: if (root.active) root.clicked()
    Keys.onSpacePressed: if (root.active) root.clicked()
    activeFocusOnTab: true
}
