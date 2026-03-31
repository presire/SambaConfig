import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material
import QtQuick.Controls.Universal


Item {
    id: root

    property int    viewWidth:   0
    property int    viewHeight:  0
    property int    fontPadding: 0
    property bool   bDark:       false
    property var    extraParams: ({})
    property string shareName:   ""

    // Dynamic application of themes
    Material.theme:  root.bDark ? Material.Dark : Material.Light
    Universal.theme: root.bDark ? Universal.Dark : Universal.Light

    function getExtraParams() {
        var sectionType = root.shareName.toLowerCase()

        // [homes]セクション
        if (sectionType === "homes") {
            return {
                "inherit acls":         inheritAclsCombo.currentText,
                "create mask":          createMaskField.text,
                "directory mask":       directoryMaskField.text,
                "guest ok":             guestOkCombo.currentText,
                "store dos attributes": storeDosAttributesCombo.currentText,
                "force user":           forceUserField.text,
                "force group":          forceGroupField.text
            }
        }

        // [printers]セクション
        if (sectionType === "printers") {
            return {
                "printable":      printableCombo.currentText,
                "create mask":    createMaskField.text,
                "directory mask": directoryMaskField.text,
                "guest ok":       guestOkCombo.currentText,
                "printing":       printingCombo.currentText,
                "cups options":   cupsOptionsField.text,
                "max print jobs": maxPrintJobsField.text
            }
        }

        // カスタム共有セクション
        return {
            "guest ok":               guestOkCombo.currentText,
            "create mask":            createMaskField.text,
            "directory mask":         directoryMaskField.text,
            "inherit acls":           inheritAclsCombo.currentText,
            "store dos attributes":   storeDosAttributesCombo.currentText,
            "veto files":             vetoFilesField.text,
            "force group":            forceGroupField.text,
            "write list":             writeListField.text,
            "admin users":            adminUsersField.text,
            "force user":             forceUserField.text,
            "invalid users":          invalidUsersField.text,
            "read list":              readListField.text,
            "hosts allow":            hostsAllowField.text,
            "hosts deny":             hostsDenyField.text,
            "force create mode":      forceCreateModeField.text,
            "force directory mode":   forceDirectoryModeField.text,
            "inherit permissions":    inheritPermissionsCombo.currentText,
            "inherit owner":          inheritOwnerCombo.currentText,
            "hide dot files":         hideDotFilesCombo.currentText,
            "follow symlinks":        followSymlinksCombo.currentText,
            "wide links":             wideLinksCombo.currentText,
            "guest only":             guestOnlyCombo.currentText,
            "access based share enum": accessBasedShareEnumCombo.currentText,
            "vfs objects":            vfsObjectsField.text,
            "oplocks":                oplocksCombo.currentText
        }
    }

    ScrollView {
        id:            scrollView
        width:         parent.viewWidth
        height:        parent.viewHeight
        contentWidth:  tabAdvancedColumn.width
        contentHeight: tabAdvancedColumn.height
        clip:          true
        padding:       20

        ScrollBar.vertical.interactive: true

        ColumnLayout {
            id:      tabAdvancedColumn
            width:   scrollView.width - 40
            spacing: 15

            // Guest OK
            Label {
                text:           qsTr("Guest OK")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            ComboBox {
                id:               guestOkCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["guest ok"] || ""))
            }

            // Create Mask
            Label {
                text:           qsTr("Create Mask")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            TextField {
                id:               createMaskField
                text:             root.extraParams["create mask"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter create mask  Ex: 0744")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !createMaskField.text && !createMaskField.activeFocus
                    font:    createMaskField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     createMaskField.leftPadding
                        rightMargin:    createMaskField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Directory Mask
            Label {
                text:           qsTr("Directory Mask")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            TextField {
                id:               directoryMaskField
                text:             root.extraParams["directory mask"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter directory mask  Ex: 0755")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !directoryMaskField.text && !directoryMaskField.activeFocus
                    font:    directoryMaskField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     directoryMaskField.leftPadding
                        rightMargin:    directoryMaskField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Inherit ACLs (homes, custom)
            Label {
                text:           qsTr("Inherit ACLs")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers"
            }

            ComboBox {
                id:               inheritAclsCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["inherit acls"] || ""))
                visible:          root.shareName.toLowerCase() !== "printers"
            }

            // Store DOS Attributes (homes, custom)
            Label {
                text:           qsTr("Store DOS Attributes")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers"
            }

            ComboBox {
                id:               storeDosAttributesCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["store dos attributes"] || ""))
                visible:          root.shareName.toLowerCase() !== "printers"
            }

            // Force User (homes, custom)
            Label {
                text:           qsTr("Force User")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers"
            }

            TextField {
                id:               forceUserField
                text:             root.extraParams["force user"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"
                visible:          root.shareName.toLowerCase() !== "printers"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter force user name")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !forceUserField.text && !forceUserField.activeFocus
                    font:    forceUserField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     forceUserField.leftPadding
                        rightMargin:    forceUserField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Force Group (homes, custom)
            Label {
                text:           qsTr("Force Group")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers"
            }

            TextField {
                id:               forceGroupField
                text:             root.extraParams["force group"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"
                visible:          root.shareName.toLowerCase() !== "printers"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter force group name")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !forceGroupField.text && !forceGroupField.activeFocus
                    font:    forceGroupField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     forceGroupField.leftPadding
                        rightMargin:    forceGroupField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Veto Files (custom only)
            Label {
                text:           qsTr("Veto Files")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            TextField {
                id:               vetoFilesField
                text:             root.extraParams["veto files"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"
                visible:          root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter veto files pattern  Ex: /.aaa/.bbb/")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !vetoFilesField.text && !vetoFilesField.activeFocus
                    font:    vetoFilesField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     vetoFilesField.leftPadding
                        rightMargin:    vetoFilesField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Write List (custom only)
            Label {
                text:           qsTr("Write List")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            TextField {
                id:               writeListField
                text:             root.extraParams["write list"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"
                visible:          root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter write list  Ex: user1 @group1")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !writeListField.text && !writeListField.activeFocus
                    font:    writeListField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     writeListField.leftPadding
                        rightMargin:    writeListField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Admin Users (custom only)
            Label {
                text:           qsTr("Admin Users")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            TextField {
                id:               adminUsersField
                text:             root.extraParams["admin users"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"
                visible:          root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter admin users  Ex: user1 @group1")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !adminUsersField.text && !adminUsersField.activeFocus
                    font:    adminUsersField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     adminUsersField.leftPadding
                        rightMargin:    adminUsersField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Invalid Users (custom only)
            Label {
                text:           qsTr("Invalid Users")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            TextField {
                id:               invalidUsersField
                text:             root.extraParams["invalid users"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"
                visible:          root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter invalid users  Ex: root bin")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !invalidUsersField.text && !invalidUsersField.activeFocus
                    font:    invalidUsersField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     invalidUsersField.leftPadding
                        rightMargin:    invalidUsersField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Read List (custom only)
            Label {
                text:           qsTr("Read List")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            TextField {
                id:               readListField
                text:             root.extraParams["read list"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"
                visible:          root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter read list  Ex: user1 @group1")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !readListField.text && !readListField.activeFocus
                    font:    readListField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     readListField.leftPadding
                        rightMargin:    readListField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Hosts Allow (custom only)
            Label {
                text:           qsTr("Hosts Allow")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            TextField {
                id:               hostsAllowField
                text:             root.extraParams["hosts allow"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"
                visible:          root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter hosts allow  Ex: 192.168.1. 127.")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !hostsAllowField.text && !hostsAllowField.activeFocus
                    font:    hostsAllowField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     hostsAllowField.leftPadding
                        rightMargin:    hostsAllowField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Hosts Deny (custom only)
            Label {
                text:           qsTr("Hosts Deny")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            TextField {
                id:               hostsDenyField
                text:             root.extraParams["hosts deny"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"
                visible:          root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter hosts deny  Ex: 0.0.0.0/0")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !hostsDenyField.text && !hostsDenyField.activeFocus
                    font:    hostsDenyField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     hostsDenyField.leftPadding
                        rightMargin:    hostsDenyField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Force Create Mode (custom only)
            Label {
                text:           qsTr("Force Create Mode")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            TextField {
                id:               forceCreateModeField
                text:             root.extraParams["force create mode"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"
                visible:          root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter force create mode  Ex: 0644")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !forceCreateModeField.text && !forceCreateModeField.activeFocus
                    font:    forceCreateModeField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     forceCreateModeField.leftPadding
                        rightMargin:    forceCreateModeField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Force Directory Mode (custom only)
            Label {
                text:           qsTr("Force Directory Mode")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            TextField {
                id:               forceDirectoryModeField
                text:             root.extraParams["force directory mode"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"
                visible:          root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter force directory mode  Ex: 0755")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !forceDirectoryModeField.text && !forceDirectoryModeField.activeFocus
                    font:    forceDirectoryModeField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     forceDirectoryModeField.leftPadding
                        rightMargin:    forceDirectoryModeField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Inherit Permissions (custom only)
            Label {
                text:           qsTr("Inherit Permissions")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            ComboBox {
                id:               inheritPermissionsCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["inherit permissions"] || ""))
                visible:          root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            // Inherit Owner (custom only)
            Label {
                text:           qsTr("Inherit Owner")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            ComboBox {
                id:               inheritOwnerCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["inherit owner"] || ""))
                visible:          root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            // Hide Dot Files (custom only)
            Label {
                text:           qsTr("Hide Dot Files")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            ComboBox {
                id:               hideDotFilesCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["hide dot files"] || ""))
                visible:          root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            // Follow Symlinks (custom only)
            Label {
                text:           qsTr("Follow Symlinks")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            ComboBox {
                id:               followSymlinksCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["follow symlinks"] || ""))
                visible:          root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            // Wide Links (custom only)
            Label {
                text:           qsTr("Wide Links")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            ComboBox {
                id:               wideLinksCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["wide links"] || ""))
                visible:          root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            // Guest Only (custom only)
            Label {
                text:           qsTr("Guest Only")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            ComboBox {
                id:               guestOnlyCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["guest only"] || ""))
                visible:          root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            // Access Based Share Enum (custom only)
            Label {
                text:           qsTr("Access Based Share Enum")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            ComboBox {
                id:               accessBasedShareEnumCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["access based share enum"] || ""))
                visible:          root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            // VFS Objects (custom only)
            Label {
                text:           qsTr("VFS Objects")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            TextField {
                id:               vfsObjectsField
                text:             root.extraParams["vfs objects"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"
                visible:          root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter VFS objects  Ex: fruit streams_xattr")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !vfsObjectsField.text && !vfsObjectsField.activeFocus
                    font:    vfsObjectsField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     vfsObjectsField.leftPadding
                        rightMargin:    vfsObjectsField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Oplocks (custom only)
            Label {
                text:           qsTr("Oplocks")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            ComboBox {
                id:               oplocksCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["oplocks"] || ""))
                visible:          root.shareName.toLowerCase() !== "printers" && root.shareName.toLowerCase() !== "homes"
            }

            // Printable (only for [printers] section)
            Label {
                text:           qsTr("Printable")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() === "printers"
            }

            ComboBox {
                id:               printableCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["printable"] || ""))
                visible:          root.shareName.toLowerCase() === "printers"
            }

            // Printing (only for [printers] section)
            Label {
                text:           qsTr("Printing")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() === "printers"
            }

            ComboBox {
                id:               printingCombo
                model:            ["", "cups", "lprng", "sysv", "bsd"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["printing"] || ""))
                visible:          root.shareName.toLowerCase() === "printers"
            }

            // CUPS Options (only for [printers] section)
            Label {
                text:           qsTr("CUPS Options")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() === "printers"
            }

            TextField {
                id:               cupsOptionsField
                text:             root.extraParams["cups options"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"
                visible:          root.shareName.toLowerCase() === "printers"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter CUPS options  Ex: raw")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !cupsOptionsField.text && !cupsOptionsField.activeFocus
                    font:    cupsOptionsField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     cupsOptionsField.leftPadding
                        rightMargin:    cupsOptionsField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Max Print Jobs (only for [printers] section)
            Label {
                text:           qsTr("Max Print Jobs")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
                visible:        root.shareName.toLowerCase() === "printers"
            }

            TextField {
                id:               maxPrintJobsField
                text:             root.extraParams["max print jobs"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"
                visible:          root.shareName.toLowerCase() === "printers"
                validator:        IntValidator { bottom: 0 }

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter max print jobs  Ex: 100")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !maxPrintJobsField.text && !maxPrintJobsField.activeFocus
                    font:    maxPrintJobsField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     maxPrintJobsField.leftPadding
                        rightMargin:    maxPrintJobsField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Bottom spacer
            Item {
                Layout.fillHeight: true
            }
        }
    }
}
