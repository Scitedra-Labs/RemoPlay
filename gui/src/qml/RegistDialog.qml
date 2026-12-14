import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import org.streetpea.chiaking

import "controls" as C

// One-time pairing with the code the console shows. The address, the account and the console type are filled in
// from what the app already knows; they can still be changed under "Advanced options".
DialogView {
    id: registDialog
    property bool ps5: true
    property alias host: hostField.text
    property bool pairing: false
    property bool paired: false
    property bool failed: false
    readonly property bool needsAccount: !ps4_7.checked && !accountId.text.trim()
    readonly property bool canPair: hostField.text.trim() && pin.acceptableInput && cpin.acceptableInput
        && (!ps4_7.checked || onlineId.text.trim()) && !needsAccount && !pairing
    title: qsTr("Pair console")
    buttonText: qsTr("Pair")
    buttonEnabled: canPair
    StackView.onActivated: {
        if (Chiaki.settings.psnAccountId)
            accountId.text = Chiaki.settings.psnAccountId
    }
    onAccepted: startPairing()

    function startPairing() {
        if (!canPair)
            return;
        let psnId = ps4_7.checked ? onlineId.text.trim() : accountId.text.trim();
        failed = false;
        paired = false;
        logArea.text = "";
        let registerOk = Chiaki.registerHost(hostField.text.trim(), psnId, pin.text.trim(), cpin.text.trim(), hostField.text.trim() == "255.255.255.255", consoleButtons.checkedButton.target, function(msg, ok, done) {
            if (!done) {
                logArea.text += msg + "\n";
                return;
            }
            registDialog.pairing = false;
            registDialog.paired = ok;
            registDialog.failed = !ok;
            logDialog.standardButtons = Dialog.Close;
        });
        if (registerOk) {
            pairing = true;
            logDialog.standardButtons = Dialog.Cancel;
            logDialog.open();
        }
    }

    Item {
        Flickable {
            id: flick
            anchors.fill: parent
            contentWidth: width
            contentHeight: content.implicitHeight + 40
            clip: true
            flickableDirection: Flickable.AutoFlickIfNeeded

            ColumnLayout {
                id: content
                width: Math.min(flick.width - 60, 760)
                anchors.horizontalCenter: parent.horizontalCenter
                y: 20
                spacing: 16

                Label {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: qsTr("This is needed only once. After that the console connects with one click.")
                    font.pixelSize: 18
                    color: "#9aa3b8"
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: stepsColumn.implicitHeight + 36
                    radius: 22
                    color: "#1b2030"
                    border.width: 1
                    border.color: "#2b3246"

                    ColumnLayout {
                        id: stepsColumn
                        anchors {
                            fill: parent
                            margins: 18
                        }
                        spacing: 12

                        Repeater {
                            model: [
                                registDialog.ps5
                                    ? qsTr("On the PS5 open: Settings > System > Remote Play > Link Device.")
                                    : qsTr("On the PS4 open: Settings > Remote Play Connection Settings > Add Device."),
                                qsTr("An 8-digit code appears on the TV. It stays valid for a few minutes."),
                                qsTr("Type the code below and click Pair.")
                            ]
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 14
                                Rectangle {
                                    Layout.preferredWidth: 34
                                    Layout.preferredHeight: 34
                                    Layout.alignment: Qt.AlignTop
                                    radius: 17
                                    color: Material.accent
                                    Label {
                                        anchors.centerIn: parent
                                        text: index + 1
                                        font.pixelSize: 18
                                        font.bold: true
                                        color: "#101218"
                                    }
                                }
                                Label {
                                    Layout.fillWidth: true
                                    wrapMode: Text.WordWrap
                                    text: modelData
                                    font.pixelSize: 19
                                }
                            }
                        }
                    }
                }

                // Shown only when the app does not know the account yet
                Rectangle {
                    Layout.fillWidth: true
                    visible: registDialog.needsAccount
                    implicitHeight: accountRow.implicitHeight + 28
                    radius: 22
                    color: "#2a2233"
                    border.width: 1
                    border.color: Material.accent

                    RowLayout {
                        id: accountRow
                        anchors {
                            fill: parent
                            margins: 14
                        }
                        spacing: 16
                        Label {
                            Layout.fillWidth: true
                            wrapMode: Text.WordWrap
                            text: qsTr("First sign in to your PlayStation account, so the console knows it is you.")
                            font.pixelSize: 18
                        }
                        C.Button {
                            text: qsTr("Sign in to PlayStation")
                            font.pixelSize: 18
                            Material.background: Material.accent
                            Material.foreground: "#101218"
                            Material.roundedScale: Material.FullScale
                            onClicked: stack.push(psnLoginDialogComponent, {login: true, callback: (id) => accountId.text = id})
                        }
                    }
                }

                C.TextField {
                    id: pin
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 380
                    Layout.topMargin: 6
                    firstInFocusChain: !advanced.checked
                    horizontalAlignment: TextInput.AlignHCenter
                    // The code is always typed left to right, also in the Hebrew layout
                    LayoutMirroring.enabled: false
                    font.pixelSize: 40
                    font.letterSpacing: 6
                    maximumLength: 8
                    inputMethodHints: Qt.ImhDigitsOnly
                    placeholderText: "00000000"
                    validator: RegularExpressionValidator { regularExpression: /[0-9]{8}/ }
                    echoMode: Chiaki.settings.streamerMode ? TextInput.Password : TextInput.Normal
                }

                C.Button {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredHeight: 68
                    Layout.preferredWidth: 380
                    text: qsTr("Pair")
                    font.pixelSize: 24
                    font.bold: true
                    enabled: registDialog.canPair
                    Material.background: Material.accent
                    Material.foreground: "#101218"
                    Material.roundedScale: Material.FullScale
                    onClicked: registDialog.startPairing()
                }

                C.CheckBox {
                    id: advanced
                    Layout.alignment: Qt.AlignHCenter
                    text: qsTr("Advanced options")
                    // Opens by itself when the address is unknown, because then it has to be typed
                    checked: !hostField.text.trim()
                }

                GridLayout {
                    Layout.alignment: Qt.AlignHCenter
                    visible: advanced.checked
                    columns: 2
                    rowSpacing: 10
                    columnSpacing: 20

                    Label {
                        Layout.alignment: Qt.AlignRight
                        text: qsTr("Console address:")
                    }

                    C.TextField {
                        id: hostField
                        echoMode: Chiaki.settings.streamerMode ? TextInput.Password : TextInput.Normal
                        Layout.preferredWidth: 400
                        firstInFocusChain: advanced.checked
                        LayoutMirroring.enabled: false
                    }

                    Label {
                        Layout.alignment: Qt.AlignRight
                        text: qsTr("PSN Online-ID:")
                        visible: onlineId.visible
                    }

                    C.TextField {
                        id: onlineId
                        echoMode: Chiaki.settings.streamerMode ? TextInput.Password : TextInput.Normal
                        visible: ps4_7.checked
                        placeholderText: qsTr("username, case-sensitive")
                        Layout.preferredWidth: 400
                        LayoutMirroring.enabled: false
                    }

                    Label {
                        Layout.alignment: Qt.AlignRight
                        text: qsTr("PSN Account-ID:")
                        visible: accountId.visible
                    }

                    C.TextField {
                        id: accountId
                        visible: !ps4_7.checked
                        echoMode: Chiaki.settings.streamerMode ? TextInput.Password : TextInput.Normal
                        placeholderText: qsTr("filled in when you sign in")
                        Layout.preferredWidth: 400
                        LayoutMirroring.enabled: false
                    }

                    Label {
                        Layout.alignment: Qt.AlignRight
                        text: qsTr("Console Pin [Optional]")
                    }

                    C.TextField {
                        id: cpin
                        echoMode: Chiaki.settings.streamerMode ? TextInput.Password : TextInput.Normal
                        validator: RegularExpressionValidator { regularExpression: /^$|[0-9]{4}/ }
                        Layout.preferredWidth: 400
                        LayoutMirroring.enabled: false
                    }

                    Label {
                        Layout.alignment: Qt.AlignRight | Qt.AlignTop
                        Layout.topMargin: 14
                        text: qsTr("Console:")
                    }

                    ColumnLayout {
                        spacing: 0

                        C.RadioButton {
                            id: ps5_0
                            property int target: 1000100
                            text: qsTr("PS5")
                            checked: registDialog.ps5
                        }

                        C.RadioButton {
                            id: ps4_8
                            property int target: 1000
                            text: qsTr("PS4 Firmware >= 8.0")
                            checked: !registDialog.ps5
                        }

                        C.RadioButton {
                            id: ps4_75
                            property int target: 900
                            text: qsTr("PS4 Firmware >= 7.0, < 8.0")
                        }

                        C.RadioButton {
                            id: ps4_7
                            property int target: 800
                            lastInFocusChain: true
                            text: qsTr("PS4 Firmware < 7.0")
                        }
                    }
                }
            }
        }

        ButtonGroup {
            id: consoleButtons
            buttons: [ps5_0, ps4_8, ps4_75, ps4_7]
        }

        Item {
            Dialog {
                id: logDialog
                parent: Overlay.overlay
                x: Math.round((root.width - width) / 2)
                y: Math.round((root.height - height) / 2)
                title: registDialog.paired ? qsTr("Console paired")
                    : registDialog.failed ? qsTr("Pairing did not work") : qsTr("Pairing...")
                modal: true
                closePolicy: Popup.NoAutoClose
                standardButtons: Dialog.Cancel
                Material.roundedScale: Material.MediumScale
                onOpened: logArea.forceActiveFocus(Qt.TabFocusReason)
                // After a failure the screen stays open, so the code can be typed again
                onClosed: {
                    registDialog.pairing = false;
                    if (!registDialog.failed)
                        stack.pop();
                }

                ColumnLayout {
                    spacing: 12

                    Label {
                        Layout.preferredWidth: 600
                        wrapMode: Text.WordWrap
                        font.pixelSize: 18
                        visible: registDialog.paired || registDialog.failed
                        text: registDialog.paired
                            ? qsTr("From now on, click the console on the main screen to play.")
                            : qsTr("Check that the code is still on the TV and typed correctly, and that the console is signed in to the same PlayStation account. Then try again.")
                    }

                    Flickable {
                        id: logFlick
                        implicitWidth: 600
                        implicitHeight: registDialog.paired ? 120 : 300
                        clip: true
                        contentWidth: logArea.contentWidth
                        contentHeight: logArea.contentHeight
                        flickableDirection: Flickable.AutoFlickIfNeeded
                        ScrollBar.vertical: ScrollBar {
                            id: logScrollbar
                            policy: ScrollBar.AlwaysOn
                            visible: logFlick.contentHeight > logFlick.implicitHeight
                        }

                        Label {
                            id: logArea
                            width: logFlick.width
                            wrapMode: TextEdit.Wrap
                            color: "#9aa3b8"
                            // The technical log is always left to right
                            LayoutMirroring.enabled: false
                            horizontalAlignment: Text.AlignLeft
                            Keys.onReturnPressed: if (logDialog.standardButtons == Dialog.Close) logDialog.close()
                            Keys.onEscapePressed: logDialog.close()
                            Keys.onPressed: (event) => {
                                switch (event.key) {
                                case Qt.Key_Up:
                                    if(logScrollbar.position > 0.001)
                                        logFlick.flick(0, 500);
                                    event.accepted = true;
                                    break;
                                case Qt.Key_Down:
                                    if(logScrollbar.position < 1.0 - logScrollbar.size - 0.001)
                                        logFlick.flick(0, -500);
                                    event.accepted = true;
                                    break;
                                }
                            }
                        }
                    }
                }
            }
        }

        Component {
            id: psnLoginDialogComponent
            PSNLoginDialog { }
        }
    }
}
