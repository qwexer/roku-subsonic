' Browse screen: Artists -> Albums -> Tracks.

sub init()
    m.list = m.top.findNode("list")
    m.title = m.top.findNode("title")
    m.empty = m.top.findNode("empty")
    m.list.observeField("itemSelected", "onItemSelected")

    ' Load credentials
    reg = CreateObject("roRegistrySection", "SubsonicSettings")
    m.baseUrl = reg.Read("url")
    m.user = reg.Read("user")
    m.pass = reg.Read("pass")

    m.state = 0 ' 0=artists,1=albums,2=tracks
    m.artistId = ""
    m.artistName = ""
    m.albumId = ""
    m.albumName = ""

    loadArtists()
    m.top.setFocus(true)
end sub

sub loadArtists()
    m.state = 0
    m.title.text = "Artists"
    artists = SubsonicGetArtists(m.baseUrl, m.user, m.pass)
    populate(artists, "name", "coverArt", true)
end sub

sub loadAlbums(artistId as string, artistName as string)
    m.state = 1
    m.artistId = artistId
    m.artistName = artistName
    m.title.text = artistName
    artist = SubsonicGetArtist(m.baseUrl, m.user, m.pass, artistId)
    albums = []
    if artist <> invalid and artist.album <> invalid then
        albums = artist.album
    end if
    populate(albums, "name", "coverArt", true)
end sub

sub loadTracks(albumId as string, albumName as string)
    m.state = 2
    m.albumId = albumId
    m.albumName = albumName
    m.title.text = albumName
    album = SubsonicGetAlbum(m.baseUrl, m.user, m.pass, albumId)
    tracks = []
    if album <> invalid and album.song <> invalid then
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
            if it[artField] <> invalid then
                node.HDPosterUrl = SubsonicCoverArtUrl(m.baseUrl, m.user, m.pass, it[artField], 80)
            end if
            ' (no extra fields needed)
        end for
    end if
    m.list.content = content
    if items = invalid or items.count() = 0 then
        m.empty.text = "No results."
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
        ' track selected: store for Now Playing to pick up
        m.selectedTrackId = child.id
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