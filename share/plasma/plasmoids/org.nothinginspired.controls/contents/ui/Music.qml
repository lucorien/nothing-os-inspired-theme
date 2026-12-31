import QtQuick
import org.kde.plasma.private.mpris as Mpris
Item {
    Mpris.Mpris2Model { id: players }
    readonly property var player: players.currentPlayer
    readonly property bool playing: player?.playbackStatus === Mpris.PlaybackStatus.Playing
    function toggle() { if (playing) player.Pause(); else if (player) player.Play() }
}
