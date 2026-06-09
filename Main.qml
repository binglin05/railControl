import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

Window {
    id: root
    width: 1100
    height: 780
    minimumWidth: 900
    minimumHeight: 650
    visible: true
    title: "车厢调度管理系统 — Train Dispatch"

    // 颜色主题
    readonly property color bgColor:       "#1a1a2e"
    readonly property color panelColor:    "#16213e"
    readonly property color cardColor:     "#0f3460"
    readonly property color accentColor:   "#e94560"
    readonly property color textColor:     "#eaeaea"
    readonly property color trackBgColor:  "#1c2541"
    readonly property color railColor:     "#3a506b"

    // 当前选中的车厢（全局高亮）
    property int selectedCarTrack: -1
    property int selectedCarRow: -1
    property var selectedCarData: null

    // ========== 程序启动时加载示例数据 ==========
    Component.onCompleted: {
        dispatcher.loadSampleData()
    }

    // ========== 背景 ==========
    Rectangle {
        anchors.fill: parent
        color: bgColor
    }

    // ========== 主布局 ==========
    ColumnLayout {
        anchors.fill: parent
        anchors.topMargin: 12
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        anchors.bottomMargin: 36
        spacing: 10

        // ---- 标题栏 ----
        Rectangle {
            Layout.fillWidth: true
            height: 56
            radius: 10
            color: panelColor
            border.color: "#1a3a6a"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                spacing: 16

                Rectangle {
                    width: 36; height: 36
                    radius: 8
                    color: accentColor
                    Text {
                        anchors.centerIn: parent
                        text: "🚄"
                        font.pixelSize: 20
                    }
                }

                ColumnLayout {
                    spacing: 2
                    Text {
                        text: "车厢调度管理系统"
                        font.pixelSize: 20
                        font.bold: true
                        color: textColor
                    }
                    Text {
                        text: "Train Car Dispatch Management System"
                        font.pixelSize: 11
                        color: "#8899aa"
                    }
                }

                Item { Layout.fillWidth: true }

                // 统计信息
                Rectangle {
                    color: cardColor
                    radius: 6
                    height: 36
                    width: 180
                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 8
                        Text { text: "🚃"; font.pixelSize: 16 }
                        Text {
                            text: "总车厢: "
                            color: "#8899aa"
                            font.pixelSize: 13
                        }
                        Text {
                            id: totalCarsText
                            text: "0"
                            color: "#4fc3f7"
                            font.pixelSize: 18
                            font.bold: true
                        }
                    }
                }
            }
        }

        // ---- 轨道展示区 ----
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 10
            color: panelColor
            border.color: "#1a3a6a"
            border.width: 1
            clip: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8

                Text {
                    text: "📋 编组场 · 轨道分布"
                    font.pixelSize: 14
                    font.bold: true
                    color: textColor
                }

                ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    ScrollBar.horizontal.policy: ScrollBar.AlwaysOn

                    ColumnLayout {
                        width: Math.max(parent.width, 800)
                        spacing: 10

                        // 4条轨道
                        Repeater {
                            model: 4

                            // ---- 每条轨道的视图 ----
                            Rectangle {
                                id: trackOuter
                                property int tIndex: model.index
                                property var trackModel: dispatcher.trackModel(tIndex)
                                property int trackCarCount: trackModel ? trackModel.carCount : 0

                                Layout.fillWidth: true
                                height: 90
                                radius: 8
                                color: trackBgColor
                                border.color: "#2a4a7a"
                                border.width: 1

                                // 左端轨道编号标签
                                Rectangle {
                                    id: trackLabel
                                    anchors.left: parent.left
                                    anchors.leftMargin: 6
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 48
                                    height: 60
                                    radius: 6
                                    color: cardColor
                                    border.color: railColor
                                    border.width: 1

                                    ColumnLayout {
                                        anchors.centerIn: parent
                                        spacing: 2
                                        Text {
                                            Layout.alignment: Qt.AlignHCenter
                                            text: "🚄"
                                            font.pixelSize: 16
                                        }
                                        Text {
                                            Layout.alignment: Qt.AlignHCenter
                                            text: "轨道" + (tIndex + 1)
                                            color: textColor
                                            font.pixelSize: 11
                                            font.bold: true
                                        }
                                        Text {
                                            Layout.alignment: Qt.AlignHCenter
                                            text: trackCarCount + "辆"
                                            color: "#8899aa"
                                            font.pixelSize: 10
                                        }
                                    }

                                    // 删除轨道按钮
                                    MouseArea {
                                        anchors.fill: parent
                                        acceptedButtons: Qt.RightButton
                                        onClicked: {
                                            clearMenu.popup()
                                        }

                                        Menu {
                                            id: clearMenu
                                            MenuItem {
                                                text: "清空此轨道"
                                                onTriggered: dispatcher.clearTrack(tIndex)
                                            }
                                        }
                                    }
                                }

                                // 钢轨背景线
                                Rectangle {
                                    anchors.left: trackLabel.right
                                    anchors.leftMargin: 8
                                    anchors.right: parent.right
                                    anchors.rightMargin: 8
                                    anchors.verticalCenter: parent.verticalCenter
                                    height: 4
                                    radius: 2
                                    color: railColor
                                    opacity: 0.4
                                }

                                // 车厢列表（水平排列）
                                ListView {
                                    id: carListView
                                    anchors.left: trackLabel.right
                                    anchors.leftMargin: 12
                                    anchors.right: parent.right
                                    anchors.rightMargin: 12
                                    anchors.top: parent.top
                                    anchors.topMargin: 8
                                    anchors.bottom: parent.bottom
                                    anchors.bottomMargin: 8

                                    orientation: ListView.Horizontal
                                    spacing: 8
                                    clip: true
                                    model: trackModel

                                    delegate: CarCard {
                                        trackIndex: tIndex
                                        carRow: model.index
                                        carId: model.carId
                                        carType: model.carType
                                        carName: model.carName
                                        carColor: model.carColor

                                        isSelected: (root.selectedCarTrack === tIndex && root.selectedCarRow === model.index)

                                        onCarClicked: {
                                            root.selectedCarTrack = tIndex
                                            root.selectedCarRow = model.index
                                            root.selectedCarData = model.carObject
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // 定时刷新总车厢数
            Timer {
                interval: 500
                running: true
                repeat: true
                onTriggered: {
                    let total = 0
                    for (let i = 0; i < 4; i++) {
                        let tm = dispatcher.trackModel(i)
                        if (tm) total += tm.carCount
                    }
                    totalCarsText.text = total.toString()
                }
            }
        }

        // ---- 底部控制面板 ----
        Rectangle {
            Layout.fillWidth: true
            height: 100
            radius: 10
            color: panelColor
            border.color: "#1a3a6a"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 14

                // ===== 添加车厢 =====
                GroupBox {
                    title: "➕ 添加车厢"
                    Layout.fillHeight: true
                    Layout.preferredWidth: 300
                    font.pixelSize: 12
                    label: Label {
                        text: "➕ 添加车厢"
                        color: textColor
                        font.pixelSize: 12
                        font.bold: true
                    }
                    background: Rectangle {
                        color: "transparent"
                        border.color: "#2a4a7a"
                        border.width: 1
                        radius: 6
                    }

                    RowLayout {
                        anchors.fill: parent
                        spacing: 6

                        ColumnLayout {
                            spacing: 4
                            Text { text: "类型"; color: "#8899aa"; font.pixelSize: 11 }
                            ComboBox {
                                id: typeCombo
                                model: dispatcher.carTypes
                                implicitWidth: 80
                                currentIndex: 0
                            }
                        }

                        ColumnLayout {
                            spacing: 4
                            Text { text: "型号"; color: "#8899aa"; font.pixelSize: 11 }
                            ComboBox {
                                id: nameCombo
                                model: dispatcher.carNames
                                implicitWidth: 90
                                editable: true
                                currentIndex: 0
                            }
                        }

                        ColumnLayout {
                            spacing: 4
                            Text { text: "目标轨道"; color: "#8899aa"; font.pixelSize: 11 }
                            ComboBox {
                                id: addTrackCombo
                                model: ["轨道1", "轨道2", "轨道3", "轨道4"]
                                implicitWidth: 70
                            }
                        }

                        Button {
                            text: "添加"
                            implicitHeight: 32
                            implicitWidth: 50
                            contentItem: Text {
                                text: parent.text
                                color: "white"
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            background: Rectangle {
                                radius: 5
                                color: parent.enabled ? "#4CAF50" : "#555"
                            }
                            onClicked: {
                                let t = addTrackCombo.currentIndex
                                let type = typeCombo.currentText
                                let name = nameCombo.currentText
                                if (type && name) {
                                    dispatcher.addCarToTrack(t, type, name)
                                }
                            }
                        }
                    }
                }

                // ===== 移动车厢 =====
                GroupBox {
                    title: "↔️ 移动车厢"
                    Layout.fillHeight: true
                    Layout.preferredWidth: 320
                    font.pixelSize: 12
                    label: Label {
                        text: "↔️ 移动车厢"
                        color: textColor
                        font.pixelSize: 12
                        font.bold: true
                    }
                    background: Rectangle {
                        color: "transparent"
                        border.color: "#2a4a7a"
                        border.width: 1
                        radius: 6
                    }

                    RowLayout {
                        anchors.fill: parent
                        spacing: 6

                        ColumnLayout {
                            spacing: 4
                            Text { text: "从轨道"; color: "#8899aa"; font.pixelSize: 11 }
                            ComboBox {
                                id: fromTrackCombo
                                model: ["轨道1", "轨道2", "轨道3", "轨道4"]
                                implicitWidth: 65
                            }
                        }

                        ColumnLayout {
                            spacing: 4
                            Text { text: "车厢#"; color: "#8899aa"; font.pixelSize: 11 }
                            SpinBox {
                                id: carRowSpin
                                from: 1; to: 20; value: 1
                                implicitWidth: 55
                            }
                        }

                        ColumnLayout {
                            spacing: 4
                            Text { text: "→ 目标"; color: "#8899aa"; font.pixelSize: 11 }
                            ComboBox {
                                id: toTrackCombo
                                model: ["轨道1", "轨道2", "轨道3", "轨道4"]
                                implicitWidth: 65
                            }
                        }

                        Button {
                            text: "移动"
                            implicitHeight: 32
                            implicitWidth: 50
                            contentItem: Text {
                                text: parent.text
                                color: "white"
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            background: Rectangle {
                                radius: 5
                                color: parent.enabled ? "#FF9800" : "#555"
                            }
                            onClicked: {
                                let from = fromTrackCombo.currentIndex
                                let to = toTrackCombo.currentIndex
                                let row = carRowSpin.value - 1
                                if (from !== to) {
                                    dispatcher.moveCar(from, row, to)
                                }
                            }
                        }

                        // 选中车厢快捷移动
                        Button {
                            text: "移动选中→"
                            implicitHeight: 32
                            implicitWidth: 80
                            enabled: root.selectedCarTrack >= 0
                            contentItem: Text {
                                text: parent.text
                                color: "white"
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            background: Rectangle {
                                radius: 5
                                color: parent.enabled ? "#FF9800" : "#555"
                            }
                            onClicked: {
                                if (root.selectedCarTrack >= 0 && root.selectedCarRow >= 0) {
                                    let to = toTrackCombo.currentIndex
                                    if (root.selectedCarTrack !== to) {
                                        dispatcher.moveCar(root.selectedCarTrack, root.selectedCarRow, to)
                                        root.selectedCarTrack = -1
                                        root.selectedCarRow = -1
                                        root.selectedCarData = null
                                    }
                                }
                            }
                        }
                    }
                }

                // ===== 快捷操作 =====
                ColumnLayout {
                    Layout.fillHeight: true
                    spacing: 6

                    Button {
                        text: "🗑️ 清空全部"
                        implicitWidth: 100; implicitHeight: 34
                        contentItem: Text {
                            text: parent.text
                            color: "white"
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            radius: 5
                            color: parent.enabled ? "#F44336" : "#555"
                        }
                        onClicked: {
                            root.selectedCarTrack = -1
                            root.selectedCarRow = -1
                            root.selectedCarData = null
                            dispatcher.clearAll()
                        }
                    }

                    Button {
                        text: "📥 重新加载"
                        implicitWidth: 100; implicitHeight: 34
                        contentItem: Text {
                            text: parent.text
                            color: "white"
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            radius: 5
                            color: parent.enabled ? "#2196F3" : "#555"
                        }
                        onClicked: {
                            dispatcher.clearAll()
                            dispatcher.loadSampleData()
                        }
                    }
                }
            }
        }
    }

    // ========== 消息提示 Toast ==========
    Rectangle {
        id: toast
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height + 20
        width: toastText.implicitWidth + 40
        height: 36
        radius: 18
        color: "#333333"
        opacity: 0.9
        visible: false
        z: 999

        Text {
            id: toastText
            anchors.centerIn: parent
            color: "white"
            font.pixelSize: 13
        }

        PropertyAnimation on y {
            id: toastIn
            from: root.height + 20
            to: root.height - 100
            duration: 300
            easing.type: Easing.OutCubic
        }

        PropertyAnimation on y {
            id: toastOut
            from: root.height - 100
            to: root.height + 20
            duration: 300
            easing.type: Easing.InCubic
        }

        Timer {
            id: toastTimer
            interval: 2500
            onTriggered: toastOut.start()
        }

        function show(msg) {
            toastText.text = msg
            toast.visible = true
            toastIn.start()
            toastTimer.restart()
        }
    }

    // 连接 Dispatcher 信号 → 显示 Toast
    Connections {
        target: dispatcher
        function onCarAdded(trackIndex, info) {
            toast.show("✅ 添加 " + info + " 到轨道" + (trackIndex + 1))
        }
        function onCarRemoved(trackIndex, info) {
            toast.show("🗑️ 从轨道" + (trackIndex + 1) + " 移除 " + info)
        }
        function onCarMoved(fromTrack, toTrack, info) {
            toast.show("↔️ " + info + " : 轨道" + (fromTrack + 1) + " → 轨道" + (toTrack + 1))
        }
    }

    // ========== 底盘状态栏 ==========
    Rectangle {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 24
        color: "#0d1117"
        opacity: 0.8
        z: 999

        Text {
            anchors.centerIn: parent
            text: "🚄 车厢调度管理系统 v1.0  |  点击车厢选中  |  右键轨道清空  |  支持 6 种车厢类型"
            color: "#556677"
            font.pixelSize: 11
        }
    }

    // ====================================================================
    //  车厢卡片组件 (CarCard)
    // ====================================================================
    component CarCard: Rectangle {
        property int trackIndex: -1
        property int carRow: -1
        property int carId: 0
        property string carType: ""
        property string carName: ""
        property color carColor: "#607D8B"
        property bool isSelected: false

        signal carClicked()

        width: carTypeText.implicitWidth + 50
        height: 70
        radius: 6
        color: isSelected ? Qt.lighter(carColor, 1.4) : Qt.darker(carColor, 1.3)
        border.width: isSelected ? 3 : 1
        border.color: isSelected ? "#FFD700" : Qt.lighter(carColor, 1.2)

        // 悬停和选中动画
        Behavior on border.width { NumberAnimation { duration: 150 } }
        Behavior on color { ColorAnimation { duration: 150 } }

        // 点击选中
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            hoverEnabled: true

            onEntered: {
                if (!isSelected)
                    parent.color = Qt.lighter(carColor, 1.1)
            }
            onExited: {
                if (!isSelected)
                    parent.color = Qt.darker(carColor, 1.3)
            }
            onClicked: (mouse) => {
                if (mouse.button === Qt.LeftButton) {
                    parent.carClicked()
                } else if (mouse.button === Qt.RightButton) {
                    deleteMenu.popup()
                }
            }

            Menu {
                id: deleteMenu
                MenuItem {
                    text: "❌ 移除此车厢"
                    onTriggered: {
                        dispatcher.removeCarFromTrack(trackIndex, carRow)
                        if (root.selectedCarTrack === trackIndex && root.selectedCarRow === carRow) {
                            root.selectedCarTrack = -1
                            root.selectedCarRow = -1
                            root.selectedCarData = null
                        }
                    }
                }
            }
        }

        // 车厢内部布局
        ColumnLayout {
            anchors.centerIn: parent
            spacing: 2

            // 车厢编号（顶部小标签）
            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                width: carIdText.implicitWidth + 10
                height: 16
                radius: 3
                color: Qt.rgba(0, 0, 0, 0.3)
                Text {
                    id: carIdText
                    anchors.centerIn: parent
                    text: "#" + carId
                    color: "white"
                    font.pixelSize: 9
                    font.bold: true
                }
            }

            // 车厢类型
            Text {
                id: carTypeText
                Layout.alignment: Qt.AlignHCenter
                text: carType
                color: "white"
                font.pixelSize: 13
                font.bold: true
            }

            // 车厢型号
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: carName
                color: Qt.rgba(1, 1, 1, 0.7)
                font.pixelSize: 10
                elide: Text.ElideRight
                maximumLineCount: 1
            }
        }
    }
}
