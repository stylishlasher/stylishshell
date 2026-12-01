pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// open-meteo без ключа. Геолокация: STYLISHSHELL_WEATHER_LAT/LON или ipinfo.io.
// Запросы идут только пока Dashboard видим.
Item {
    id: root

    property bool active: false
    property bool loading: false
    property bool ok: false
    property string error: ""
    property string city: ""
    property string timezone: ""
    property var current: null
    property var hourly: []
    property var daily: []
    property real latitude: 0
    property real longitude: 0

    readonly property string envLat: Quickshell.env("STYLISHSHELL_WEATHER_LAT") || ""
    readonly property string envLon: Quickshell.env("STYLISHSHELL_WEATHER_LON") || ""

    function refresh() {
        if (root.loading) return;
        root.loading = true;
        root.error = "";
        if (root.envLat && root.envLon) {
            root.latitude = Number(root.envLat);
            root.longitude = Number(root.envLon);
            root.city = Quickshell.env("STYLISHSHELL_WEATHER_CITY") || "local";
            root.fetchForecast();
        } else {
            locProc.running = true;
        }
    }

    function fetchForecast() {
        const lat = Number(root.latitude).toFixed(4);
        const lon = Number(root.longitude).toFixed(4);
        forecastProc.command = [
            "curl", "-s", "--max-time", "20",
            "https://api.open-meteo.com/v1/forecast?latitude=" + lat
                + "&longitude=" + lon
                + "&current=temperature_2m,weather_code,relative_humidity_2m,wind_speed_10m,apparent_temperature"
                + "&hourly=temperature_2m,weather_code"
                + "&daily=weather_code,temperature_2m_max,temperature_2m_min"
                + "&timezone=auto&forecast_days=7"
        ];
        forecastProc.running = true;
    }

    function _parseLocation(text) {
        try {
            const d = JSON.parse(text);
            if (d && d.loc) {
                const parts = String(d.loc).split(",");
                root.latitude = Number(parts[0]);
                root.longitude = Number(parts[1]);
                root.city = d.city || d.region || "";
                root.timezone = d.timezone || "";
                root.fetchForecast();
                return;
            }
        } catch (e) {}
        root.loading = false;
        root.error = "location unavailable";
    }

    function _parseForecast(text) {
        try {
            const d = JSON.parse(text);
            if (!d || !d.current || !d.hourly || !d.daily) throw new Error("bad payload");
            root.timezone = d.timezone || root.timezone;
            root.current = {
                temp: Number(d.current.temperature_2m),
                feels: Number(d.current.apparent_temperature),
                code: Number(d.current.weather_code),
                humidity: Number(d.current.relative_humidity_2m),
                wind: Number(d.current.wind_speed_10m)
            };
            const now = new Date(d.current.time).getTime();
            const times = d.hourly.time || [];
            const temps = d.hourly.temperature_2m || [];
            const codes = d.hourly.weather_code || [];
            const out = [];
            for (let i = 0; i < times.length && out.length < 12; i++) {
                if (new Date(times[i]).getTime() < now - 3600 * 1000) continue;
                out.push({
                    time: times[i],
                    temp: Number(temps[i]),
                    code: Number(codes[i])
                });
            }
            root.hourly = out;
            const dtime = d.daily.time || [];
            const dcode = d.daily.weather_code || [];
            const dmax = d.daily.temperature_2m_max || [];
            const dmin = d.daily.temperature_2m_min || [];
            const days = [];
            for (let i = 0; i < dtime.length; i++) {
                days.push({
                    date: dtime[i],
                    code: Number(dcode[i]),
                    max: Number(dmax[i]),
                    min: Number(dmin[i])
                });
            }
            root.daily = days;
            root.ok = true;
            root.error = "";
        } catch (e) {
            root.ok = false;
            root.error = "weather unavailable";
        }
        root.loading = false;
    }

    function weatherName(code) {
        const c = Number(code);
        if (c === 0) return "clear";
        if (c <= 2) return "partly cloudy";
        if (c === 3) return "overcast";
        if (c === 45 || c === 48) return "fog";
        if (c >= 51 && c <= 57) return "drizzle";
        if ((c >= 61 && c <= 67) || (c >= 80 && c <= 82)) return "rain";
        if (c >= 71 && c <= 77) return "snow";
        if (c >= 85 && c <= 86) return "snow showers";
        if (c >= 95) return "thunder";
        return "weather";
    }

    function weatherSymbol(code) {
        const c = Number(code);
        if (c === 0) return "☀";
        if (c <= 2) return "⛅";
        if (c === 3) return "☁";
        if (c === 45 || c === 48) return "≋";
        if (c >= 51 && c <= 57) return "☂";
        if ((c >= 61 && c <= 67) || (c >= 80 && c <= 82)) return "☂";
        if (c >= 71 && c <= 86) return "❄";
        if (c >= 95) return "⚡";
        return "·";
    }

    function hourLabel(iso) {
        const d = new Date(iso);
        return String(d.getHours()).padStart(2, "0") + ":00";
    }

    function dayLabel(iso) {
        return Qt.locale("en_US").toString(new Date(iso + "T12:00:00"), "ddd").toUpperCase();
    }

    onActiveChanged: if (root.active && !root.ok) root.refresh()
    Component.onCompleted: if (root.active) root.refresh()

    Process {
        id: locProc
        command: ["curl", "-s", "--max-time", "15", "https://ipinfo.io/json"]
        stdout: StdioCollector {
            onStreamFinished: root._parseLocation(this.text)
        }
        onExited: (code, status) => {
            if (code !== 0) {
                root.loading = false;
                root.error = "location unavailable";
            }
        }
    }

    Process {
        id: forecastProc
        command: ["curl", "-s", "--max-time", "20", ""]
        stdout: StdioCollector {
            onStreamFinished: root._parseForecast(this.text)
        }
        onExited: (code, status) => {
            if (code !== 0) {
                root.loading = false;
                root.error = "weather unavailable";
            }
        }
    }

    Timer {
        running: root.active
        interval: 15 * 60 * 1000
        repeat: true
        onTriggered: if (!root.loading) root.refresh()
    }
}
