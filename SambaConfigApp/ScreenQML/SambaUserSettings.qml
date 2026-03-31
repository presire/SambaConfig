import QtCore
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Controls.Universal
import "../CustomQML"


Page {
    id: pageSambaUser
    title: qsTr("Samba User")
    objectName: "pageSambaUser"
    focus: true

    background: Rectangle {
        color: "transparent"
    }

    property var    parentName:     null
    property int    fontPadding:    0
    property bool   bDark:          false
    property bool   bServerMode:    true
    property bool   bBusy:          false
    property int    selectedIndex:  -1
    property string selectedUser:   ""

    MouseArea {
        id: mouseAreaGeneral
        anchors.fill: parent
        acceptedButtons: Qt.ForwardButton | Qt.BackButton

        onClicked: function(mouse) {
            if (mouse.button === Qt.ForwardButton) {
                parentName.screenMoved("", 1)
            }
            else if (mouse.button === Qt.BackButton) {
                parentName.screenMoved("", 0)
            }
        }
    }

    Component.onCompleted: {
        statusLabel.text  = qsTr("Press \"Refresh\" to load Samba users.")
        statusLabel.color = pageSambaUser.bDark ? "#aaaaaa" : "#666666"
    }

    // Connection to SambaUserManager signals.
    Connections {
        target: SambaUserManager

        function onSambaUsersLoaded(success, users, errorMessage) {
            pageSambaUser.bBusy = false
            userListModel.clear()

            if (success) {
                for (var i = 0; i < users.length; i++) {
                    userListModel.append({
                        "username": users[i].username,
                        "uid":      users[i].uid,
                        "fullName": users[i].fullName
                    })
                }

                if (users.length === 0) {
                    statusLabel.text  = qsTr("No Samba users found.")
                    statusLabel.color = pageSambaUser.bDark ? "#aaaaaa" : "#666666"
                }
                else {
                    statusLabel.text = qsTr("%1 user(s) found.").arg(users.length)
                    statusLabel.color = pageSambaUser.bDark ? "#aaaaaa" : "#666666"
                }
            }
            else {
                statusLabel.text  = qsTr("Failed to load Samba users: %1").arg(errorMessage)
                statusLabel.color = "crimson"
            }

            pageSambaUser.selectedIndex = -1
            pageSambaUser.selectedUser  = ""
        }

        function onUserCreated(success, userName, users, errorMessage) {
            pageSambaUser.bBusy = false

            if (success) {
                completePopup.viewTitle = qsTr("User \"%1\" has been created successfully.").arg(userName)
                completePopup.open()
                fnUpdateUserList(users)
            }
            else {
                errorPopup.viewTitle = qsTr("Failed to create user \"%1\": %2").arg(userName).arg(errorMessage)
                errorPopup.open()
            }
        }

        function onUserDeleted(success, userName, users, errorMessage) {
            pageSambaUser.bBusy = false

            if (success) {
                completePopup.viewTitle = qsTr("User \"%1\" has been deleted successfully.").arg(userName)
                completePopup.open()
                fnUpdateUserList(users)
            }
            else {
                errorPopup.viewTitle = qsTr("Failed to delete user \"%1\": %2").arg(userName).arg(errorMessage)
                errorPopup.open()
            }
        }

        function onPasswordChanged(success, userName, errorMessage) {
            pageSambaUser.bBusy = false

            if (success) {
                completePopup.viewTitle = qsTr("Password for user \"%1\" has been changed successfully.").arg(userName)
                completePopup.open()
            }
            else {
                errorPopup.viewTitle = qsTr("Failed to change password for user \"%1\": %2").arg(userName).arg(errorMessage)
                errorPopup.open()
            }
        }
    }

    function fnReloadUsers() {
        pageSambaUser.bBusy = true
        pageSambaUser.selectedIndex = -1
        pageSambaUser.selectedUser  = ""
        SambaUserManager.loadSambaUsers()
    }

    function fnUpdateUserList(users) {
        userListModel.clear()
        pageSambaUser.selectedIndex = -1
        pageSambaUser.selectedUser  = ""

        for (var i = 0; i < users.length; i++) {
            userListModel.append({
                "username": users[i].username,
                "uid":      users[i].uid,
                "fullName": users[i].fullName
            })
        }

        statusLabel.text  = qsTr("%1 user(s) found.").arg(users.length)
        statusLabel.color = pageSambaUser.bDark ? "#aaaaaa" : "#666666"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15

        // Title
        Label {
            text: qsTr("Samba User Management")
            font.pointSize: 18 + pageSambaUser.fontPadding
            font.bold: true
            Layout.alignment: Qt.AlignHCenter
        }

        // Action buttons row
        RowLayout {
            spacing: 15
            Layout.alignment: Qt.AlignHCenter

            Button {
                id: btnAddUser
                text: qsTr("Add User")
                implicitWidth: 160
                implicitHeight: 40
                font.pointSize: 12 + pageSambaUser.fontPadding
                enabled: !pageSambaUser.bBusy

                contentItem: Label {
                    text: parent.text
                    font: parent.font
                    opacity: enabled ? 1.0 : 0.3
                    color: pageSambaUser.bDark ? parent.pressed ? "#cccccc" : "#ffffff" : parent.pressed ? "#333333" : "#000000"
                    horizontalAlignment: Label.AlignHCenter
                    verticalAlignment: Label.AlignVCenter
                    elide: Label.ElideRight
                }

                background: Rectangle {
                    implicitWidth: parent.width
                    implicitHeight: parent.height
                    color: parent.pressed ? "#20a81a" : "transparent"
                    opacity: enabled ? 1 : 0.3
                    border.color: parent.pressed ? "#10980a" : "#20a81a"
                    border.width: parent.pressed ? 3 : 2
                    radius: 2
                }

                onClicked: {
                    // Build current Samba users list as plain JS objects for C++.
                    var currentSambaUsers = []
                    for (var i = 0; i < userListModel.count; i++) {
                        var item = userListModel.get(i)
                        currentSambaUsers.push({"username": item.username, "uid": item.uid, "fullName": item.fullName})
                    }

                    // Get available Linux users (UID >= 1000, excluding existing Samba users).
                    var availableUsers = SambaUserManager.getAvailableLinuxUsers(currentSambaUsers)

                    var component = Qt.createComponent("qrc:/qt/qml/Main/CustomQML/AddUserDialog.qml")
                    if (component.status === Component.Ready) {
                        var dialog = component.createObject(pageSambaUser, {
                            bDark: pageSambaUser.bDark,
                            fontPadding: pageSambaUser.fontPadding,
                            linuxUserModel: availableUsers
                        })
                        addUserDialogConnection.target = dialog
                        dialog.show()
                    }
                }
            }

            Button {
                id: btnDeleteUser
                text: qsTr("Delete User")
                implicitWidth: 160
                implicitHeight: 40
                font.pointSize: 12 + pageSambaUser.fontPadding
                enabled: !pageSambaUser.bBusy && pageSambaUser.selectedIndex >= 0

                contentItem: Label {
                    text: parent.text
                    font: parent.font
                    opacity: enabled ? 1.0 : 0.3
                    color: enabled ? (parent.pressed ? "#ff6666" : "crimson") : (pageSambaUser.bDark ? "#666666" : "#999999")
                    horizontalAlignment: Label.AlignHCenter
                    verticalAlignment: Label.AlignVCenter
                    elide: Label.ElideRight
                }

                background: Rectangle {
                    implicitWidth: parent.width
                    implicitHeight: parent.height
                    color: parent.pressed ? "crimson" : "transparent"
                    opacity: enabled ? 1 : 0.3
                    border.color: enabled ? (parent.pressed ? "#cc0000" : "crimson") : "#999999"
                    border.width: parent.pressed ? 3 : 2
                    radius: 2
                }

                onClicked: {
                    var component = Qt.createComponent("qrc:/qt/qml/Main/CustomQML/DeleteUserDialog.qml")
                    if (component.status === Component.Ready) {
                        var dialog = component.createObject(pageSambaUser, {
                            bDark: pageSambaUser.bDark,
                            fontPadding: pageSambaUser.fontPadding,
                            userName: pageSambaUser.selectedUser
                        })
                        deleteUserDialogConnection.target = dialog
                        dialog.show()
                    }
                }
            }

            Button {
                id: btnChangePassword
                text: qsTr("Change Password")
                implicitWidth: 200
                implicitHeight: 40
                font.pointSize: 12 + pageSambaUser.fontPadding
                enabled: !pageSambaUser.bBusy && pageSambaUser.selectedIndex >= 0

                contentItem: Label {
                    text: parent.text
                    font: parent.font
                    opacity: enabled ? 1.0 : 0.3
                    color: pageSambaUser.bDark ? parent.pressed ? "#cccccc" : "#ffffff" : parent.pressed ? "#333333" : "#000000"
                    horizontalAlignment: Label.AlignHCenter
                    verticalAlignment: Label.AlignVCenter
                    elide: Label.ElideRight
                }

                background: Rectangle {
                    implicitWidth: parent.width
                    implicitHeight: parent.height
                    color: parent.pressed ? "#20a81a" : "transparent"
                    opacity: enabled ? 1 : 0.3
                    border.color: parent.pressed ? "#10980a" : "#20a81a"
                    border.width: parent.pressed ? 3 : 2
                    radius: 2
                }

                onClicked: {
                    var component = Qt.createComponent("qrc:/qt/qml/Main/CustomQML/ChangePasswordDialog.qml")
                    if (component.status === Component.Ready) {
                        var dialog = component.createObject(pageSambaUser, {
                            bDark: pageSambaUser.bDark,
                            fontPadding: pageSambaUser.fontPadding,
                            userName: pageSambaUser.selectedUser
                        })
                        changePasswordDialogConnection.target = dialog
                        dialog.show()
                    }
                }
            }

            Button {
                id: btnRefresh
                text: qsTr("Refresh")
                implicitWidth: 120
                implicitHeight: 40
                font.pointSize: 12 + pageSambaUser.fontPadding
                enabled: !pageSambaUser.bBusy

                contentItem: Label {
                    text: parent.text
                    font: parent.font
                    opacity: enabled ? 1.0 : 0.3
                    color: pageSambaUser.bDark ? parent.pressed ? "#cccccc" : "#ffffff" : parent.pressed ? "#333333" : "#000000"
                    horizontalAlignment: Label.AlignHCenter
                    verticalAlignment: Label.AlignVCenter
                    elide: Label.ElideRight
                }

                background: Rectangle {
                    implicitWidth: parent.width
                    implicitHeight: parent.height
                    color: parent.pressed ? "#3080e0" : "transparent"
                    opacity: enabled ? 1 : 0.3
                    border.color: parent.pressed ? "#2060c0" : "#3080e0"
                    border.width: parent.pressed ? 3 : 2
                    radius: 2
                }

                onClicked: {
                    fnReloadUsers()
                }
            }
        }

        // Header row for the user list
        Rectangle {
            Layout.fillWidth: true
            height: 40
            color: pageSambaUser.bDark ? "#404040" : "#d0d0d0"
            radius: 2

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 15
                anchors.rightMargin: 15
                spacing: 10

                Label {
                    text: qsTr("Username")
                    font.pointSize: 12 + pageSambaUser.fontPadding
                    font.bold: true
                    Layout.preferredWidth: parent.width * 0.35
                    elide: Label.ElideRight
                }

                Label {
                    text: qsTr("UID")
                    font.pointSize: 12 + pageSambaUser.fontPadding
                    font.bold: true
                    Layout.preferredWidth: parent.width * 0.15
                    elide: Label.ElideRight
                }

                Label {
                    text: qsTr("Full Name")
                    font.pointSize: 12 + pageSambaUser.fontPadding
                    font.bold: true
                    Layout.fillWidth: true
                    elide: Label.ElideRight
                }
            }
        }

        // User list
        ListView {
            id: userListView
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            model: ListModel {
                id: userListModel
            }

            delegate: Rectangle {
                width: userListView.width
                height: 45
                color: {
                    if (index === pageSambaUser.selectedIndex) {
                        return pageSambaUser.bDark ? "#2a5a2a" : "#c0e8c0"
                    }
                    return index % 2 === 0 ? (pageSambaUser.bDark ? "#2a2a2a" : "#f5f5f5")
                                           : (pageSambaUser.bDark ? "#333333" : "#ffffff")
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 15
                    anchors.rightMargin: 15
                    spacing: 10

                    Label {
                        text: model.username
                        font.pointSize: 12 + pageSambaUser.fontPadding
                        Layout.preferredWidth: parent.width * 0.35
                        elide: Label.ElideRight
                    }

                    Label {
                        text: model.uid
                        font.pointSize: 12 + pageSambaUser.fontPadding
                        Layout.preferredWidth: parent.width * 0.15
                        elide: Label.ElideRight
                    }

                    Label {
                        text: model.fullName
                        font.pointSize: 12 + pageSambaUser.fontPadding
                        Layout.fillWidth: true
                        elide: Label.ElideRight
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        pageSambaUser.selectedIndex = index
                        pageSambaUser.selectedUser  = model.username
                    }
                }
            }

            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded
            }
        }

        // Status row
        RowLayout {
            spacing: 10
            Layout.fillWidth: true

            BusyIndicator {
                running: pageSambaUser.bBusy
                visible: pageSambaUser.bBusy
                implicitWidth: 30
                implicitHeight: 30
            }

            Label {
                id: statusLabel
                text: ""
                font.pointSize: 11 + pageSambaUser.fontPadding
                color: pageSambaUser.bDark ? "#aaaaaa" : "#666666"
                wrapMode: Label.WordWrap
                Layout.fillWidth: true
            }
        }
    }

    // Dialog connections
    Connections {
        id: addUserDialogConnection
        target: null
        function onVisibleChanged() {
            if (target !== null && !target.visible) {
                if (target.returnValue === 0) {
                    pageSambaUser.bBusy = true
                    SambaUserManager.addUser(target.userName, target.password)
                }
                var dlg = target
                addUserDialogConnection.target = null
                dlg.destroy()
            }
        }
    }

    Connections {
        id: deleteUserDialogConnection
        target: null
        function onVisibleChanged() {
            if (target !== null && !target.visible) {
                if (target.returnValue === 0) {
                    pageSambaUser.bBusy = true
                    SambaUserManager.deleteUser(target.userName)
                }
                var dlg = target
                deleteUserDialogConnection.target = null
                dlg.destroy()
            }
        }
    }

    Connections {
        id: changePasswordDialogConnection
        target: null
        function onVisibleChanged() {
            if (target !== null && !target.visible) {
                if (target.returnValue === 0) {
                    pageSambaUser.bBusy = true
                    SambaUserManager.changePassword(target.userName, target.password)
                }
                var dlg = target
                changePasswordDialogConnection.target = null
                dlg.destroy()
            }
        }
    }

    // Success popup
    CompletePopup {
        id: completePopup
        viewTitle: ""
        positionY: 0
        viewWidth: pageSambaUser.width
        fontPadding: pageSambaUser.fontPadding
        parentName: null
    }

    // Error popup
    ErrorPopup {
        id: errorPopup
        viewTitle: ""
        positionY: 0
        viewWidth: pageSambaUser.width
        fontPadding: pageSambaUser.fontPadding
        timerTime: 5000
    }
}
