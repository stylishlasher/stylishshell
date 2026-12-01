import QtQuick
import "../theme"

// Дизайн-холст: внутри всё меряется в пикселях макета, наружу — масштаб экрана.
Item {
    id: root

    property var screen: null
    property int designWidth: Tokens.designWidth
    property int designHeight: Tokens.designHeight

    readonly property real s: {
        if (root.screen && root.screen.width > 0 && root.screen.height > 0)
            return Math.max(0.75, Math.min(3.0, Math.min(root.screen.width / root.designWidth, root.screen.height / root.designHeight)));
        if (parent && parent.width > 0 && parent.height > 0)
            return Tokens.scaleForSize(parent.width, parent.height);
        return 1;
    }

    width: parent ? parent.width / root.s : root.designWidth
    height: parent ? parent.height / root.s : root.designHeight
    scale: root.s
    transformOrigin: Item.TopLeft
}
