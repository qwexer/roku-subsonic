' Browse screen: Artists -> Albums -> Tracks.

sub init()
    print "BrowseScreen init"
    m.list = m.top.findNode("list")
    m.title = m.top.findNode("title")
    m.empty = m.top.findNode("empty")
    m.retryBtn = m.top.findNode("retry")
    m.retryBtn.observeField("buttonSelected", "onRetry")
    m.list.observeField("itemSelected", "onItemSelected")

    reg = CreateObject("roRegistrySection", "SubsonicSettings")
    m.baseUrl = reg.Read("url")
    m.user = reg.Read("user")
    m.pass = reg.Read("pass")

    m.state = 0
    m.albumsMode = false
    m.artistId = ""
    m.artistName = ""
    m.albumId = ""
    m.albumName = ""
    m.trackIds = []
    m.retryKind = "artists"
    m.retryId = ""
    m.retryName = ""

    m.task = invalid
    m.list.setFocus(true)
end sub

sub startTask(url as string, cb as string)
    t = CreateObject("roSGNode", "SubsonicTask")
    t.url = url
    t.observeField("status", cb)
    m.task = t
    t.control = "RUN"
end sub

sub loadArtists()
    m.state = 0
    m.retryKind = "artists"
    m.retryId = ""
    m.retryName = ""
    m.title.text = "Artists"
    m.empty.text = "Loading..."
    m.retryBtn.visible = false
    url = m.baseUrl + "/rest/getArtists.view?" + SubsonicAuthQuery(m.user, m.pass)
    startTask(url, "onArtistsTaskDone")
end sub

sub onArtistsTaskDone()
    print "onArtistsTaskDone"
    t = m.task
    m.list.setFocus(true)
    if t = invalid then return
    body = t.body
    json = ParseJSON(body)
    resp = SubsonicResponse(json)
    if not SubsonicIsOk(resp) then
        m.empty.text = "Network or auth error. Check settings."
        m.retryBtn.visible = true
        m.list.content = CreateObject("roSGNode", "ContentNode")
        return
    end if
    m.retryBtn.visible = false
    artists = []
    if resp.artists <> invalid and resp.artists.index <> invalid then
        for each idx in resp.artists.index
            if idx.artist <> invalid then
                for each a in idx.artist
                    artists.push(a)
                end for
            end if
        end for
    end if
    populate(artists, "name", "coverArt")
end sub

sub loadAlbums(artistId as string, artistName as string)
    m.state = 1
    m.retryKind = "albums"
    m.retryId = artistId
    m.retryName = artistName
    m.artistId = artistId
    m.artistName = artistName
    m.title.text = artistName
    m.empty.text = "Loading..."
    m.retryBtn.visible = false
    url = m.baseUrl + "/rest/getArtist.view?id=" + UrlEncode(artistId) + "&" + SubsonicAuthQuery(m.user, m.pass)
    startTask(url, "onAlbumsTaskDone")
end sub

sub onAlbumsTaskDone()
    t = m.task
    if t = invalid then return
    body = t.body
    json = ParseJSON(body)
    resp = SubsonicResponse(json)
    if not SubsonicIsOk(resp) then
        m.empty.text = "Network or auth error."
        m.retryBtn.visible = true
        m.list.content = CreateObject("roSGNode", "ContentNode")
        return
    end if
    m.retryBtn.visible = false
    albums = []
    if resp.artist <> invalid and resp.artist.album <> invalid then
        albums = resp.artist.album
    end if
    populate(albums, "name", "coverArt")
end sub

sub loadTracks(albumId as string, albumName as string)
    m.state = 2
    m.retryKind = "tracks"
    m.retryId = albumId
    m.retryName = albumName
    m.albumId = albumId
    m.albumName = albumName
    m.title.text = albumName
    m.empty.text = "Loading..."
    m.retryBtn.visible = false
    url = m.baseUrl + "/rest/getAlbum.view?id=" + UrlEncode(albumId) + "&" + SubsonicAuthQuery(m.user, m.pass)
    startTask(url, "onTracksTaskDone")
end sub

