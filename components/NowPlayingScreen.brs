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
    m.player.observeField("state", "onPlayerState")
    m.resumePosition = 0
    m.pendingSeek = 0

    reg = CreateObject("roRegistrySection", "SubsonicSettings")
    m.baseUrl = reg.Read("url")
    m.user = reg.Read("user")
    m.pass = reg.Read("pass")

    m.queue = []
    m.queueIndex = 0
    m.playing = false
    m.shuffle = false
    m.task = invalid
    m.top.setFocus(true)

    ' Resume last track if stored
    reg = CreateObject("roRegistrySection", "SubsonicSettings")
    lastId = reg.Read("lastTrackId")
    if lastId <> "" then
        lp = reg.Read("lastPosition")
        if lp <> "" then m.resumePosition = Val(lp)
        m.top.playTrackId = lastId
    end if
end sub

sub onQueueIds()
    ids = m.top.queueIds
    if ids = invalid then return
    m.queue = ids
    m.queueIndex = 0
end sub

sub startTask(url as string, cb as string)
    t = CreateObject("roSGNode", "SubsonicTask")
    t.url = url
    t.observeField("status", cb)
    m.task = t
    t.control = "RUN"
end sub

sub onShuffleAll()
    print "NowPlaying onShuffleAll"
    if not m.top.shuffleAll then return
    m.top.shuffleAll = false
    url = m.baseUrl + "/rest/getRandomSongs.view?size=50&" + SubsonicAuthQuery(m.user, m.pass)
    startTask(url, "onRandomSongsTaskDone")
end sub

sub onRandomSongsTaskDone()
    print "NowPlaying onRandomSongsTaskDone"
    t = m.task
    if t = invalid then return
    json = ParseJSON(t.body)
    resp = SubsonicResponse(json)
    if not SubsonicIsOk(resp) then return
    songs = []
    if resp.randomSongs <> invalid and resp.randomSongs.song <> invalid then
        songs = resp.randomSongs.song
    end if
    m.queue = []
    for each s in songs
        m.queue.push(s.id)
    end for
    m.queueIndex = 0
    if m.queue.count() > 0 then
        playTrack(m.queue[0])
    end if
end sub

sub onPlayTrackId()
    trackId = m.top.playTrackId
    if trackId = "" then return
    playTrack(trackId)
end sub

sub playTrack(trackId as string)
    m.currentTrackId = trackId
    url = m.baseUrl + "/rest/getSong.view?id=" + UrlEncode(trackId) + "&" + SubsonicAuthQuery(m.user, m.pass)
    t = CreateObject("roSGNode", "SubsonicTask")
    t.url = url
    t.observeField("status", "onSongTaskDone")
    m.songTask = t
    m.songTaskTrackId = trackId
    t.control = "RUN"
end sub

sub onSongTaskDone()
    t = m.songTask
    if t = invalid then return
    json = ParseJSON(t.body)
    resp = SubsonicResponse(json)
    if not SubsonicIsOk(resp) or resp.song = invalid then
        m.title.text = "Failed to load track"
        return
    end if
    song = resp.song
    trackId = m.songTaskTrackId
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
    m.pendingSeek = m.resumePosition
    m.resumePosition = 0
    m.poll.control = "start"
end sub

sub onPlayerState()
    if m.player.state = "playing" and m.pendingSeek > 0 then
        m.player.seek = m.pendingSeek
        m.pendingSeek = 0
    end if
end sub

sub onPoll()
    curPos = m.player.position
    if curPos <> invalid then
        mins = Int(curPos / 60)
        secs = curPos mod 60
        secStr = NumToStr(secs)
        if secs < 10 then secStr = "0" + secStr
        m.progress.text = NumToStr(mins) + ":" + secStr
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
            saveResume()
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
    else if key = "options" or key = "*" then
        toggleShuffle()
        return true
    else if key = "back" then
        saveResume()
        return false
    end if
    return false
end function

sub toggleShuffle()
    m.shuffle = not m.shuffle
    if m.shuffle and m.queue.count() > 1 then
        ' Fisher-Yates on a copy, keeping current track first
        cur = invalid
        if m.queueIndex < m.queue.count() then
            cur = m.queue[m.queueIndex]
        end if
        arr = []
        for each q in m.queue
            arr.push(q)
        end for
        n = arr.count()
        for i = n - 1 to 1 step -1
            j = rnd(i + 1) - 1
            tmp = arr[i]
            arr[i] = arr[j]
            arr[j] = tmp
        end for
        ' move current to front
        if cur <> invalid then
            newArr = [cur]
            for each q in arr
                if q <> cur then newArr.push(q)
            end for
            arr = newArr
        end if
        m.queue = arr
        m.queueIndex = 0
    end if
    if m.shuffle then
        m.progress.text = m.progress.text + "  [shuffle]"
    end if
end sub

sub saveResume()
    if m.currentTrackId = invalid or m.currentTrackId = "" then return
    reg = CreateObject("roRegistrySection", "SubsonicSettings")
    reg.Write("lastTrackId", m.currentTrackId)
    if m.player.position <> invalid then
        reg.Write("lastPosition", NumToStr(m.player.position))
    end if
    reg.Flush()
end sub