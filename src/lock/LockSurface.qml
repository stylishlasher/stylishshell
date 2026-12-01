import QtQuick
import Quickshell
import Qt5Compat.GraphicalEffects
import "../theme"
import "../components"
import "../services"

// Экран блокировки в духе Caelestia: размытые обои, крупные часы,
// карточка входа и уведомления. Живёт внутри WlSessionLockSurface.
Rectangle {
    id: root

    readonly property real s: Tokens.scaleForSize(width, height)
    readonly property int pad: Math.round(52 * root.s)
    property real shakeX: 0

    color: MaterialTheme.surface

    Connections {
        target: Lock
        function onFailedChanged() {
            if (Lock.failed) shakeAnim.restart();
        }
    }

    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: root; property: "shakeX"; to: -12; duration: 55; easing.type: Easing.OutQuad }
        NumberAnimation { target: root; property: "shakeX"; to: 12; duration: 80; easing.type: Easing.InOutQuad }
        NumberAnimation { target: root; property: "shakeX"; to: -6; duration: 65; easing.type: Easing.InOutQuad }
        NumberAnimation { target: root; property: "shakeX"; to: 0; duration: 60; easing.type: Easing.OutQuad }
    }

    // ---- фон ----
    Image {
        id: wallpaper
        anchors.fill: parent
        source: (Wallpaper.current || ThemeGenerator.wallpaper) ? "file://" + (Wallpaper.current || ThemeGenerator.wallpaper) : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        smooth: true
        layer.enabled: true
        layer.effect: FastBlur {
            radius: Math.round(56 * root.s)
            transparentBorder: false
        }
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: MaterialTheme.alpha(MaterialTheme.surface, 0.6) }
            GradientStop { position: 0.55; color: MaterialTheme.alpha(MaterialTheme.surface, 0.72) }
            GradientStop { position: 1.0; color: MaterialTheme.alpha(MaterialTheme.surface, 0.9) }
        }
    }

    // ---- верхняя строка ----
    Row {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: root.pad
        spacing: Math.round(10 * root.s)

        Symbol { anchors.verticalCenter: parent.verticalCenter; text: "lock"; px: Math.round(18 * root.s); filled: true; color: MaterialTheme.primary }
        Lb { anchors.verticalCenter: parent.verticalCenter; text: "stylishshell"; color: MaterialTheme.primary; px: Math.round(10 * root.s) }
    }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Row {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: root.pad
        spacing: Math.round(14 * root.s)

        Lb { anchors.verticalCenter: parent.verticalCenter; text: Qt.formatDate(clock.date, "ddd d MMM").toUpperCase(); px: Math.round(10 * root.s) }
        Lb { anchors.verticalCenter: parent.verticalCenter; text: Qt.formatTime(clock.date, "HH:mm"); px: Math.round(10 * root.s); color: MaterialTheme.surfaceInk }
    }

    // ---- центр: часы + вход ----
    Column {
        id: center
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: Math.round(-10 * root.s)
        spacing: Math.round(18 * root.s)

        Num {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(clock.date, "HH:mm")
            font.pixelSize: Math.round(132 * root.s)
            color: MaterialTheme.surfaceInk
        }

        Lb {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(clock.date, "dddd, d MMMM").toUpperCase()
            px: Math.round(11 * root.s)
            color: MaterialTheme.surfaceVariantInk
        }

        Item { width: 1; height: Math.round(26 * root.s) }

        Rectangle {
            id: avatar
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.round(76 * root.s)
            height: width
            radius: width / 2
            color: MaterialTheme.alpha(MaterialTheme.surfaceContainerHigh, 0.85)
            border.width: 1
            border.color: MaterialTheme.outlineVariant

            Symbol { anchors.centerIn: parent; text: "person"; px: Math.round(34 * root.s); color: MaterialTheme.primary }
        }

        Lb {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Lock.userName
            px: Math.round(11 * root.s)
            color: MaterialTheme.surfaceInk
        }

        Rectangle {
            id: fieldCard
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.round(360 * root.s)
            height: Math.round(52 * root.s)
            radius: height / 2
            color: MaterialTheme.alpha(MaterialTheme.surfaceContainerHigh, 0.92)
            border.width: 1
            border.color: Lock.failed ? MaterialTheme.error : field.activeFocus ? MaterialTheme.primary : MaterialTheme.outlineVariant

            transform: Translate { x: root.shakeX }

            Symbol {
                id: keyIcon
                anchors.left: parent.left
                anchors.leftMargin: Math.round(18 * root.s)
                anchors.verticalCenter: parent.verticalCenter
                text: "key"
                px: Math.round(17 * root.s)
                color: Lock.failed ? MaterialTheme.error : MaterialTheme.surfaceVariantInk
            }

            TextInput {
                id: field
                anchors.left: keyIcon.right
                anchors.right: submitIcon.left
                anchors.leftMargin: Math.round(12 * root.s)
                anchors.rightMargin: Math.round(10 * root.s)
                anchors.verticalCenter: parent.verticalCenter
                echoMode: TextInput.Password
                passwordCharacter: "●"
                passwordMaskDelay: 0
                selectByMouse: true
                activeFocusOnPress: true
                font.family: Tokens.fontMono
                font.pixelSize: Math.round(15 * root.s)
                color: MaterialTheme.surfaceInk
                selectionColor: MaterialTheme.primary
                selectedTextColor: MaterialTheme.surface
                text: Lock.password
                onTextChanged: if (text !== Lock.password) Lock.password = text
                onAccepted: Lock.tryUnlock()
                Keys.onEscapePressed: { text = ""; Lock.password = ""; }

                Connections {
                    target: Lock
                    function onPasswordChanged() {
                        if (Lock.password === "" && field.text !== "") field.text = "";
                    }
                }
            }

            Lb {
                anchors.left: keyIcon.right
                anchors.leftMargin: Math.round(12 * root.s)
                anchors.verticalCenter: parent.verticalCenter
                visible: field.text.length === 0
                text: Lock.busy ? "checking…" : "password"
                px: Math.round(10 * root.s)
            }

            Rectangle {
                id: submitIcon
                anchors.right: parent.right
                anchors.rightMargin: Math.round(6 * root.s)
                anchors.verticalCenter: parent.verticalCenter
                width: Math.round(38 * root.s)
                height: width
                radius: width / 2
                color: Lock.busy ? MaterialTheme.surfaceContainerHighest : MaterialTheme.primary

                Symbol {
                    anchors.centerIn: parent
                    text: Lock.busy ? "hourglass" : "arrow_forward"
                    px: Math.round(18 * root.s)
                    color: MaterialTheme.surface
                }
                HoverHandler { cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: Lock.tryUnlock() }
            }
        }

        Lb {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Lock.failed ? (Lock.attempts > 1 ? "wrong password · try again" : "wrong password") : "press enter to unlock"
            px: Math.round(9 * root.s)
            color: Lock.failed ? MaterialTheme.error : MaterialTheme.surfaceVariantInk
        }
    }

    // ---- уведомления ----
    Column {
        anchors.right: parent.right
        anchors.rightMargin: root.pad
        anchors.verticalCenter: parent.verticalCenter
        width: Math.round(330 * root.s)
        spacing: Math.round(10 * root.s)
        visible: Notifications.list.length > 0

        Lb { text: "notifications"; px: Math.round(9 * root.s); color: MaterialTheme.surfaceVariantInk }

        Repeater {
            model: Math.min(4, Notifications.list.length)

            Rectangle {
                required property int index
                width: parent.width
                height: cardColumn.implicitHeight + Math.round(22 * root.s)
                radius: Tokens.radius12
                color: MaterialTheme.alpha(MaterialTheme.surfaceContainerHigh, 0.82)
                border.width: 1
                border.color: MaterialTheme.alpha(MaterialTheme.outlineVariant, 0.7)

                property var note: Notifications.list[index]

                Column {
                    id: cardColumn
                    anchors.fill: parent
                    anchors.margins: Math.round(11 * root.s)
                    spacing: Math.round(4 * root.s)

                    Lb {
                        width: parent.width
                        text: note && note.appName ? note.appName : "app"
                        px: Math.round(8 * root.s)
                        color: MaterialTheme.primary
                        elide: Text.ElideRight
                    }
                    Text {
                        width: parent.width
                        text: note && note.summary ? note.summary : ""
                        elide: Text.ElideRight
                        font.family: Tokens.fontUi
                        font.pixelSize: Math.round(12 * root.s)
                        font.weight: Font.DemiBold
                        color: MaterialTheme.surfaceInk
                    }
                    Text {
                        width: parent.width
                        text: note && note.body ? note.body : ""
                        elide: Text.ElideRight
                        maximumLineCount: 2
                        wrapMode: Text.Wrap
                        font.family: Tokens.fontUi
                        font.pixelSize: Math.round(11 * root.s)
                        color: MaterialTheme.surfaceVariantInk
                    }
                }

                HoverHandler { cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: if (note) Notifications.dismiss(note) }
            }
        }
    }

    // ---- нижняя строка ----
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(40 * root.s)
        spacing: Math.round(10 * root.s)

        Lb { anchors.verticalCenter: parent.verticalCenter; text: "enter"; px: Math.round(9 * root.s) }
        Lb { anchors.verticalCenter: parent.verticalCenter; text: "· unlock"; px: Math.round(9 * root.s); color: MaterialTheme.surfaceVariantInk }

        Lb {
            anchors.verticalCenter: parent.verticalCenter
            text: "· esc clears"
            px: Math.round(9 * root.s)
            color: MaterialTheme.surfaceVariantInk
        }
    }

    // Аварийный выход для dev-сессии: держать 1.2 с. Появляется только
    // после ошибки PAM, чтобы не мешать обычному входу.
    Rectangle {
        id: forceUnlock
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: root.pad
        width: forceRow.implicitWidth + Math.round(22 * root.s)
        height: Math.round(34 * root.s)
        radius: height / 2
        color: MaterialTheme.alpha(MaterialTheme.errorContainer, 0.85)
        visible: Lock.pamError.length > 0 || Lock.attempts >= 2

        Row {
            id: forceRow
            anchors.centerIn: parent
            spacing: Math.round(6 * root.s)

            Symbol { anchors.verticalCenter: parent.verticalCenter; text: "lock_open"; px: Math.round(14 * root.s); color: MaterialTheme.errorContainerInk }
            Lb {
                anchors.verticalCenter: parent.verticalCenter
                text: holdTimer.running ? "keep holding…" : "hold to force unlock"
                px: Math.round(8 * root.s)
                color: MaterialTheme.errorContainerInk
            }
        }

        HoverHandler { cursorShape: Qt.PointingHandCursor }
        MouseArea {
            anchors.fill: parent
            onPressed: holdTimer.restart()
            onReleased: holdTimer.stop()
            onCanceled: holdTimer.stop()
        }

        Timer {
            id: holdTimer
            interval: 1200
            onTriggered: Lock.unlock()
        }
    }

    NumberAnimation on opacity { from: 0; to: 1; duration: 220; easing.type: Easing.OutCubic }

    Component.onCompleted: Qt.callLater(field.forceActiveFocus)
}
