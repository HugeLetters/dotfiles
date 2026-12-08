import QtQuick
import qs.Common

Text {
    property bool muted: false
    property bool small: false
    property bool large: false

    color: muted ? Theme.fgMuted : Theme.fg
    font.family: Theme.fontFamily
    font.pixelSize: small ? Theme.fontSizeSmall : large ? Theme.fontSizeLarge : Theme.fontSize
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
}
