' Browse screen: Artists -> Albums -> Tracks.

sub init()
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
    m.artistId = ""
    m.artistName = ""
    m.albumId = ""
    m.albumName = ""
    m.retryKind = "artists"
    m.retryId = ""
    m.retryName = ""

    loadArtists()
    m.top.setFocus(true)
end sub

sub loadArtists()
    m.state = 0
    m.retryKind = "artists"
    m.retryId = ""
    m.retryName = ""
    m.title.text = "Artists"
    artists = SubsonicGetArtists(m.baseUrl, m.user, m.pass)
    if artists = invalid then
        m.empty.text = "Network or auth error. Check settings."
        m.retryBtn.visible = true
        m.list.content = CreateObject("roSGNode", "ContentNode")
        return
    end if
    m.retryBtn.visible = false
    populate(artists, "name", "coverArt", true)
end sub

sub loadAlbums(artistId as string, artistName as string)
    m.state = 1
    m.retryKind = "albums"
    m.retryId = artistId
    m.retryName = artistName
    m.artistId = artistId
    m.artistName = artistName
    m.title.text = artistName
    artist = SubsonicGetArtist(m.baseUrl, m.user, m.pass, artistId)
    if artist = invalid then
        m.empty.text = "Network or auth error."
        m.retryBtn.visible = true
        m.list.content = CreateObject("roSGNode", "ContentNode")
        return
    end if
    m.retryBtn.visible = false
    albums = []
    if artist.album <> invalid then
        albums = artist.album
    end if
    populate(albums, "name", "coverArt", true)
end sub

sub loadTracks(albumId as string, albumName as string)
    m.state = 2
    m.retryKind = "tracks"
    m.retryId = albumId
    m.retryName = albumName
    m.albumId = albumId
    m.albumName = albumName
    m.title.text = albumName
    album = SubsonicGetAlbum(m.baseUrl, m.user, m.pass, albumId)
    if album = invalid then
        m.empty.text = "Network or auth error."
        m.retryBtn.visible = true
        m.list.content = CreateObject("roSGNode", "ContentNode")
        return
    end if
    m.retryBtn.visible = false
    tracks = []
    if album.song <> invalid then
        tracks = album.song
    end if
    populate(tracks, "title", "coverArt", false)
end sub

sub populate(items as object, titleField as string, artField as string, isContainer as boolean)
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
        m.selectedTrackId = child.id
    end if
end sub

sub onRetry()
    if m.retryKind = "artists" then
        loadArtists()
    else if m.retryKind = "albums" then
        loadAlbums(m.retryId, m.retryName)
    else if m.retryKind = "tracks" then
        loadTracks(m.retryId, m.retryName)
    end if
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if press and key = "back" then
        if m.state = 2 then
            loadAlbums(m.artistId, m.artistName)
            return true
        else if m.state = 1 then
            loadArtists()
            return true
        end if
    end if
    return false
end function