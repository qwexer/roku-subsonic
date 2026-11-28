' Now Playing screen: audio playback, queue, controls.

sub init()
    m.art = m.top.findNode("art")
    m.title = m.top.findNode("title")
    m.artist = m.top.findNode("artist")
    m.album = m.top.findNode("album")
    m.queuePos = m.top.findNode("queuePos")
    m.status = m.top.findNode("status")
    m.elapsed = m.top.findNode("elapsed")
    m.progressTrack = m.top.findNode("progressTrack")
    m.progressFill = m.top.findNode("progressFill")
    m.durationLbl = m.top.findNode("duration")
    m.controls = m.top.findNode("controls")
    m.toggles = m.top.findNode("toggles")
    m.btnPrev = m.top.findNode("btnPrev")
    m.btnRew = m.top.findNode("btnRew")
    m.btnPlay = m.top.findNode("btnPlay")
    m.btnFfwd = m.top.findNode("btnFfwd")
    m.btnNext = m.top.findNode("btnNext")
    m.btnShuffle = m.top.findNode("btnShuffle")
    m.btnRepeat = m.top.findNode("btnRepeat")
    m.player = m.top.findNode("player")
    m.poll = m.top.findNode("poll")
    m.poll.observeField("fire", "onPoll")
    m.player.observeField("state", "onPlayerState")

    m.btnPrev.observeField("buttonSelected", "onBtnPrev")
    m.btnRew.observeField("buttonSelected", "onBtnRew")
    m.btnPlay.observeField("buttonSelected", "onBtnPlay")
    m.btnFfwd.observeField("buttonSelected", "onBtnFfwd")
    m.btnNext.observeField("buttonSelected", "onBtnNext")
    m.btnShuffle.observeField("buttonSelected", "onBtnShuffle")
    m.btnRepeat.observeField("buttonSelected", "onBtnRepeat")

    m.controlButtons = [m.btnPrev, m.btnRew, m.btnPlay, m.btnFfwd, m.btnNext]
    m.controlIndex = 2
    m.barWidth = 520

    reg = CreateObject("roRegistrySection", "SubsonicSettings")
    m.baseUrl = reg.Read("url")
    m.user = reg.Read("user")
    m.pass = reg.Read("pass")

    m.queue = []
    m.queueIndex = 0
    m.playing = false
    m.shuffle = false
    m.repeatMode = "all"
    m.currentTrackId = ""
    m.songDuration = 0
    m.resumePosition = 0
    m.pendingSeek = 0
    m.task = invalid

    updateShuffleLabel()
    updateRepeatLabel()
    updatePlayLabel()

    m.top.setFocus(true)
    m.btnPlay.setFocus(true)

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
    ' Keep queue index in sync with the track being played
    if m.queue <> invalid and m.queue.count() > 0 then
        for i = 0 to m.queue.count() - 1
            if m.queue[i] = trackId then
                m.queueIndex = i
                exit for
            end if
        end for
    end if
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
        m.status.text = "Failed to load track"
        return
    end if
    song = resp.song
    trackId = m.songTaskTrackId
    m.title.text = song.title
    m.artist.text = song.artist
    m.album.text = song.album
    if song.coverArt <> invalid then
        m.art.uri = SubsonicCoverArtUrl(m.baseUrl, m.user, m.pass, song.coverArt, 360)
    else
        m.art.uri = "pkg:/images/placeholder.png"
    end if

    m.songDuration = 0
    if song.duration <> invalid then
        m.songDuration = song.duration
    end if
    if m.songDuration > 0 then
        mins = Int(m.songDuration / 60)
        secs = Int(m.songDuration) mod 60
        m.durationLbl.text = NumToStr(mins) + ":" + format2(secs)
    else
        m.durationLbl.text = "0:00"
    end if

    if m.queue.count() > 0 then
        m.queuePos.text = "Track " + NumToStr(m.queueIndex + 1) + " of " + NumToStr(m.queue.count())
    else
        m.queuePos.text = ""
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
    updatePlayLabel()
    m.status.text = "Loading..."
    updateProgress(0)
end sub

sub onPlayerState()
    if m.player.state = "playing" and m.pendingSeek > 0 then
        m.player.seek = m.pendingSeek
        m.pendingSeek = 0
    end if
    if m.player.state = "playing" then
        m.playing = true
    else if m.player.state = "paused" then
        m.playing = false
    else if m.player.state = "buffering" then
        m.status.text = "Buffering..."
    end if
    updatePlayLabel()
end sub

sub onPoll()
    curPos = m.player.position
    if curPos <> invalid then
        updateProgress(curPos)
    end if
    if m.player.state = "finished" and m.playing then
        handleTrackFinished()
    end if
    bs = m.player.bufferingStatus
    if bs <> invalid then
        m.status.text = "Buffering " + NumToStr(bs.percentage) + "%"
    end if
end sub

function currentDuration()
    d = m.player.duration
    if d <> invalid and d > 0 then return d
    if m.songDuration > 0 then return m.songDuration
    return 0
end function

