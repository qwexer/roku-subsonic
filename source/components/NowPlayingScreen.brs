' Now Playing screen: audio playback, queue, controls.

sub init()
    m.art = m.top.findNode("art")
    m.title = m.top.findNode("title")
    m.artist = m.top.findNode("artist")
    m.album = m.top.findNode("album")
    m.progress = m.top.findNode("progress")
    m.player = m.top.findNode("player")
    m.poll = m.top.findNode("poll")
    m.poll.observeField("fire", "onPoll")

    reg = CreateObject("roRegistrySection", "SubsonicSettings")
    m.baseUrl = reg.Read("url")
    m.user = reg.Read("user")
    m.pass = reg.Read("pass")

    m.queue = []
    m.queueIndex = 0
    m.playing = false
    m.top.setFocus(true)
end sub

sub onPlayTrackId()
    trackId = m.top.playTrackId
    if trackId = "" then return
    playTrack(trackId)
end sub

sub playTrack(trackId as string)
    song = SubsonicGetSong(m.baseUrl, m.user, m.pass, trackId)
    if song = invalid then
        m.title.text = "Failed to load track"
        return
    end if
    m.title.text = song.title
    m.artist.text = song.artist
    m.album.text = song.album
    if song.coverArt <> invalid then
        m.art.uri = SubsonicCoverArtUrl(m.baseUrl, m.user, m.pass, song.coverArt, 320)
    else
        m.art.uri = "pkg:/images/placeholder.png"
    end if

    url = SubsonicStreamUrl(m.baseUrl, m.user, m.pass, trackId)
    content = CreateObject("roSGNode", "ContentNode")
    content.url = url
    content.streamformat = "mp3"
    m.player.content = content
    m.player.control = "play"
    m.playing = true
    m.poll.control = "start"
end sub

sub onPoll()
    pos = m.player.position
    if pos <> invalid then
        mins = int(pos / 60)
        secs = int(pos) mod 60
        m.progress.text = mins.ToStr() + ":" + right("0" + secs.ToStr(), 2)
    end if
    if m.player.state = "finished" and m.playing then
        playNext()
    end if
end sub

sub playNext()
    if m.queue.count() = 0 then return
    m.queueIndex = m.queueIndex + 1
    if m.queueIndex >= m.queue.count() then
        m.queueIndex = 0
    end if
    playTrack(m.queue[m.queueIndex])
end sub

sub playPrev()
    if m.queue.count() = 0 then return
    m.queueIndex = m.queueIndex - 1
    if m.queueIndex < 0 then
        m.queueIndex = m.queue.count() - 1
    end if
    playTrack(m.queue[m.queueIndex])
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return false
    if key = "play" then
        if m.playing then
            m.player.control = "pause"
            m.playing = false
        else
            m.player.control = "resume"
            m.playing = true
        end if
        return true
    else if key = "fastforward" or key = "right" then
        playNext()
        return true
    else if key = "rewind" or key = "left" then
        playPrev()
        return true
    end if
    return false
end function