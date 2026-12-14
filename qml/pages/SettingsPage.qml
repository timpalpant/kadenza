import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Kirigami.ScrollablePage {
    id: page
    title: i18n("Settings")

    // Kirigami.FormLayout gives the aligned label/control columns and section
    // headers every other KDE settings page uses, and it collapses to a single
    // column on narrow windows on its own.
    Kirigami.FormLayout {
        width: page.availableWidth

        Item {
            Kirigami.FormData.label: i18n("Playback Helper")
            Kirigami.FormData.isSection: true
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Status:")
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Icon {
                source: App.player.ready ? "dialog-ok" : "dialog-warning"
                implicitWidth: Kirigami.Units.iconSizes.small
                implicitHeight: Kirigami.Units.iconSizes.small
            }
            QQC2.Label {
                text: App.player.ready ? i18n("Running")
                      : App.player.available ? i18n("Starting…")
                                             : i18n("Not running")
            }
            QQC2.Button {
                text: i18n("Retry")
                icon.name: "system-reboot"
                visible: !App.player.ready
                onClicked: App.player.restartSidecar()
            }
        }
        QQC2.Label {
            text: i18n("Playback runs in a separate Widevine-enabled Electron process. Kadenza restarts it automatically a few times; use Retry after fixing the underlying problem.")
            font: Kirigami.Theme.smallFont
            color: Kirigami.Theme.disabledTextColor
            wrapMode: Text.Wrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
        }

        Item {
            Kirigami.FormData.label: i18n("Interface")
            Kirigami.FormData.isSection: true
        }

        QQC2.ComboBox {
            id: tvModeBox
            Kirigami.FormData.label: i18n("TV mode:")
            textRole: "text"
            valueRole: "value"
            model: [
                { text: i18n("Automatic"), value: "auto" },
                { text: i18n("On"), value: "on" },
                { text: i18n("Off"), value: "off" }
            ]
            Component.onCompleted: currentIndex = indexOfValue(App.tvModeSetting)
            onActivated: App.tvModeSetting = currentValue
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("TV size:")
            enabled: App.tvModeSetting !== "off"
            textRole: "text"
            valueRole: "value"
            model: [100, 125, 150, 175, 200].map(percent => ({ text: i18nc("interface scale", "%1%", percent), value: percent }))
            Component.onCompleted: currentIndex = indexOfValue(App.tvScale)
            onActivated: App.tvScale = currentValue
        }
        QQC2.Label {
            text: i18n("A full-screen layout for televisions, driven by a remote's arrow, OK and Back buttons. Hold OK for a tile's options. Automatic turns it on in a Plasma Bigscreen session. A new TV size applies the next time Kadenza starts.")
            font: Kirigami.Theme.smallFont
            color: Kirigami.Theme.disabledTextColor
            wrapMode: Text.Wrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
        }

        Item {
            Kirigami.FormData.label: i18n("Account")
            Kirigami.FormData.isSection: true
        }

        QQC2.Button {
            Kirigami.FormData.label: i18n("Apple Music:")
            text: i18n("Sign Out")
            icon.name: "system-log-out"
            onClicked: signOutPrompt.open()
        }
        QQC2.Label {
            text: i18n("Signing out removes Apple Music cookies and local web storage from Kadenza's isolated playback profile.")
            font: Kirigami.Theme.smallFont
            color: Kirigami.Theme.disabledTextColor
            wrapMode: Text.Wrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
        }
    }

    // Signing out throws away the Electron profile, so it should not happen on
    // a single stray click.
    Kirigami.PromptDialog {
        id: signOutPrompt
        title: i18n("Sign Out of Apple Music?")
        subtitle: i18n("Kadenza will forget this Apple Music session and stop playback. You can sign in again at any time.")
        standardButtons: Kirigami.Dialog.Cancel
        customFooterActions: [
            Kirigami.Action {
                text: i18n("Sign Out")
                icon.name: "system-log-out"
                onTriggered: {
                    App.player.signOut();
                    signOutPrompt.close();
                }
            }
        ]
    }
}
