import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import QtQuick.Controls.Material
import QtQuick.Controls.Universal


ApplicationWindow {
    id:            editWindow
    title:         index === -1 ? qsTr("Add New Share") : qsTr("Edit Share")
    width:         800
    minimumWidth:  800
    height:        600
    minimumHeight: 600
    modality:      Qt.ApplicationModal
    flags:         Qt.Dialog
    color:         bDark ? "#202020" : "#f0f0f0"

    property bool bDark:        false
    property int  fontPadding:  0
    property var  itemData:     ({})
    property int  index:        -1
    property bool isGlobal:     itemData.shareName ? itemData.shareName.toLowerCase() === "global" : false

    // Dynamic application of themes
    Material.theme:  editWindow.bDark ? Material.Dark : Material.Light
    Universal.theme: editWindow.bDark ? Universal.Dark : Universal.Light

    signal accepted(var data)
    signal rejected()

    Item {
        Shortcut {
            sequence: "Ctrl+PgUp"
            onActivated: {
                if (tabBar.currentIndex > 0) tabBar.currentIndex -= 1
            }
        }

        Shortcut {
            sequence: "Ctrl+PgDown"
            onActivated: {
                var maxIndex = editWindow.isGlobal ? 0 : 2
                if (tabBar.currentIndex < maxIndex) tabBar.currentIndex += 1
            }
        }
    }

    header: Column {
        id:      header
        width:   parent.width
        spacing: 5

        TabBar {
            id: tabBar
            width: parent.width
            clip: true
            currentIndex: 0

            background: Rectangle {
                color: editWindow.bDark ? "#353535" : "transparent"

                // タブバー下部のボーダーライン
                Rectangle {
                    width:           parent.width
                    height:          1
                    anchors.bottom:  parent.bottom
                    color:           editWindow.bDark ? "#555555" : "#c0c0c0"
                }
            }

            TabButton {
                id:             tabBasic
                text:           editWindow.isGlobal ? qsTr("Global") : qsTr("Basic")
                font.pointSize: 14 + editWindow.fontPadding
                width:          editWindow.isGlobal ? tabBar.width : undefined

                background: Rectangle {
                    color: editWindow.bDark ? stackLayout.currentIndex === 0 ? "#454570" : mouseHover.hovered ? "#404040" : "#353535"
                                            : stackLayout.currentIndex === 0 ? "#d8d8ff" : mouseHover.hovered ? "#e0e0e0" : "transparent"

                    // 右側パーティション
                    Rectangle {
                        width:          1
                        height:         parent.height * 0.6
                        anchors.right:  parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        color:          editWindow.bDark ? "#606060" : "#c0c0c0"
                        visible:        !editWindow.isGlobal
                    }
                }

                contentItem: Label {
                    id:    labelBasic
                    text:  parent.text
                    font:  parent.font
                    color: editWindow.bDark ? stackLayout.currentIndex === 0 ? Material.color(Material.Blue, Material.Shade200) : "#b0b0b0" :
                           stackLayout.currentIndex === 0 ? "#0000f0" : "black"
                    elide: Label.ElideRight

                    horizontalAlignment: Label.AlignHCenter
                    verticalAlignment:   Label.AlignVCenter
                }

                HoverHandler {
                    id: mouseHover
                    acceptedDevices: PointerDevice.Mouse
                }

                Rectangle {
                    id:      barBasic
                    y:       tabBar.height - height
                    width:   parent.width
                    height:  stackLayout.currentIndex === 0 ? 3 : 0
                    color:   editWindow.bDark ? Material.color(Material.Blue, Material.Shade200) : "#0000f0"

                    Behavior on height {
                        NumberAnimation { duration: 200 }
                    }
                }
            }

            TabButton {
                id:             tabAccess
                text:           qsTr("Access")
                font.pointSize: 14 + editWindow.fontPadding
                visible:        !editWindow.isGlobal

                background: Rectangle {
                    color: editWindow.bDark ? stackLayout.currentIndex === 1 ? "#454570" : mouseHoverAccess.hovered ? "#404040" : "#353535"
                                            : stackLayout.currentIndex === 1 ? "#d8d8ff" : mouseHoverAccess.hovered ? "#e0e0e0" : "transparent"

                    // 右側パーティション
                    Rectangle {
                        width:          1
                        height:         parent.height * 0.6
                        anchors.right:  parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        color:          editWindow.bDark ? "#606060" : "#c0c0c0"
                    }
                }

                contentItem: Label {
                    id:    labelAccess
                    text:  parent.text
                    font:  parent.font
                    color: editWindow.bDark ? stackLayout.currentIndex === 1 ? Material.color(Material.Blue, Material.Shade200) : "#b0b0b0" :
                           stackLayout.currentIndex === 1 ? "#0000f0" : "black"
                    elide: Label.ElideRight

                    horizontalAlignment: Label.AlignHCenter
                    verticalAlignment:   Label.AlignVCenter
                }

                HoverHandler {
                    id: mouseHoverAccess
                    acceptedDevices: PointerDevice.Mouse
                }

                Rectangle {
                    id:      barAccess
                    y:       tabBar.height - height
                    width:   parent.width
                    height:  stackLayout.currentIndex === 1 ? 3 : 0
                    color:   editWindow.bDark ? Material.color(Material.Blue, Material.Shade200) : "#0000f0"

                    Behavior on height {
                        NumberAnimation { duration: 200 }
                    }
                }
            }

            TabButton {
                id:             tabAdvanced
                text:           qsTr("Advanced")
                font.pointSize: 14 + editWindow.fontPadding
                visible:        !editWindow.isGlobal

                background: Rectangle {
                    color: editWindow.bDark ? stackLayout.currentIndex === 2 ? "#454570" : mouseHoverAdvanced.hovered ? "#404040" : "#353535"
                                            : stackLayout.currentIndex === 2 ? "#d8d8ff" : mouseHoverAdvanced.hovered ? "#e0e0e0" : "transparent"
                }

                contentItem: Label {
                    id:    labelAdvanced
                    text:  parent.text
                    font:  parent.font
                    color: editWindow.bDark ? stackLayout.currentIndex === 2 ? Material.color(Material.Blue, Material.Shade200) : "#b0b0b0" :
                           stackLayout.currentIndex === 2 ? "#0000f0" : "black"
                    elide: Label.ElideRight

                    horizontalAlignment: Label.AlignHCenter
                    verticalAlignment:   Label.AlignVCenter
                }

                HoverHandler {
                    id: mouseHoverAdvanced
                    acceptedDevices: PointerDevice.Mouse
                }

                Rectangle {
                    id:      barAdvanced
                    y:       tabBar.height - height
                    width:   parent.width
                    height:  stackLayout.currentIndex === 2 ? 3 : 0
                    color:   editWindow.bDark ? Material.color(Material.Blue, Material.Shade200) : "#0000f0"

                    Behavior on height {
                        NumberAnimation { duration: 200 }
                    }
                }
            }
        }
    }

    StackLayout {
        id:           stackLayout
        width:        parent.width
        height:       parent.height - header.height - buttonRow.height - 40
        currentIndex: tabBar.currentIndex

        onCurrentIndexChanged: {
            animationLayout.start()
        }

        ParallelAnimation {
            id: animationLayout

            NumberAnimation {
                target:      stackLayout
                property:    "x"
                from:        (stackLayout.width) / 2
                to:          0
                duration:    250
                easing.type: Easing.OutQuad
            }

            NumberAnimation {
                target:      stackLayout
                property:    "opacity"
                from:        0.0
                to:          1.0
                duration:    250
                easing.type: Easing.InOutQuad
            }
        }

        // Tab 0: Global or Basic
        Loader {
            id: tab0Loader
            sourceComponent: editWindow.isGlobal ? globalTabComponent : basicTabComponent
        }

        // Tab 1: Access (hidden for [global])
        EditShareTabAccess {
            id:          accessItem
            viewWidth:   parent.width
            viewHeight:  parent.height
            fontPadding: editWindow.fontPadding
            bDark:       editWindow.bDark
            bServerMode: true
            bAllUsers:   editWindow.index === -1 ? true : editWindow.itemData.bAllUsers
            users:       (editWindow.index === -1 || typeof editWindow.itemData.users === "undefined") ? [] : editWindow.itemData.users
            sambaConfig: null
            visible:     !editWindow.isGlobal
        }

        // Tab 2: Advanced (hidden for [global])
        EditShareTabAdvanced {
            id:          advancedItem
            viewWidth:   parent.width
            viewHeight:  parent.height
            fontPadding: editWindow.fontPadding
            bDark:       editWindow.bDark
            extraParams: (editWindow.index === -1 || typeof editWindow.itemData.extraParams === "undefined") ? ({}) : editWindow.itemData.extraParams
            shareName:   editWindow.index === -1 ? "" : editWindow.itemData.shareName || ""
            visible:     !editWindow.isGlobal
        }
    }

    Component {
        id: basicTabComponent

        EditShareTabBasic {
            id:          basicItem
            viewWidth:   stackLayout.width
            viewHeight:  stackLayout.height
            fontPadding: editWindow.fontPadding
            bDark:       editWindow.bDark
            bServerMode: true
            directory:   editWindow.index === -1 ? ""          : editWindow.itemData.directory   || ""
            shareName:   editWindow.index === -1 ? ""          : editWindow.itemData.shareName   || ""
            permissions: editWindow.index === -1 ? "Read Only" : editWindow.itemData.permissions || "Read Only"
            visibility:  editWindow.index === -1 ? "Visible"   : editWindow.itemData.visibility  || "Visible"
            description: editWindow.index === -1 ? ""          : editWindow.itemData.description || ""
            sambaConfig: null
        }
    }

    Component {
        id: globalTabComponent

        EditShareTabGlobal {
            id:          globalItem
            viewWidth:   stackLayout.width
            viewHeight:  stackLayout.height
            fontPadding: editWindow.fontPadding
            bDark:       editWindow.bDark
            extraParams: (editWindow.index === -1 || typeof editWindow.itemData.extraParams === "undefined") ? ({}) : editWindow.itemData.extraParams
            ports:       (editWindow.index === -1 || typeof editWindow.itemData.ports === "undefined") ? [] : editWindow.itemData.ports
        }
    }

    RowLayout {
        id: buttonRow
        height:          Math.round(parent.height / 5) > 90 ? 90 :
                         Math.round(parent.height / 5) < 70 ? 70 : Math.round(parent.height / 5)
        anchors.bottom:  parent.bottom
        anchors.right:   parent.right
        anchors.left:    parent.left
        anchors.margins: 20
        spacing:         Math.max(20, Math.min(editWindow.width * 0.025, 100))

        // Spacer
        Item {
            Layout.fillWidth: true
        }

        Button {
            id:             addBtn
            text:           index === -1 ? qsTr("Add") + "(<u>A</u>)" : qsTr("Modify") + "(<u>A</u>)"
            implicitWidth:  Math.max(150, Math.min(editWindow.width * 0.15, 250))
            implicitHeight: Math.max(35, Math.min(editWindow.height * 0.05, 70))
            font.pointSize: 12 + editWindow.fontPadding
            flat:           false

            contentItem: Label {
                text:                parent.text
                textFormat:          Label.RichText
                font:                parent.font
                opacity:             enabled ? 1.0 : 0.3
                color:               editWindow.bDark ? parent.pressed ? "#cccccc" : "#ffffff" : parent.pressed ? "#333333" : "#000000"
                elide:               Label.ElideRight
                horizontalAlignment: Label.AlignHCenter
                verticalAlignment:   Label.AlignVCenter
            }

            background: Rectangle {
                color:        parent.pressed   ? border.color : "transparent"
                opacity:      parent.pressed   ? 0.8 : 1
                border.color: editWindow.bDark ? "#10980a" : "#20a81a"
                border.width: parent.pressed   ? 0 : 2
                radius:       5
                anchors.fill: parent
            }

            onClicked: {
                var newData = {}

                if (editWindow.isGlobal) {
                    // [global]セクション
                    var globalTab = tab0Loader.item
                    newData = {
                        directory:   "",
                        shareName:   "global",
                        permissions: "",
                        visibility:  "",
                        description: "",
                        bAllUsers:   true,
                        users:       [],
                        ports:       globalTab.ports,
                        extraParams: globalTab.getExtraParams()
                    }
                }
                else {
                    // 通常の共有セクション
                    var basicTab = tab0Loader.item
                    newData = {
                        directory:   basicTab.directory,
                        shareName:   basicTab.shareName,
                        permissions: basicTab.permissions,
                        visibility:  basicTab.visibility,
                        description: basicTab.description,
                        bAllUsers:   accessItem.bAllUsers,
                        users:       accessItem.users.filter(element => { return element !== "" && element !== null && element !== undefined; }),
                        extraParams: advancedItem.getExtraParams()
                    }
                }

                editWindow.accepted(newData)
                editWindow.close()
            }

            Shortcut {
                sequence: "Alt+A"
                onActivated: {
                    addBtn.clicked()
                }
            }
        }

        Button {
            id:             cancelBtn
            text:           qsTr("Cancel") + "(<u>C</u>)"
            implicitWidth:  Math.max(150, Math.min(editWindow.width * 0.15, 250))
            implicitHeight: Math.max(35, Math.min(editWindow.height * 0.05, 70))
            font.pointSize: 12 + editWindow.fontPadding
            flat:           false

            contentItem: Label {
                text:                parent.text
                font:                parent.font
                opacity:             enabled ? 1.0 : 0.3
                color:               editWindow.bDark ? parent.pressed ? "#cccccc" : "#ffffff" : parent.pressed ? "#333333" : "#000000"
                elide:               Label.ElideRight
                horizontalAlignment: Label.AlignHCenter
                verticalAlignment:   Label.AlignVCenter
            }

            background: Rectangle {
                color:        parent.pressed   ? border.color : "transparent"
                opacity:      parent.pressed   ? 0.8 : 1
                border.color: editWindow.bDark ? "#10980a" : "#20a81a"
                border.width: parent.pressed   ? 0 : 2
                radius:       5
                anchors.fill: parent
            }

            onClicked: {
                editWindow.rejected()
                editWindow.close()
            }

            Shortcut {
                sequence: "Alt+C"
                onActivated: {
                    cancelBtn.clicked()
                }
            }
        }
    }
}