sub onTracksTaskDone()
    t = m.task
    if t = invalid then return
    body = t.body
    json = ParseJSON(body)
    resp = SubsonicResponse(json)
    if not SubsonicIsOk(resp) then
        m.empty.text = "Network or auth error."
        m.retryBtn.visible = true
        m.list.content = CreateObject("roSGNode", "ContentNode")
        return
    end if
    m.retryBtn.visible = false
    tracks = []
    if resp.album <> invalid and resp.album.song <> invalid then
        tracks = resp.album.song
    end if
    m.trackIds = []
    if tracks <> invalid then
        for each tr in tracks
            m.trackIds.push(tr.id)
        end for
    end if
    populate(tracks, "title", "coverArt")
end sub

sub loadAlbumsList()
    m.state = 1
    m.albumsMode = true
    m.retryKind = "albumsAll"
    m.retryId = ""
    m.retryName = ""
    m.title.text = "Albums"
    m.empty.text = "Loading..."
    m.retryBtn.visible = false
    url = m.baseUrl + "/rest/getAlbumList2.view?type=alphabeticalByName&size=500&" + SubsonicAuthQuery(m.user, m.pass)
    startTask(url, "onAlbumsListTaskDone")
end sub

sub onAlbumsListTaskDone()
    t = m.task
    if t = invalid then return
    body = t.body
    json = ParseJSON(body)
    resp = SubsonicResponse(json)
    if not SubsonicIsOk(resp) then
        m.empty.text = "Network or auth error."
        m.retryBtn.visible = true
        m.list.content = CreateObject("roSGNode", "ContentNode")
        return
    end if
    m.retryBtn.visible = false
    albums = []
    if resp.albumList2 <> invalid and resp.albumList2.album <> invalid then
        albums = resp.albumList2.album
    end if
    populate(albums, "name", "coverArt")
end sub

sub populate(items as object, titleField as string, artField as string)
    print "populate count="; items.count()
    content = CreateObject("roSGNode", "ContentNode")
    if items <> invalid then
        for each it in items
            node = content.CreateChild("ContentNode")
            node.title = it[titleField]
            node.id = it.id
            if it[artField] <> invalid and it[artField] <> "" then
                node.HDPosterUrl = SubsonicCoverArtUrl(m.baseUrl, m.user, m.pass, it[artField], 80)
            else
                node.HDPosterUrl = "pkg:/images/placeholder.png"
            end if
        end for
    end if
    m.list.content = content
    if items = invalid or items.count() = 0 then
        if m.empty.text = "" then
            m.empty.text = "No results."
        end if
    else
        m.empty.text = ""
    end if
end sub

sub onItemSelected()
    idx = m.list.itemSelected
    content = m.list.content
    child = content.GetChild(idx)
    if child = invalid then return
    if m.state = 0 then
        loadAlbums(child.id, child.title)
    else if m.state = 1 then
        loadTracks(child.id, child.title)
    else
        ' Build queue from current album tracks
        queue = m.trackIds
        if queue = invalid or queue.count() = 0 then
            queue = [child.id]
        end if
        qstr = ""
        for each qid in queue
            if qstr = "" then
                qstr = qid
            else
                qstr = qstr + "," + qid
            end if
        end for
        m.top.playRequest = { trackId: child.id, queue: qstr }
    end if
end sub

sub onRetry()
    if m.retryKind = "artists" then
        loadArtists()
    else if m.retryKind = "albums" then
        loadAlbums(m.retryId, m.retryName)
    else if m.retryKind = "albumsAll" then
        loadAlbumsList()
    else if m.retryKind = "tracks" then
        loadTracks(m.retryId, m.retryName)
    end if
end sub

sub onModeChanged()
    mode = m.top.mode
    if mode = "albums" then
        m.albumsMode = true
        loadAlbumsList()
    else if mode = "artists" then
        m.albumsMode = false
        loadArtists()
    end if
end sub

sub onOpenArtistId()
    id = m.top.openArtistId
    if id = "" then return
    name = m.top.openArtistName
    if name = "" then name = "Artist"
    loadAlbums(id, name)
end sub

sub onOpenAlbumId()
    id = m.top.openAlbumId
    if id = "" then return
    name = m.top.openAlbumName
    if name = "" then name = "Album"
    loadTracks(id, name)
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if press and key = "back" then
        if m.state = 2 then
            if m.albumsMode then
                loadAlbumsList()
            else
                loadAlbums(m.artistId, m.artistName)
            end if
            return true
        else if m.state = 1 then
            if m.albumsMode then
                ' root album list: allow pop to previous screen
                return false
            else
                loadArtists()
                return true
            end if
        end if
    end if
    return false
end function