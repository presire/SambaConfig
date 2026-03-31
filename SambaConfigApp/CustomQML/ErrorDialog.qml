import QtCore
import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Dialogs
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Controls.Universal


ApplicationWindow {
    id:            errorDialog
    title:         errorDialog.messageTitle
    width:         Math.max(640, mainWidth * 0.5)
    height:        Math.max(250, errorColumn.implicitHeight + 40)
    minimumWidth:  640
    minimumHeight: 250
    flags:         Qt.Dialog
    modality:      Qt.WindowModal
    color:         bDark ? "#202020" : "#f0f0f0"
    Material.theme:  bDark ? Material.Dark : Material.Light
    Universal.theme: bDark ? Universal.Dark : Universal.Light

    property string messageTitle: ""
    property string messageText:  ""
    property int    mainWidth:    640
    property int    mainHeight:   480
    property bool   bDark:        false
    property int    fontPadding:  0
    property string returnValue:  ""

    Settings {
        id: settings
        property string style: errorDialog.bDark ? "Material" : "Universal"
    }

    ColumnLayout {
        id:              errorColumn
        anchors.fill:    parent
        anchors.margins: 20
        spacing:         20

        Item {
            Layout.fillHeight: true
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 15

            Image {
                id: errorIcon
                source: "qrc:/Image/Critical.png"
                fillMode: Image.Stretch
                Layout.preferredWidth:  errorDialog.width <= 640 ? 32 : 48
                Layout.preferredHeight: errorDialog.width <= 640 ? 32 : 48
                Layout.alignment: Qt.AlignVCenter
            }

            Label {
                id: errorLabel
                text:           errorDialog.messageText
                font.pointSize: 12 + errorDialog.fontPadding
                textFormat:     Label.RichText
                wrapMode:       Label.WordWrap

                verticalAlignment:   Label.AlignVCenter
                Layout.maximumWidth: errorDialog.width - errorIcon.width - 95
            }
        }

        Item {
            Layout.fillHeight: true
        }

        Button {
            id: errorOKBtn
            text:           qsTr("OK") + "(<u>O</u>)"
            implicitWidth:  Math.min(300, errorDialog.width * 0.4)
            implicitHeight: 50
            font.pointSize: 12 + errorDialog.fontPadding
            focus:          true

            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: 0

            contentItem: Label {
                text:       parent.text
                font:       parent.font
                textFormat: Label.RichText
                color:      errorDialog.bDark ? parent.pressed ? "#cccccc" : "#ffffff" : parent.pressed ? "#333333" : "#000000"
                opacity:    enabled ? 1.0 : 0.3
                elide:      Label.ElideRight

                horizontalAlignment: Label.AlignHCenter
                verticalAlignment:   Label.AlignVCenter
            }

            background: Rectangle {
                color:        parent.pressed ? border.color : "transparent"
                opacity:      parent.pressed ? 0.8 : 1
                border.color: errorDialog.bDark ? "#10980a" : "#20a81a"
                border.width: parent.pressed ? 0 : 2
                radius:       5
                anchors.fill: parent
            }

            Connections {
                target: errorOKBtn
                function onClicked() {
                    errorDialog.close();
                }
            }

            Keys.onPressed: function(event) {
                if (event.key === Qt.Key_Return) {
                    errorDialog.close()
                }
            }

            Shortcut {
                sequence: "Alt+O"
                onActivated: {
                    errorOKBtn.clicked()
                }
            }
        }
    }
}
