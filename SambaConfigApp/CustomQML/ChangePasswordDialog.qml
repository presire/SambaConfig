import QtCore
import QtQuick
import QtQuick.Controls
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Controls.Material
import QtQuick.Controls.Universal


ApplicationWindow {
    id: changePasswordDialog
    title: qsTr("Change Password")
    width: 500
    height: columnLayout.implicitHeight + 40
    minimumWidth: 500
    minimumHeight: columnLayout.implicitHeight + 40
    maximumWidth: 500
    maximumHeight: columnLayout.implicitHeight + 40

    flags: Qt.Dialog
    modality: Qt.WindowModal

    Material.theme: bDark ? Material.Dark : Material.Light
    Universal.theme: bDark ? Universal.Dark : Universal.Light
    color: bDark ? "#202020" : "#f0f0f0"

    property bool   bDark:        false
    property int    fontPadding:  0
    property int    returnValue:  1
    property string userName:     ""
    property string password:     ""

    Settings {
        id: settings
        property string style: changePasswordDialog.bDark ? "Material" : "Universal"
    }

    ColumnLayout {
        id: columnLayout
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15

        Label {
            text: qsTr("Change Password")
            font.pointSize: 14 + changePasswordDialog.fontPadding
            font.bold: true
            Layout.alignment: Qt.AlignHCenter
        }

        // Username (read-only)
        Label {
            text: qsTr("Username:")
            font.pointSize: 12 + changePasswordDialog.fontPadding
        }

        TextField {
            id: userNameDisplay
            text: changePasswordDialog.userName
            font.pointSize: 12 + changePasswordDialog.fontPadding
            readOnly: true
            Layout.fillWidth: true

            background: Rectangle {
                implicitWidth: parent.width
                implicitHeight: parent.height
                color: changePasswordDialog.bDark ? "#404040" : "#e0e0e0"
                border.color: changePasswordDialog.bDark ? "#606060" : "#c0c0c0"
                border.width: 1
                radius: 2
            }
        }

        // New Password
        Label {
            text: qsTr("New Password:")
            font.pointSize: 12 + changePasswordDialog.fontPadding
        }

        TextField {
            id: passwordInput
            text: ""
            placeholderText: qsTr("Enter new password")
            placeholderTextColor: changePasswordDialog.bDark ? "#808080" : "#a0a0a0"
            color: changePasswordDialog.bDark ? "#ffffff" : "#000000"
            font.pointSize: 12 + changePasswordDialog.fontPadding
            echoMode: TextField.Password
            passwordMaskDelay: 1000
            Layout.fillWidth: true
            focus: true

            selectByMouse: true
            renderType: Text.QtRendering

            background: Rectangle {
                implicitWidth: parent.width
                implicitHeight: parent.height
                color: changePasswordDialog.bDark ? "#303030" : "#ffffff"
                border.color: passwordInput.activeFocus
                              ? "#41cd52"
                              : changePasswordDialog.bDark ? "#606060" : "#c0c0c0"
                border.width: passwordInput.activeFocus ? 2 : 1
                radius: 2
            }
        }

        // Confirm New Password
        Label {
            text: qsTr("Confirm New Password:")
            font.pointSize: 12 + changePasswordDialog.fontPadding
        }

        TextField {
            id: confirmPasswordInput
            text: ""
            placeholderText: qsTr("Re-enter new password")
            placeholderTextColor: changePasswordDialog.bDark ? "#808080" : "#a0a0a0"
            color: changePasswordDialog.bDark ? "#ffffff" : "#000000"
            font.pointSize: 12 + changePasswordDialog.fontPadding
            echoMode: TextField.Password
            passwordMaskDelay: 1000
            Layout.fillWidth: true

            selectByMouse: true
            renderType: Text.QtRendering

            background: Rectangle {
                implicitWidth: parent.width
                implicitHeight: parent.height
                color: changePasswordDialog.bDark ? "#303030" : "#ffffff"
                border.color: confirmPasswordInput.activeFocus
                              ? "#41cd52"
                              : changePasswordDialog.bDark ? "#606060" : "#c0c0c0"
                border.width: confirmPasswordInput.activeFocus ? 2 : 1
                radius: 2
            }
        }

        // Validation error label
        Label {
            id: errorLabel
            text: ""
            font.pointSize: 10 + changePasswordDialog.fontPadding
            color: "crimson"
            wrapMode: Label.WordWrap
            Layout.fillWidth: true
            visible: text !== ""
        }

        // Buttons
        RowLayout {
            spacing: 20
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 10

            Button {
                id: okBtn
                text: qsTr("OK")
                implicitWidth: 150
                implicitHeight: 40
                font.pointSize: 12 + changePasswordDialog.fontPadding

                contentItem: Label {
                    text: parent.text
                    font: parent.font
                    opacity: enabled ? 1.0 : 0.3
                    color: changePasswordDialog.bDark ? parent.pressed ? "#cccccc" : "#ffffff" : parent.pressed ? "#333333" : "#000000"
                    horizontalAlignment: Label.AlignHCenter
                    verticalAlignment: Label.AlignVCenter
                    elide: Label.ElideRight
                }

                background: Rectangle {
                    implicitWidth: parent.width
                    implicitHeight: parent.height
                    color: "transparent"
                    opacity: enabled ? 1 : 0.3
                    border.color: parent.pressed ? "#10980a" : "#20a81a"
                    border.width: parent.pressed ? 3 : 2
                    radius: 2
                }

                onClicked: {
                    // Validate input.
                    if (passwordInput.text === "") {
                        errorLabel.text = qsTr("Password must not be empty.")
                        return
                    }

                    if (passwordInput.text !== confirmPasswordInput.text) {
                        errorLabel.text = qsTr("Passwords do not match.")
                        return
                    }

                    changePasswordDialog.password    = passwordInput.text
                    changePasswordDialog.returnValue = 0
                    changePasswordDialog.close()
                }
            }

            Button {
                id: cancelBtn
                text: qsTr("Cancel")
                implicitWidth: 150
                implicitHeight: 40
                font.pointSize: 12 + changePasswordDialog.fontPadding

                contentItem: Label {
                    text: parent.text
                    font: parent.font
                    opacity: enabled ? 1.0 : 0.3
                    color: changePasswordDialog.bDark ? parent.pressed ? "#cccccc" : "#ffffff" : parent.pressed ? "#333333" : "#000000"
                    horizontalAlignment: Label.AlignHCenter
                    verticalAlignment: Label.AlignVCenter
                    elide: Label.ElideRight
                }

                background: Rectangle {
                    implicitWidth: parent.width
                    implicitHeight: parent.height
                    color: "transparent"
                    opacity: enabled ? 1 : 0.3
                    border.color: parent.pressed ? "#10980a" : "#20a81a"
                    border.width: parent.pressed ? 3 : 2
                    radius: 2
                }

                onClicked: {
                    changePasswordDialog.returnValue = 1
                    changePasswordDialog.close()
                }
            }
        }
    }
}
