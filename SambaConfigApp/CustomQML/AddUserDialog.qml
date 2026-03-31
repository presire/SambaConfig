import QtCore
import QtQuick
import QtQuick.Controls
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Controls.Material
import QtQuick.Controls.Universal


ApplicationWindow {
    id: addUserDialog
    title: qsTr("Add Samba User")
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

    property bool       bDark:           false
    property int        fontPadding:     0
    property int        returnValue:     1
    property string     userName:        ""
    property string     password:        ""
    property var        linuxUserModel:  []

    Settings {
        id: settings
        property string style: addUserDialog.bDark ? "Material" : "Universal"
    }

    ColumnLayout {
        id: columnLayout
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15

        Label {
            text: qsTr("Add a new Samba user.")
            font.pointSize: 14 + addUserDialog.fontPadding
            font.bold: true
            Layout.alignment: Qt.AlignHCenter
        }

        Label {
            text: qsTr("Select a Linux user to register as a Samba user.")
            font.pointSize: 10 + addUserDialog.fontPadding
            color: addUserDialog.bDark ? "#aaaaaa" : "#666666"
            wrapMode: Label.WordWrap
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignHCenter
            horizontalAlignment: Label.AlignHCenter
        }

        // Username (ComboBox)
        Label {
            text: qsTr("Username:")
            font.pointSize: 12 + addUserDialog.fontPadding
            visible: addUserDialog.linuxUserModel.length > 0
        }

        ComboBox {
            id: userNameComboBox
            model: addUserDialog.linuxUserModel
            font.pointSize: 12 + addUserDialog.fontPadding
            Layout.fillWidth: true
            visible: addUserDialog.linuxUserModel.length > 0

            popup: Popup {
                y: userNameComboBox.height
                width: userNameComboBox.width
                implicitHeight: contentItem.implicitHeight
                padding: 1

                contentItem: ListView {
                    clip: true
                    implicitHeight: contentHeight
                    model: userNameComboBox.popup.visible ? userNameComboBox.delegateModel : null
                    currentIndex: userNameComboBox.highlightedIndex

                    ScrollBar.vertical: ScrollBar {}
                }
            }
        }

        Label {
            text: qsTr("All Linux users are already registered as Samba users,") + "\n" +
                  qsTr("or no eligible Linux users exist (UID >= 1000).")
            font.pointSize: 11 + addUserDialog.fontPadding
            color: "#e0a030"
            visible: addUserDialog.linuxUserModel.length === 0
            wrapMode: Label.WordWrap
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignHCenter
            horizontalAlignment: Label.AlignHCenter
        }

        // Password (hidden when no available users)
        Label {
            text: qsTr("Password:")
            font.pointSize: 12 + addUserDialog.fontPadding
            visible: addUserDialog.linuxUserModel.length > 0
        }

        TextField {
            id: passwordInput
            text: ""
            placeholderText: qsTr("Enter password")
            placeholderTextColor: addUserDialog.bDark ? "#808080" : "#a0a0a0"
            color: addUserDialog.bDark ? "#ffffff" : "#000000"
            font.pointSize: 12 + addUserDialog.fontPadding
            echoMode: TextField.Password
            passwordMaskDelay: 1000
            Layout.fillWidth: true
            focus: true
            visible: addUserDialog.linuxUserModel.length > 0

            selectByMouse: true
            renderType: Text.QtRendering

            background: Rectangle {
                implicitWidth: parent.width
                implicitHeight: parent.height
                color: addUserDialog.bDark ? "#303030" : "#ffffff"
                border.color: passwordInput.activeFocus
                              ? "#41cd52"
                              : addUserDialog.bDark ? "#606060" : "#c0c0c0"
                border.width: passwordInput.activeFocus ? 2 : 1
                radius: 2
            }
        }

        // Confirm Password (hidden when no available users)
        Label {
            text: qsTr("Confirm Password:")
            font.pointSize: 12 + addUserDialog.fontPadding
            visible: addUserDialog.linuxUserModel.length > 0
        }

        TextField {
            id: confirmPasswordInput
            text: ""
            placeholderText: qsTr("Re-enter password")
            placeholderTextColor: addUserDialog.bDark ? "#808080" : "#a0a0a0"
            color: addUserDialog.bDark ? "#ffffff" : "#000000"
            font.pointSize: 12 + addUserDialog.fontPadding
            echoMode: TextField.Password
            passwordMaskDelay: 1000
            Layout.fillWidth: true
            visible: addUserDialog.linuxUserModel.length > 0

            selectByMouse: true
            renderType: Text.QtRendering

            background: Rectangle {
                implicitWidth: parent.width
                implicitHeight: parent.height
                color: addUserDialog.bDark ? "#303030" : "#ffffff"
                border.color: confirmPasswordInput.activeFocus
                              ? "#41cd52"
                              : addUserDialog.bDark ? "#606060" : "#c0c0c0"
                border.width: confirmPasswordInput.activeFocus ? 2 : 1
                radius: 2
            }
        }

        // Validation error label
        Label {
            id: errorLabel
            text: ""
            font.pointSize: 10 + addUserDialog.fontPadding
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
                font.pointSize: 12 + addUserDialog.fontPadding
                enabled: addUserDialog.linuxUserModel.length > 0

                contentItem: Label {
                    text: parent.text
                    font: parent.font
                    opacity: enabled ? 1.0 : 0.3
                    color: addUserDialog.bDark ? parent.pressed ? "#cccccc" : "#ffffff" : parent.pressed ? "#333333" : "#000000"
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
                    if (userNameComboBox.currentIndex < 0) {
                        errorLabel.text = qsTr("Please select a user.")
                        return
                    }

                    if (passwordInput.text === "") {
                        errorLabel.text = qsTr("Password must not be empty.")
                        return
                    }

                    if (passwordInput.text !== confirmPasswordInput.text) {
                        errorLabel.text = qsTr("Passwords do not match.")
                        return
                    }

                    addUserDialog.userName    = userNameComboBox.currentText
                    addUserDialog.password    = passwordInput.text
                    addUserDialog.returnValue = 0
                    addUserDialog.close()
                }
            }

            Button {
                id: cancelBtn
                text: qsTr("Cancel")
                implicitWidth: 150
                implicitHeight: 40
                font.pointSize: 12 + addUserDialog.fontPadding

                contentItem: Label {
                    text: parent.text
                    font: parent.font
                    opacity: enabled ? 1.0 : 0.3
                    color: addUserDialog.bDark ? parent.pressed ? "#cccccc" : "#ffffff" : parent.pressed ? "#333333" : "#000000"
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
                    addUserDialog.returnValue = 1
                    addUserDialog.close()
                }
            }
        }
    }
}
