import QtQuick
import QtQuick.Layouts
import qs.Common
import qs.Services
import qs.Widgets

// The current MPRIS player: art, title, artist, previous / play-pause / next.
Rectangle {
    readonly property var player: Media.player

    implicitHeight: 72
    radius: Theme.radius
    color: Theme.raised

    RowLayout {
        anchors.fill: parent
        anchors.margins: Theme.spacing
        spacing: Theme.padding

        Rectangle {
            Layout.preferredWidth: 56
            Layout.preferredHeight: 56
            radius: Theme.radiusSmall
            color: Theme.hover
            clip: true

            Icon {
                anchors.centerIn: parent
                visible: art.status !== Image.Ready
                icon: "music_note"
                color: Theme.fgMuted
            }
            Image {
                id: art
                anchors.fill: parent
                source: player?.trackArtUrl ?? ""
                sourceSize.width: 112
                sourceSize.height: 112
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Label {
                Layout.fillWidth: true
                text: player?.trackTitle || player?.identity || ""
                font.weight: Font.Medium
            }
            Label {
                Layout.fillWidth: true
                text: player?.trackArtist ?? ""
                muted: true
                small: true
            }
        }

        IconButton {
            icon: "skip_previous"
            visible: player?.canGoPrevious ?? false
            onClicked: player.previous()
        }
        IconButton {
            icon: player?.isPlaying ? "pause" : "play_arrow"
            active: true
            onClicked: player.togglePlaying()
        }
        IconButton {
            icon: "skip_next"
            visible: player?.canGoNext ?? false
            onClicked: player.next()
        }
    }
}
