import QtQuick
import QtQuick.Layouts
import qs.Common
import qs.Services
import qs.Widgets

// Output and input volume; the output's chevron lists the sinks to switch to.
ColumnLayout {
    id: root

    property bool outputsOpen: false
    signal toggleOutputs

    spacing: 4

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spacing
        IconButton {
            icon: Audio.icon
            onClicked: Audio.toggleMute()
        }
        Slider {
            Layout.fillWidth: true
            value: Audio.muted ? 0 : Audio.volume
            to: Audio.maxVolume
            onMoved: v => Audio.setVolume(v)
        }
        Label {
            Layout.preferredWidth: 34
            text: Math.round(Audio.volume * 100) + "%"
            small: true
            muted: true
            horizontalAlignment: Text.AlignRight
        }
        IconButton {
            icon: root.outputsOpen ? "expand_less" : "expand_more"
            size: 26
            onClicked: root.toggleOutputs()
        }
    }

    Repeater {
        model: root.outputsOpen ? Audio.sinks : []
        delegate: ListRow {
            required property var modelData
            Layout.fillWidth: true
            icon: modelData.name.indexOf("headphone") >= 0 || Audio.nodeName(modelData).toLowerCase().indexOf("head") >= 0 ? "headphones" : "speaker"
            text: Audio.nodeName(modelData)
            highlighted: modelData === Audio.sink
            onClicked: Audio.useSink(modelData)
        }
    }

    RowLayout {
        Layout.fillWidth: true
        visible: Audio.source !== null
        spacing: Theme.spacing
        IconButton {
            icon: Audio.micMuted ? "mic_off" : "mic"
            onClicked: Audio.toggleMicMute()
        }
        Slider {
            Layout.fillWidth: true
            value: Audio.micMuted ? 0 : Audio.micVolume
            to: Audio.maxVolume
            onMoved: v => Audio.setMicVolume(v)
        }
        Label {
            Layout.preferredWidth: 34
            text: Math.round(Audio.micVolume * 100) + "%"
            small: true
            muted: true
            horizontalAlignment: Text.AlignRight
        }
        Item {
            implicitWidth: 26
        }
    }
}
