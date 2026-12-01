import QtQuick
import "../theme"
import "../services"

// Геометрия каркаса для одного монитора. Панели не считают x/y сами:
// берут rect-ы отсюда, поэтому стыки всегда без щелей.
Item {
    id: root

    property var screen: null
    property int thickness: Math.min(4, Math.max(0, ShellState.frameThickness))
    property int cornerRadius: ShellState.frameRadius

    readonly property real scale: Tokens.scaleFor(root.screen)
    readonly property int f: Math.max(0, Math.round(root.thickness * root.scale))
    readonly property int r: Math.max(0, Math.round(root.cornerRadius * root.scale))

    readonly property int screenWidth: root.screen ? root.screen.width : 0
    readonly property int screenHeight: root.screen ? root.screen.height : 0

    readonly property int innerX: root.f
    readonly property int innerY: root.f
    readonly property int innerWidth: Math.max(0, root.screenWidth - root.f * 2)
    readonly property int innerHeight: Math.max(0, root.screenHeight - root.f * 2)

    readonly property int barHeight: Math.round(Tokens.barHeight * root.scale)
    readonly property int sidebarWidth: Math.round(ShellState.sidebarWidth * root.scale)
    readonly property bool sidebarRight: ShellState.sidebarSide === "right"
    readonly property int islandHeight: Math.round(Tokens.barIslandHeight * root.scale)
    readonly property int islandGap: Math.round(Tokens.barIslandGap * root.scale)
    readonly property int panelRadius: Math.round(Tokens.panelFreeRadius * root.scale)

    readonly property rect innerRect: Qt.rect(root.innerX, root.innerY, root.innerWidth, root.innerHeight)
    // Бар всегда во всю ширину inner; sidebar при открытии ложится поверх его левой части.
    readonly property rect barRect: Qt.rect(root.innerX, root.innerY, root.innerWidth, root.barHeight)
    readonly property rect sidebarRect: Qt.rect(root.innerX, root.innerY, root.sidebarWidth, root.innerHeight)
    readonly property rect contentRect: Qt.rect(root.innerX, root.innerY + root.barHeight, root.innerWidth, Math.max(0, root.innerHeight - root.barHeight))

    function px(v) { return Math.round(v * root.scale); }
}
