import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

// Root object required by Quickshell
ShellRoot {
    property bool isWifiMenuOpen: false
    property bool isConnectingNetwork: false
    property real morphOriginX: 0
    property real morphOriginY: 0
    property real morphOriginWidth: 0
    property real morphOriginHeight: 0


    // A Window that is anchored by wayland to the screen's edges
    PanelWindow {
        id: mainWindow
        anchors {
            top: true
            left: true
            right: true
        }

        WlrLayershell.layer: WlrLayer.Top

        // Sets height of window
        implicitHeight: 900

        // Reserves space at the top of the screen
        exclusiveZone: 28

        // Transparent dark background
        color: "transparent"

        mask: Region {
            Region {
                width: isWifiMenuOpen ? 9999 : 0
                height: isWifiMenuOpen ? 9999 : 0
            }

            Region {
                item: leftRowBg
            }

            Region {
                item: centerNotch
            }

            Region {
                item: rightRowBg
            }

            Region {
                item: morphSurface
            }
        }

        Timer {
            id: closeTimer
            interval: 550
        }

        // Master Container
        RowLayout {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            spacing: 12

            // Left Side Layout
            Rectangle {
                id: leftRowBg
                Layout.preferredHeight: 28
                Layout.preferredWidth: leftRow.width + 24
                Layout.topMargin: 4
                color: (isWifiMenuOpen || closeTimer.running) ? "transparent" : "#80231b18"
                radius: 15

                Row {
                    id: leftRow
                    anchors.centerIn: parent
                    spacing: 12
                    state: isWifiMenuOpen ? "hidden" : "visible"

                    states: [
                        State {
                            name: "visible"
                            PropertyChanges { target: leftRow; opacity: 1.0 }
                        },
                        State {
                            name: "hidden"
                            PropertyChanges { target: leftRow; opacity: 0.0 }
                        }
                    ]

                    transitions: [
                        Transition {
                            from: "visible"
                            to: "hidden"
                            NumberAnimation { target: leftRow; property: "opacity"; duration: 0 }
                        },
                        Transition {
                            from: "hidden"
                            to: "visible"
                            SequentialAnimation {
                                PauseAnimation { duration: 550 }
                                NumberAnimation { target: leftRow; property: "opacity"; duration: 150 }
                            }
                        }
                    ]

                    // Stacked Network Speeds        
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 55

                        Text { 
                            id: upText
                            text: "0.0 KB/s "
                            color: "#fcf0e3"
                            font.pixelSize: 9 
                            anchors.right: parent.right
                        }

                        Text { 
                            id: downText
                            text: "0.0 KB/s "
                            color: "#fcf0e3"
                            font.pixelSize: 9
                            anchors.right: parent.right
                        }
                    
                        Process {
                            command: ["bash", "/home/qba/quickshell/network.sh"]
                            running: true

                            stdout: SplitParser {
                                onRead: data => {
                                    let speeds = data.trim().split(" ");
                                    if (speeds.length === 2) {
                                        downText.text = speeds[0] + " KB/s "
                                        upText.text = speeds[1] + " KB/s "
                                    }
                                }
                            }
                        }
                    }

                    // Volume Icon
                    Text {
                        id: volumeIcon
                        text: "󰕾"
                        color: "#fcf0e3" 
                        font.pixelSize: 15
                        anchors.verticalCenter: parent.verticalCenter
                        width: 10
                        horizontalAlignment: Text.AlignHCenter
                        scale: volumeMouse.pressed ? 0.8 : (volumeMouse.containsMouse ? 1.2 : 1.0)

                        Behavior on scale {
                            NumberAnimation {
                                duration: 150
                                easing.type: Easing.OutBack
                            }
                        }

                        MouseArea {
                            id: volumeMouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            hoverEnabled: true
                            onClicked: {
                                toggleMute.running = true
                            }
                        }

                        // One shot process for muting/unmuting when clicked
                        Process {
                            id: toggleMute
                            command: ["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]
                        }

                        // Continuous process listening to script
                        Process {
                            command: ["bash", "/home/qba/quickshell/volume.sh"]
                            running: true
                            stdout: SplitParser {
                                onRead: data => {
                                    let vol = data.trim();
                                    
                                    if (vol === "MUTED" || vol === "0") {
                                        volumeIcon.text = "󰖁"; // Crossed out speaker
                                        volumeIcon.color = "#dc143c"; // Crimson red!
                                    } else {
                                        volumeIcon.color = "#fcf0e3"; // Reset to warm cream
                                        
                                        let num = parseInt(vol);
                                        if (num < 50) {
                                            volumeIcon.text = "󰖀"; // 1-wave speaker
                                        } else {
                                            volumeIcon.text = "󰕾"; // 3-wave speaker
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Mic Icon
                    Text {
                        id: micIcon
                        text: "󰍬"
                        color: "#fcf0e3"
                        font.pixelSize: 15
                        anchors.verticalCenter: parent.verticalCenter
                        width: 10
                        horizontalAlignment: Text.AlignHCenter
                        scale: micMouse.pressed ? 0.8 : (micMouse.containsMouse ? 1.2 : 1.0)

                        Behavior on scale {
                            NumberAnimation {
                                duration: 150
                                easing.type: Easing.OutBack
                            }
                        }

                        MouseArea {
                            id: micMouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            hoverEnabled: true
                            onClicked: {
                                toggleMic.running = true
                            }
                        }

                        Process {
                            id: toggleMic
                            command: ["wpctl", "set-mute", "@DEFAULT_AUDIO_SOURCE@", "toggle"]
                        }

                        Process {
                            command: ["bash", "/home/qba/quickshell/mic.sh"]
                            running: true

                            stdout: SplitParser {
                                onRead: data => {
                                    let status = data.trim();

                                    if (status === "MUTED") {
                                        micIcon.text = "󰍭";
                                        micIcon.color = "#dc143c";
                                    } else {
                                        micIcon.text = "󰍬";
                                        micIcon.color = "#fcf0e3";
                                    }
                                }
                            }
                        }
                    }

                    // Bell Icon
                    Text {
                        id: bellIcon
                        text: "󰂚"
                        color: "#fcf0e3"
                        font.pixelSize: 15
                        anchors.verticalCenter: parent.verticalCenter
                        width: 10
                        horizontalAlignment: Text.AlignHCenter
                        scale: bellMouse.pressed ? 0.8 : (bellMouse.containsMouse ? 1.2 : 1.0)

                        Behavior on scale {
                            NumberAnimation {
                                duration: 150
                                easing.type: Easing.OutBack
                            }
                        }

                        MouseArea {
                            id: bellMouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            hoverEnabled: true

                            onClicked: {
                                toggleDnd.running = true
                            }
                        }

                        Process {
                            id: toggleDnd
                            command: ["bash", "/home/qba/quickshell/dnd.sh", "toggle"]
                        }

                        Process {
                            command: ["bash", "/home/qba/quickshell/dnd.sh"]
                            running: true
                            stdout: SplitParser {
                                onRead: data => {
                                    let status = data.trim();
                                    if (status === "MUTED") {
                                        bellIcon.text = "󰂛";
                                        bellIcon.color = "#dc143c";
                                    } else {
                                        bellIcon.text = "󰂚";
                                        bellIcon.color = "#fcf0e3"
                                    }
                                }
                            }
                        }
                    }

                    // Wifi Icon
                    Text {
                        id: wifiIcon
                        text: "󰤭"
                        color: "#80fcf0e3"
                        font.pixelSize: 15
                        anchors.verticalCenter: parent.verticalCenter
                        width: 10
                        horizontalAlignment: Text.AlignHCenter
                        scale: wifiMouse.pressed ? 0.8 : (wifiMouse.containsMouse ? 1.2 : 1.0)

                        Behavior on scale {
                            NumberAnimation {
                                duration: 150
                                easing.type: Easing.OutBack
                            }
                        }

                        MouseArea {
                            id: wifiMouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            hoverEnabled: true
                            onClicked: {
                                let pos = leftRowBg.mapToItem(null, 0, 0)

                                morphOriginX = pos.x
                                morphOriginY = pos.y
                                morphOriginWidth = leftRowBg.width
                                morphOriginHeight = leftRowBg.height

                                isWifiMenuOpen = true
                            }
                        }

                        Process {
                            command: ["bash", "/home/qba/quickshell/wifi.sh"]
                            running: true
                            stdout: SplitParser {
                                onRead: data => {
                                    let sig = data.trim();

                                    if (sig === "DISCONNECTED" || sig === "") {
                                        wifiIcon.text = "󰤭";
                                        wifiIcon.color = "#80fcf0e3";
                                    } else {
                                        wifiIcon.color = "#fcf0e3";

                                        let num = parseInt(sig);

                                        if (num > 80) wifiIcon.text = "󰤨";
                                        else if (num > 60) wifiIcon.text = "󰤥"; 
                                        else if (num > 40) wifiIcon.text = "󰤢"; 
                                        else if (num > 20) wifiIcon.text = "󰤟"; 
                                        else wifiIcon.text = "󰤯";
                                    }
                                }
                            }
                        }
                    }

                    // Remaining Tray Icons
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "  " 
                        color: "#fcf0e3" 
                        font.pixelSize: 13
                    }

                    // Battery
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 34
                        height: 18
                        radius: 6
                        color: "#728c5a"
                        
                        Text { 
                            id: batteryText
                            anchors.centerIn: parent
                            text: "..." 
                            color: "#231b18" 
                            font.pixelSize: 11 
                            font.bold: true
                        }

                        Process {
                            // A continuous bash loop that reads raw hardware files
                            command: ["bash", "-c", "while true; do cat /sys/class/power_supply/BAT*/capacity | head -n 1; sleep 10; done"]

                            // Makes it so this runs immediately
                            running: true

                            // Updates text property on bash script print
                            stdout: SplitParser { 
                                onRead: data => batteryText.text = data.trim()
                            }

                            // Error handling
                            stderr: SplitParser {
                                onRead: err => console.log("Battery Script Error: " + err)
                            }
                        }
                    }
                }
            }

            // Center Side Layout - Workspace Info Notch

            Row {
                id: centerNotch
                Layout.alignment: Qt.AlignTop
                spacing: 0

                // Fixes ugly overlapping colours by forcing QML to render the shapes as a solid texture
                // before applying the opacity to the whole thing
                layer.enabled: true
                opacity: 0.8

                Shape {
                    width: 32
                    height: 26
                    ShapePath {
                        fillColor: "#231b18"
                        strokeWidth: 0

                        // Draws a bezier curve tangent to the edges
                        PathSvg {
                            path: "M 0,0 C 20,0 12,26 32,26 L 32,0 Z"
                        }
                    }
                }

                Rectangle {
                    width: centerRow.width + 48
                    height: 26
                    color: "#231b18"
                    radius: 0

                    Row {
                        id: centerRow
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: -1
                        spacing: 8

                        Text {
                            text: "󰇄"
                            color: "#f29a76"
                            font.pixelSize: 15
                        }

                        Text {
                            text: "Desktop - Workspace 3"
                            color: "#e9c46a" // Sunlight yellow
                            font.pixelSize: 13
                            font.bold: true
                        }
                    }
                }

                Shape {
                    width: 32
                    height: 26
                    ShapePath {
                        fillColor: "#231b18"
                        strokeWidth: 0
                        
                        // Mirrored Bezier curve
                        PathSvg { 
                            path: "M 0,26 C 20,26 12,0 32,0 L 0,0 Z" 
                        }
                    }
                }
            }

            // Right Side Layout
            Rectangle {
                id: rightRowBg
                Layout.preferredHeight: 28
                Layout.preferredWidth: rightRow.width + 36
                Layout.topMargin: 4
                color: "#80231b18"
                radius: 15

                Row {
                    id: rightRow
                    anchors.centerIn: parent
                    spacing: 12

                    // Live Clock
                    Text {
                        id: timeText
                        color: "#fcf0e3"
                        font.pixelSize: 13
                        font.bold: true

                        // Native QML Timer running inline JavaScript
                        Timer {
                            interval: 1000 // updates every second
                            running: true
                            repeat: true
                            onTriggered: timeText.text = new Date().toLocaleTimeString(Qt.locale(), "hh:mm ap")
                            
                            // Called immediately on boot so that the time does not appear blank initially
                            Component.onCompleted: timeText.text = new Date().toLocaleTimeString(Qt.locale(), "hh:mm ap")
                        }
                    }

                    // Live Date
                    Text {
                        id: dateText
                        color: "#fcf0e3"
                        font.pixelSize: 13
                        opacity: 0.8

                        Timer {
                            interval: 60000
                            running: true
                            repeat: true
                            onTriggered: dateText.text = new Date().toLocaleDateString(Qt.locale(), "ddd, dd/MM")
                            
                            // Called immediately on boot so that the time does not appear blank initially                        
                            Component.onCompleted: dateText.text = new Date().toLocaleDateString(Qt.locale(), "ddd, dd/MM")
                        }
                    }
                }
            }
        }

        // Background click-off zone
        MouseArea {
            anchors.fill: parent
            visible: isWifiMenuOpen
            z: 90
            onClicked: {
                isWifiMenuOpen = false
                closeTimer.running = true
            }
        }

        Rectangle {
            id: morphSurface
            z: 100
            visible: isWifiMenuOpen || closeTimer.running

            MouseArea {
            anchors.fill: parent
            }

            state: isWifiMenuOpen ? "open" : "closed"

            states: [
                State {
                    name: "closed"
                    PropertyChanges {
                        target: morphSurface
                        x: morphOriginX
                        y: morphOriginY
                        width: morphOriginWidth
                        height: morphOriginHeight
                        radius: 15
                        color: "#80231b18"
                    }
                },
                State {
                    name: "open"
                    PropertyChanges {
                        target: morphSurface
                        x: (morphOriginX + morphOriginWidth) - 840
                        y: morphOriginY
                        width: 840
                        height: 620
                        radius: 24
                        color: "#f5231b18"
                    }
                }
            ]

            transitions: [
                Transition {
                    from: "closed"
                    to: "open"
                    SequentialAnimation {
                        PauseAnimation {
                            duration: 50
                        }
                        ParallelAnimation {
                            NumberAnimation {
                                properties: "x,width"
                                duration: 400
                                easing.type: Easing.OutQuint
                            }

                            NumberAnimation {
                                properties: "height,radius"
                                duration: 400
                                easing.type: Easing.OutBack
                            }

                            ColorAnimation {
                                duration: 250
                            }
                        }
                    }
                },
                Transition {
                    from: "open"
                    to: "closed"
                    SequentialAnimation {
                        PauseAnimation {
                            duration: 200
                        }

                        ParallelAnimation {
                            NumberAnimation {
                                properties: "x,width,height,radius"
                                duration: 350
                                easing.type: Easing.InOutCubic
                            }

                            ColorAnimation {
                                duration: 350
                            }
                        }
                    }
                }
            ]

            Item {
                anchors.fill: parent
                opacity: isWifiMenuOpen ? 1.0 : 0.0

                Behavior on opacity {
                    SequentialAnimation {
                        PauseAnimation {
                            duration: isWifiMenuOpen ? 400 : 0
                        }

                        NumberAnimation {
                            duration: 150
                        }
                    }
                }

                onOpacityChanged: {
                    if (opacity === 1.0 && isWifiMenuOpen) {
                        isConnectingNetwork = false
                        wifiListModel.clear()
                        wifiScanner.running = true
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 32
                    spacing: 32

                    Text {
                        text: "⠀⠀⠀⠀⠀⠀⠀⣀⣤⣶⣿⠷⠾⠛⠛⠛⠛⠷⠶⢶⣶⣤⣄⡀⠀⠀⠀⠀⠀⠀\n" +
                              "⠀⠀⠀⠀⣀⣴⡾⠛⠉⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠉⠛⠿⣷⣄⡀⠀⠀\n" +
                              "⠀⠀⣠⣾⠟⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠛⢿⣦⡀⠀\n" +
                              "⢠⣼⠟⠁⠀⠀⠀⠀⣠⣴⣶⣿⣿⣿⣿⣿⣿⣿⣿⣷⣦⣄⠀⠀⠀⠀⠀⠙⣧⡀\n" +
                              "⣿⡇⠀⠀⠀⢀⣴⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣦⡀⠀⠀⠀⢈⣷\n" +
                              "⣿⣿⣦⡀⣠⣾⣿⣿⣿⡿⠟⠛⠁⠁⠁⠁⠁⠁⠛⠻⢿⣿⣿⣿⣿⣆⣀⣠⣾⣿\n" +
                              "⠉⠻⣿⣿⣿⣿⣽⡿⠋⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠉⠻⣿⣿⣿⣿⣿⠟⠁\n" +
                              "⠀⠀⠈⠙⠛⣿⣿⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣹⣿⡟⠋⠁⠀⠀\n" +
                              "⠀⠀⠀⠀⠀⢿⣿⣷⣄⣀⣴⣿⣿⣿⣿⣿⣿⣿⣿⣷⣀⣀⣾⣿⣿⠇⠀⠀⠀⠀\n" +
                              "⠀⠀⠀⠀⠀⠈⠻⢿⣿⣿⣿⣿⣿⠟⠛⠛⠻⣿⣿⣿⣿⣿⡿⠛⠉⠀⠀⠀⠀⠀\n" +
                              "⠀⠀⠀⠀⠀⠀⠀⠀⠉⠉⠁⣿⡇⠀⠀⠀⠀⢸⣿⡏⠙⠋⠁⠀⠀⠀⠀⠀⠀⠀\n" +
                              "⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣿⣷⣄⠀⠀⣀⣾⣿⡇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n" +
                              "⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠙⢿⣿⣿⣿⣿⡿⠋⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀"
                        color: {
                            if (isConnectingNetwork) return "#e9c46a";
                            if (wifiListModel.count > 0 && wifiListModel.get(0).isActive) return "#728c5a";
                            return "#cc5b5b";
                        }

                        Behavior on color {
                            ColorAnimation {
                                duration: 350
                            }
                        }

                        font.family: "monospace"
                        font.pixelSize: 18
                        font.bold: false
                        Layout.alignment: Qt.AlignVCenter
                        opacity: 0.8
                    }

                    ListView {
                        id: networkList
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 8
                        model: ListModel {
                            id: wifiListModel
                        }

                        section.property: "category"
                        section.delegate: Item {
                            width: ListView.view.width

                            height: 36

                            Text {
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 8
                                text: section
                                color: "#e9c46a"
                                font.pixelSize: 12
                                font.bold: true
                                font.capitalization: Font.AllUppercase
                            }
                        }

                        delegate: Rectangle {
                            width: ListView.view.width
                            height: 40
                            color: "transparent"
                            radius: 8

                            property bool isConnecting: connectProcess.running

                            Process {
                                id: connectProcess
                                command: [
                                    "bash",
                                    "-c",
                                    'nmcli connection up id "$1" || nmcli dev wifi connect "$1"',
                                    "--",
                                    model.ssid
                                ]

                                onRunningChanged: {
                                    if (!running && isWifiMenuOpen) {
                                        isConnectingNetwork = false
                                        wifiListModel.clear()
                                        wifiScanner.running = true
                                    }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                enabled: !model.isActive && !isConnecting
                                cursorShape: Qt.PointingHandCursor
                                hoverEnabled: enabled
                                onEntered: parent.color = "#20fcf0e3"
                                onExited: parent.color = "transparent"
                                onClicked: {
                                    parent.color = "transparent"
                                    isConnectingNetwork = true
                                    connectProcess.running = true
                                }
                            }

                            Row {
                                anchors.left: parent.left
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.leftMargin: 12
                                spacing: 8

                                Text {
                                    text: model.ssid
                                    color: isConnecting ? "#e9c46a" : "#fcf0e3"
                                    font.pixelSize: 14
                                    font.bold: true
                                }

                                Text {
                                    text: isConnecting ? "(connecting...)" : "(connected)"
                                    color: isConnecting ? "#e9c46a" : "#80fcf0e3"
                                    font.pixelSize: 13
                                    visible: model.isActive || isConnecting
                                }
                            }

                            Text {
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.rightMargin: 12
                                text: model.signal + "%"
                                color: "#a0fcf0e3"
                                font.pixelSize: 12
                                visible: !isConnecting
                            }
                        }
                    }
                }

                Process {
                    id: wifiScanner
                    command: ["bash", "/home/qba/quickshell/wifiScan.sh"]
                    running: false
                    stdout: SplitParser {
                        onRead: data => {
                            let parts = data.trim().split("|");
                            if (parts.length === 4) {
                                let isActive = (parts[0] === "yes");
                                let isSaved = (parts[1] === "yes");
                                let cat = "Other Networks";
                                if (isActive) cat = "Connected";
                                else if (isSaved) cat = "Known Networks";

                                wifiListModel.append({
                                    "isActive": isActive,
                                    "isSaved": isSaved,
                                    "signal" : parts[2],
                                    "ssid" : parts[3],
                                    "category": cat
                                })
                            }
                        }
                    }
                }
            }
        }
    }
}