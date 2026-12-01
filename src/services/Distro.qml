pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Дистрибутив из /etc/os-release → иконка в баре (Papirus/Qogir и т.п.).
Item {
    id: root

    property string id: ""
    property string name: ""
    property string logo: ""
    property bool loaded: false

    readonly property string iconName: {
        const custom = String(root.logo || "").trim();
        if (custom) return custom;
        const map = ({
            endeavouros: "endeavouros",
            arch: "archlinux",
            archlinux: "archlinux",
            manjaro: "manjaro",
            garuda: "garuda",
            fedora: "fedora",
            ubuntu: "ubuntu",
            debian: "debian",
            linuxmint: "linuxmint",
            opensuse: "opensuse",
            "opensuse-tumbleweed": "opensuse",
            "opensuse-leap": "opensuse",
            gentoo: "gentoo",
            void: "void",
            nixos: "nixos",
            alpine: "alpine",
            pop: "pop-os"
        });
        return map[String(root.id || "").toLowerCase()] || "linux";
    }

    function _parse(text) {
        const out = ({});
        text.split("\n").forEach(line => {
            const i = line.indexOf("=");
            if (i <= 0) return;
            const key = line.slice(0, i).trim();
            let value = line.slice(i + 1).trim();
            if (value.startsWith("\"") && value.endsWith("\"")) value = value.slice(1, -1);
            out[key] = value;
        });
        root.id = out.ID || "";
        root.name = out.NAME || out.PRETTY_NAME || "";
        root.logo = out.LOGO || "";
        root.loaded = true;
    }

    Component.onCompleted: proc.running = true

    Process {
        id: proc
        command: ["bash", "-c", "cat /etc/os-release 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: if (this.text) root._parse(this.text)
        }
    }
}
