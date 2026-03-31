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
    property var    ports:       []

    // Dynamic application of themes
    Material.theme:  root.bDark ? Material.Dark : Material.Light
    Universal.theme: root.bDark ? Universal.Dark : Universal.Light

    function getExtraParams() {
        return {
            "workgroup":              workgroupField.text,
            "netbios name":           netbiosNameField.text,
            "server string":          serverStringField.text,
            "security":               securityCombo.currentText,
            "map to guest":           mapToGuestCombo.currentText,
            "passdb backend":         passdbBackendField.text,
            "usershare allow guests": usershareAllowGuestsCombo.currentText,
            "log file":               logFileField.text,
            "max log size":           maxLogSizeField.text,
            "interfaces":             interfacesField.text,
            "bind interfaces only":   bindInterfacesOnlyCombo.currentText,
            "server role":            serverRoleCombo.currentText,
            "server max protocol":    serverMaxProtocolCombo.currentText,
            "server min protocol":    serverMinProtocolCombo.currentText,
            "server signing":         serverSigningCombo.currentText,
            "server smb encrypt":     serverSmbEncryptCombo.currentText,
            "log level":              logLevelField.text,
            "logging":                loggingField.text,
            "guest account":          guestAccountField.text,
            "unix charset":           unixCharsetField.text,
            "dos charset":            dosCharsetField.text,
            "load printers":          loadPrintersCombo.currentText,
            "disable netbios":        disableNetbiosCombo.currentText,
            "dns proxy":              dnsProxyCombo.currentText,
            "wins support":           winsSupportCombo.currentText,
            "wins server":            winsServerField.text,
            "ntlm auth":              ntlmAuthCombo.currentText,
            "lanman auth":            lanmanAuthCombo.currentText,
            "encrypt passwords":      encryptPasswordsCombo.currentText,
            "socket options":         socketOptionsField.text
        }
    }

    ScrollView {
        id:            scrollView
        width:         parent.viewWidth
        height:        parent.viewHeight
        contentWidth:  tabGlobalColumn.width
        contentHeight: tabGlobalColumn.height
        clip:          true
        padding:       20

        ScrollBar.vertical.interactive: true

        ColumnLayout {
            id:      tabGlobalColumn
            width:   scrollView.width - 40
            spacing: 15

            // Workgroup
            Label {
                text:           qsTr("Workgroup")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            TextField {
                id:               workgroupField
                text:             root.extraParams["workgroup"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter workgroup name  Ex: WORKGROUP")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !workgroupField.text && !workgroupField.activeFocus
                    font:    workgroupField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     workgroupField.leftPadding
                        rightMargin:    workgroupField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // NetBIOS Name
            Label {
                text:           qsTr("NetBIOS Name")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            TextField {
                id:               netbiosNameField
                text:             root.extraParams["netbios name"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter NetBIOS name (optional)")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !netbiosNameField.text && !netbiosNameField.activeFocus
                    font:    netbiosNameField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     netbiosNameField.leftPadding
                        rightMargin:    netbiosNameField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Server String
            Label {
                text:           qsTr("Server String")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            TextField {
                id:               serverStringField
                text:             root.extraParams["server string"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter server description (optional)")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !serverStringField.text && !serverStringField.activeFocus
                    font:    serverStringField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     serverStringField.leftPadding
                        rightMargin:    serverStringField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Security
            Label {
                text:           qsTr("Security")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            ComboBox {
                id:               securityCombo
                model:            ["", "user", "domain", "ads"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["security"] || ""))
            }

            // Map to Guest
            Label {
                text:           qsTr("Map to Guest")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            ComboBox {
                id:               mapToGuestCombo
                model:            ["", "never", "bad user", "bad password", "bad uid"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["map to guest"] || ""))
            }

            // Passdb Backend
            Label {
                text:           qsTr("Passdb Backend")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            TextField {
                id:               passdbBackendField
                text:             root.extraParams["passdb backend"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter passdb backend  Ex: tdbsam")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !passdbBackendField.text && !passdbBackendField.activeFocus
                    font:    passdbBackendField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     passdbBackendField.leftPadding
                        rightMargin:    passdbBackendField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Usershare Allow Guests
            Label {
                text:           qsTr("Usershare Allow Guests")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            ComboBox {
                id:               usershareAllowGuestsCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["usershare allow guests"] || ""))
            }

            // Log File
            Label {
                text:           qsTr("Log File")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            TextField {
                id:               logFileField
                text:             root.extraParams["log file"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter log file path  Ex: /var/log/samba/log.%m")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !logFileField.text && !logFileField.activeFocus
                    font:    logFileField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     logFileField.leftPadding
                        rightMargin:    logFileField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Max Log Size
            Label {
                text:           qsTr("Max Log Size (KB)")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            TextField {
                id:               maxLogSizeField
                text:             root.extraParams["max log size"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"
                validator:        IntValidator { bottom: 0 }

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter max log size  Ex: 1000")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !maxLogSizeField.text && !maxLogSizeField.activeFocus
                    font:    maxLogSizeField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     maxLogSizeField.leftPadding
                        rightMargin:    maxLogSizeField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Interfaces
            Label {
                text:           qsTr("Interfaces")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            TextField {
                id:               interfacesField
                text:             root.extraParams["interfaces"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter interfaces  Ex: lo eth0 192.168.1.0/24")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !interfacesField.text && !interfacesField.activeFocus
                    font:    interfacesField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     interfacesField.leftPadding
                        rightMargin:    interfacesField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Bind Interfaces Only
            Label {
                text:           qsTr("Bind Interfaces Only")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            ComboBox {
                id:               bindInterfacesOnlyCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["bind interfaces only"] || ""))
            }

            // Server Role
            Label {
                text:           qsTr("Server Role")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            ComboBox {
                id:               serverRoleCombo
                model:            ["", "auto", "standalone server", "member server", "active directory domain controller"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["server role"] || ""))
            }

            // Server Max Protocol
            Label {
                text:           qsTr("Server Max Protocol")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            ComboBox {
                id:               serverMaxProtocolCombo
                model:            ["", "SMB2", "SMB2_02", "SMB2_10", "SMB3", "SMB3_00", "SMB3_02", "SMB3_11"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["server max protocol"] || ""))
            }

            // Server Min Protocol
            Label {
                text:           qsTr("Server Min Protocol")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            ComboBox {
                id:               serverMinProtocolCombo
                model:            ["", "SMB2_02", "SMB2_10", "SMB3", "SMB3_00", "SMB3_02", "SMB3_11"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["server min protocol"] || ""))
            }

            // Server Signing
            Label {
                text:           qsTr("Server Signing")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            ComboBox {
                id:               serverSigningCombo
                model:            ["", "default", "disabled", "mandatory"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["server signing"] || ""))
            }

            // Server SMB Encrypt
            Label {
                text:           qsTr("Server SMB Encrypt")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            ComboBox {
                id:               serverSmbEncryptCombo
                model:            ["", "default", "desired", "required", "off"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["server smb encrypt"] || ""))
            }

            // Log Level
            Label {
                text:           qsTr("Log Level")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            TextField {
                id:               logLevelField
                text:             root.extraParams["log level"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter log level  Ex: 1")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !logLevelField.text && !logLevelField.activeFocus
                    font:    logLevelField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     logLevelField.leftPadding
                        rightMargin:    logLevelField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Logging
            Label {
                text:           qsTr("Logging")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            TextField {
                id:               loggingField
                text:             root.extraParams["logging"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter logging destination  Ex: syslog")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !loggingField.text && !loggingField.activeFocus
                    font:    loggingField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     loggingField.leftPadding
                        rightMargin:    loggingField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Guest Account
            Label {
                text:           qsTr("Guest Account")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            TextField {
                id:               guestAccountField
                text:             root.extraParams["guest account"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter guest account  Ex: nobody")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !guestAccountField.text && !guestAccountField.activeFocus
                    font:    guestAccountField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     guestAccountField.leftPadding
                        rightMargin:    guestAccountField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Unix Charset
            Label {
                text:           qsTr("Unix Charset")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            TextField {
                id:               unixCharsetField
                text:             root.extraParams["unix charset"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter unix charset  Ex: UTF-8")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !unixCharsetField.text && !unixCharsetField.activeFocus
                    font:    unixCharsetField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     unixCharsetField.leftPadding
                        rightMargin:    unixCharsetField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // DOS Charset
            Label {
                text:           qsTr("DOS Charset")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            TextField {
                id:               dosCharsetField
                text:             root.extraParams["dos charset"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter DOS charset  Ex: CP850")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !dosCharsetField.text && !dosCharsetField.activeFocus
                    font:    dosCharsetField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     dosCharsetField.leftPadding
                        rightMargin:    dosCharsetField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Load Printers
            Label {
                text:           qsTr("Load Printers")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            ComboBox {
                id:               loadPrintersCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["load printers"] || ""))
            }

            // Disable NetBIOS
            Label {
                text:           qsTr("Disable NetBIOS")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            ComboBox {
                id:               disableNetbiosCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["disable netbios"] || ""))
            }

            // DNS Proxy
            Label {
                text:           qsTr("DNS Proxy")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            ComboBox {
                id:               dnsProxyCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["dns proxy"] || ""))
            }

            // WINS Support
            Label {
                text:           qsTr("WINS Support")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            ComboBox {
                id:               winsSupportCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["wins support"] || ""))
            }

            // WINS Server
            Label {
                text:           qsTr("WINS Server")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            TextField {
                id:               winsServerField
                text:             root.extraParams["wins server"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter WINS server address")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !winsServerField.text && !winsServerField.activeFocus
                    font:    winsServerField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     winsServerField.leftPadding
                        rightMargin:    winsServerField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // NTLM Auth
            Label {
                text:           qsTr("NTLM Auth")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            ComboBox {
                id:               ntlmAuthCombo
                model:            ["", "yes", "no", "ntlmv1-permitted", "ntlmv2-only"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["ntlm auth"] || ""))
            }

            // Lanman Auth
            Label {
                text:           qsTr("Lanman Auth")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            ComboBox {
                id:               lanmanAuthCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["lanman auth"] || ""))
            }

            // Encrypt Passwords
            Label {
                text:           qsTr("Encrypt Passwords")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            ComboBox {
                id:               encryptPasswordsCombo
                model:            ["", "yes", "no"]
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                currentIndex:     Math.max(0, model.indexOf(root.extraParams["encrypt passwords"] || ""))
            }

            // Socket Options
            Label {
                text:           qsTr("Socket Options")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            TextField {
                id:               socketOptionsField
                text:             root.extraParams["socket options"] || ""
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter socket options  Ex: TCP_NODELAY")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !socketOptionsField.text && !socketOptionsField.activeFocus
                    font:    socketOptionsField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     socketOptionsField.leftPadding
                        rightMargin:    socketOptionsField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }
            }

            // SMB Ports
            Label {
                text:           qsTr("SMB Ports")
                font.pointSize: 12 + root.fontPadding
                font.bold:      true
                color:          root.bDark ? "white" : "black"
            }

            TextField {
                id:               smbPortsField
                Layout.fillWidth: true
                font.pointSize:   14 + root.fontPadding
                color:            root.bDark ? "white" : "black"

                Component.onCompleted: {
                    text = root.ports.join(" ")
                }

                background: Rectangle {
                    color:        parent.activeFocus ? root.bDark ? "#505050" : "#e0e0ff" : root.bDark ? "#3f3f3f" : "#e0e0e0"
                    border.width: parent.activeFocus ? root.bDark ? 2 : 1 : 1
                    border.color: parent.activeFocus ? root.bDark ? "dodgerblue" : "lightblue" : root.bDark ? "grey" : "lightgrey"
                }

                Text {
                    text:    qsTr("Enter SMB ports  Ex: 445 139")
                    color:   root.bDark ? "white" : "black"
                    opacity: 0.5
                    visible: !smbPortsField.text && !smbPortsField.activeFocus
                    font:    smbPortsField.font
                    elide:   Text.ElideRight
                    anchors {
                        left:           parent.left
                        right:          parent.right
                        leftMargin:     smbPortsField.leftPadding
                        rightMargin:    smbPortsField.rightPadding
                        verticalCenter: parent.verticalCenter
                    }
                }

                onTextEdited: {
                    root.ports = text.split(/\s+/).filter(p => p.length > 0)
                }
            }

            // Bottom spacer
            Item {
                Layout.fillHeight: true
            }
        }
    }
}