sub updateProgress(p)
    if p = invalid then return
    dur = currentDuration()
    mins = Int(p / 60)
    secs = Int(p) mod 60
    m.elapsed.text = NumToStr(mins) + ":" + format2(secs)
    if dur > 0 then
        dmins = Int(dur / 60)
        dsecs = Int(dur) mod 60
        m.durationLbl.text = NumToStr(dmins) + ":" + format2(dsecs)
        pct = p / dur
        if pct < 0 then pct = 0
        if pct > 1 then pct = 1
        m.progressFill.width = m.barWidth * pct
    end if
    if m.player.state = "playing" then
        m.status.text = "Playing"
    else if m.player.state = "paused" then
        m.status.text = "Paused"
    else if m.player.state = "buffering" then
        m.status.text = "Buffering..."
    end if
end sub

sub handleTrackFinished()
    if m.repeatMode = "one" then
        m.player.control = "replay"
        return
    end if
    if m.queue.count() = 0 then
        m.playing = false
        updatePlayLabel()
        saveResume()
        return
    end if
    m.queueIndex = m.queueIndex + 1
    if m.queueIndex >= m.queue.count() then
        if m.repeatMode = "all" then
            m.queueIndex = 0
        else
            m.playing = false
            m.player.control = "stop"
            updatePlayLabel()
            saveResume()
            return
        end if
    end if
    playTrack(m.queue[m.queueIndex])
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

sub seekBy(delta as integer)
    if m.player.state <> "playing" and m.player.state <> "paused" then return
    curPos = m.player.position
    if curPos = invalid then curPos = 0
    dur = currentDuration()
    newPos = curPos + delta
    if newPos < 0 then newPos = 0
    if dur > 0 and newPos > dur then newPos = dur
    if newPos < 0.5 then newPos = 0.5
    m.player.seek = newPos
    updateProgress(newPos)
end sub

sub updatePlayLabel()
    if m.playing then
        m.btnPlay.text = "Pause"
    else
        m.btnPlay.text = "Play"
    end if
end sub

sub updateShuffleLabel()
    if m.shuffle then
        m.btnShuffle.text = "Shuffle: On"
    else
        m.btnShuffle.text = "Shuffle: Off"
    end if
end sub

sub updateRepeatLabel()
    if m.repeatMode = "off" then
        m.btnRepeat.text = "Repeat: Off"
    else if m.repeatMode = "one" then
        m.btnRepeat.text = "Repeat: One"
    else
        m.btnRepeat.text = "Repeat: All"
    end if
end sub

sub toggleShuffle()
    m.shuffle = not m.shuffle
    if m.shuffle and m.queue.count() > 1 then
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
    updateShuffleLabel()
end sub

sub cycleRepeat()
    if m.repeatMode = "all" then
        m.repeatMode = "one"
    else if m.repeatMode = "one" then
        m.repeatMode = "off"
    else
        m.repeatMode = "all"
    end if
    updateRepeatLabel()
end sub

' Button handlers
sub onBtnPrev()
    playPrev()
end sub
sub onBtnRew()
    seekBy(-10)
end sub
sub onBtnPlay()
    if m.playing then
        m.player.control = "pause"
        m.playing = false
        saveResume()
    else
        m.player.control = "resume"
        m.playing = true
    end if
    updatePlayLabel()
end sub
sub onBtnFfwd()
    seekBy(10)
end sub
sub onBtnNext()
    playNext()
end sub
sub onBtnShuffle()
    toggleShuffle()
end sub
sub onBtnRepeat()
    cycleRepeat()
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
        updatePlayLabel()
        return true
    else if key = "fastforward" then
        seekBy(10)
        return true
    else if key = "rewind" then
        seekBy(-10)
        return true
    else if key = "right" then
        if m.btnShuffle.hasFocus() or m.btnRepeat.hasFocus() then
            if m.btnShuffle.hasFocus() then m.btnRepeat.setFocus(true)
        else
            if m.controlIndex < m.controlButtons.count() - 1 then
                m.controlIndex = m.controlIndex + 1
                m.controlButtons[m.controlIndex].setFocus(true)
            end if
        end if
        return true
    else if key = "left" then
        if m.btnShuffle.hasFocus() or m.btnRepeat.hasFocus() then
            if m.btnRepeat.hasFocus() then m.btnShuffle.setFocus(true)
        else
            if m.controlIndex > 0 then
                m.controlIndex = m.controlIndex - 1
                m.controlButtons[m.controlIndex].setFocus(true)
            end if
        end if
        return true
    else if key = "up" then
        if not (m.btnShuffle.hasFocus() or m.btnRepeat.hasFocus()) then
            m.btnShuffle.setFocus(true)
        end if
        return true
    else if key = "down" then
        if m.btnShuffle.hasFocus() or m.btnRepeat.hasFocus() then
            m.controlButtons[m.controlIndex].setFocus(true)
        end if
        return true
    else if key = "options" or key = "*" then
        toggleShuffle()
        return true
    else if key = "replay" then
        cycleRepeat()
        return true
    else if key = "back" then
        saveResume()
        return false
    end if
    return false
end function

sub saveResume()
    if m.currentTrackId = invalid or m.currentTrackId = "" then return
    reg = CreateObject("roRegistrySection", "SubsonicSettings")
    reg.Write("lastTrackId", m.currentTrackId)
    if m.player.position <> invalid then
        reg.Write("lastPosition", NumToStr(m.player.position))
    end if
    reg.Flush()
end sub

function format2(n as integer) as string
    s = NumToStr(n)
    if n < 10 then s = "0" + s
    return s
end function