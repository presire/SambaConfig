import QtCore
import QtQuick
import QtQuick.Controls
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Controls.Material
import QtQuick.Controls.Universal


ApplicationWindow {
    id: deleteUserDialog
    title: qsTr("Delete Samba User")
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

    Settings {
        id: settings
        property string style: deleteUserDialog.bDark ? "Material" : "Universal"
    }

    ColumnLayout {
        id: columnLayout
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15

        Label {
            text: qsTr("Delete Samba User")
            font.pointSize: 14 + deleteUserDialog.fontPadding
            font.bold: true
            Layout.alignment: Qt.AlignHCenter
        }

        Label {
            text: qsTr("Are you sure you want to delete the following Samba user?")
            font.pointSize: 12 + deleteUserDialog.fontPadding
            wrapMode: Label.WordWrap
            Layout.fillWidth: true
            horizontalAlignment: Label.AlignHCenter
        }

        Label {
            text: "<b>" + deleteUserDialog.userName + "</b>"
            font.pointSize: 14 + deleteUserDialog.fontPadding
            color: "crimson"
            textFormat: Label.RichText
            Layout.alignment: Qt.AlignHCenter
        }

        Label {
            text: qsTr("This action cannot be undone.")
            font.pointSize: 10 + deleteUserDialog.fontPadding
            color: "#e0a030"
            Layout.alignment: Qt.AlignHCenter
        }

        // Buttons
        RowLayout {
            spacing: 20
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 10

            Button {
                id: okBtn
                text: qsTr("Delete")
                implicitWidth: 150
                implicitHeight: 40
                font.pointSize: 12 + deleteUserDialog.fontPadding

                contentItem: Label {
                    text: parent.text
                    font: parent.font
                    opacity: enabled ? 1.0 : 0.3
                    color: parent.pressed ? "#ff6666" : "crimson"
                    horizontalAlignment: Label.AlignHCenter
                    verticalAlignment: Label.AlignVCenter
                    elide: Label.ElideRight
                }

                background: Rectangle {
                    implicitWidth: parent.width
                    implicitHeight: parent.height
                    color: "transparent"
                    opacity: enabled ? 1 : 0.3
                    border.color: parent.pressed ? "#cc0000" : "crimson"
                    border.width: parent.pressed ? 3 : 2
                    radius: 2
                }

                onClicked: {
                    deleteUserDialog.returnValue = 0
                    deleteUserDialog.close()
                }
            }

            Button {
                id: cancelBtn
                text: qsTr("Cancel")
                implicitWidth: 150
                implicitHeight: 40
                font.pointSize: 12 + deleteUserDialog.fontPadding

                contentItem: Label {
                    text: parent.text
                    font: parent.font
                    opacity: enabled ? 1.0 : 0.3
                    color: deleteUserDialog.bDark ? parent.pressed ? "#cccccc" : "#ffffff" : parent.pressed ? "#333333" : "#000000"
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
                    deleteUserDialog.returnValue = 1
                    deleteUserDialog.close()
                }
            }
        }
    }
}
