import QtQuick
import Quickshell
import "../theme"
import "../components"
import "../services"

// Мини-браузер в отдельном FloatingWindow. WebEngine подключается динамически,
// чтобы шелл жил и без qt6-webengine (тогда показывается подсказка).
FloatingWindow {
    id: root

    title: "SIGNAL Browser"
    implicitWidth: 960
    implicitHeight: 620
    color: "transparent"
    visible: ShellState.browserOpen || ShellState.browserPinned

    property string url: "https://www.youtube.com"
    property string status: ""
    property var webItem: null

    function open(url) {
        if (url) root.url = url;
        ShellState.browserOpen = true;
        Qt.callLater(root._ensureWeb);
    }

    function close() {
        ShellState.browserOpen = false;
        ShellState.browserPinned = false;
    }

    function _ensureWeb() {
        if (root.webItem) {
            try { root.webItem.url = root.url; } catch (e) {}
            return;
        }
        try {
            root.webItem = Qt.createQmlObject(
                'import QtQuick; import QtWebEngine; WebEngineView { anchors.fill: parent; }',
                webHost, "signalBrowserWeb");
            root.webItem.url = root.url;
            root.webItem.loadingChanged.connect(function() { root.status = root.webItem.loading ? "loading…" : "ready"; });
            root.webItem.titleChanged.connect(function() { root.title = root.webItem.title || "SIGNAL Browser"; });
        } catch (e) {
            root.status = "qt6-webengine not installed · install it to use the browser";
        }
    }

    onVisibleChanged: if (visible) Qt.callLater(root._ensureWeb)

    Rectangle {
        anchors.fill: parent
        color: MaterialTheme.surfaceContainer
        radius: 0
        clip: true

        Column {
            anchors.fill: parent
            spacing: 0

            Rectangle {
                width: parent.width
                height: 44
                color: MaterialTheme.surfaceContainerHigh

                Row {
                    anchors.fill: parent
                    anchors.margins: 6
                    spacing: 6

                    SignalButton { label: "←"; onClicked: if (root.webItem) root.webItem.goBack() }
                    SignalButton { label: "→"; onClicked: if (root.webItem) root.webItem.goForward() }
                    SignalButton { label: "↻"; onClicked: if (root.webItem) root.webItem.reload() }

                    Rectangle {
                        width: parent.width - 330
                        height: 30
                        anchors.verticalCenter: parent.verticalCenter
                        radius: Tokens.radius6
                        color: MaterialTheme.surfaceContainerLowest

                        TextInput {
                            id: urlInput
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            verticalAlignment: TextInput.AlignVCenter
                            text: root.url
                            selectByMouse: true
                            font.family: Tokens.fontMono
                            font.pixelSize: 11
                            color: MaterialTheme.surfaceInk
                            onAccepted: {
                                root.url = text.match(/^https?:\/\//) ? text : "https://" + text;
                                if (root.webItem) root.webItem.url = root.url;
                                else root._ensureWeb();
                            }
                        }
                    }

                    SignalButton {
                        label: ShellState.browserPinned ? "unpin" : "pin"
                        selected: ShellState.browserPinned
                        onClicked: ShellState.browserPinned = !ShellState.browserPinned
                    }
                    SignalButton { label: "close"; danger: true; onClicked: root.close() }
                }
            }

            Item {
                id: webHost
                width: parent.width
                height: parent.height - 44

                Rectangle {
                    visible: !root.webItem
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 24
                    width: parent.width - 48
                    height: 64
                    radius: Tokens.radius12
                    color: MaterialTheme.surfaceContainerHigh

                    Text {
                        anchors.centerIn: parent
                        width: parent.width - 24
                        text: root.status || "loading browser…"
                        wrapMode: Text.WordWrap
                        horizontalAlignment: Text.AlignHCenter
                        font.family: Tokens.fontUi
                        font.pixelSize: 12
                        color: MaterialTheme.surfaceVariantInk
                    }
                }
            }

        }
    }
}
