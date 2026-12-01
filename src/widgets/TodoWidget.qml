import QtQuick
import "../theme"
import "../components"
import "."

Item {
    id: root

    Column {
        anchors.fill: parent
        spacing: 6

        Lb { text: "to do · " + WidgetStore.todos.filter(t => !t.done).length + " left"; color: MaterialTheme.primary; px: 9 }

        Rectangle {
            width: parent.width
            height: 30
            radius: Tokens.radius6
            color: MaterialTheme.surfaceContainerHigh

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                visible: input.text.length === 0
                text: "add a task…"
                font.family: Tokens.fontUi
                font.pixelSize: 11
                color: MaterialTheme.surfaceVariantInk
            }

            TextInput {
                id: input
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                verticalAlignment: TextInput.AlignVCenter
                activeFocusOnPress: true
                font.family: Tokens.fontUi
                font.pixelSize: 12
                color: MaterialTheme.surfaceInk
                clip: true
                onAccepted: {
                    WidgetStore.addTodo(text);
                    text = "";
                }
            }

            Lb {
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: "↵"
                px: 10
                color: MaterialTheme.primary
            }
        }

        Column {
            width: parent.width
            spacing: 2
            Repeater {
                model: WidgetStore.todos
                Row {
                    required property var modelData
                    required property int index
                    width: parent.width
                    spacing: 6

                    Rectangle {
                        width: 14
                        height: 14
                        radius: 3
                        color: modelData.done ? MaterialTheme.primary : "transparent"
                        border.width: 1
                        border.color: modelData.done ? MaterialTheme.primary : MaterialTheme.outline
                        anchors.verticalCenter: parent.verticalCenter
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: WidgetStore.toggleTodo(index) }
                    }

                    Text {
                        width: parent.width - 34
                        text: modelData.text
                        elide: Text.ElideRight
                        font.family: Tokens.fontUi
                        font.pixelSize: 11
                        color: modelData.done ? MaterialTheme.surfaceVariantInk : MaterialTheme.surfaceInk
                        font.strikeout: modelData.done
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "×"
                        font.pixelSize: 12
                        color: MaterialTheme.surfaceVariantInk
                        anchors.verticalCenter: parent.verticalCenter
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: WidgetStore.removeTodo(index) }
                    }
                }
            }
        }
    }
}
