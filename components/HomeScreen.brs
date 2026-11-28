' Home screen: card grids for navigation and recent albums.
sub init()
    m.navGrid = m.top.findNode("navGrid")
    m.albumGrid = m.top.findNode("albumGrid")
    m.empty = m.top.findNode("empty")

    if m.navGrid <> invalid then m.navGrid.observeField("itemSelected", "onNavSelected")
    if m.albumGrid <> invalid then m.albumGrid.observeField("itemSelected", "onAlbumSelected")

    reg = CreateObject("roRegistrySection", "SubsonicSettings")
    m.baseUrl = reg.Read("url")
    m.user = reg.Read("user")
    m.pass = reg.Read("pass")

    populateNav()
    m.task = invalid
    if m.navGrid <> invalid then m.navGrid.setFocus(true)
    m.loadTimer = m.top.findNode("loadTimer")
    if m.loadTimer <> invalid then
        m.loadTimer.observeField("fire", "onLoadTimer")
        m.loadTimer.control = "start"
    end if
end sub

sub onLoadTimer()
    loadRecentAlbums()
end sub

sub populateNav()
    content = CreateObject("roSGNode", "ContentNode")
    items = [
        { title: "Search", image: "pkg:/images/search.png", action: "search" },
        { title: "Artists", image: "pkg:/images/artists.png", action: "artists" },
        { title: "Albums", image: "pkg:/images/albums.png", action: "albums" },
        { title: "Playlists", image: "pkg:/images/playlists.png", action: "playlists" },
        { title: "Settings", image: "pkg:/images/settings.png", action: "settings" }
    ]
    for each it in items
        node = content.CreateChild("ContentNode")
        node.title = it.title
        node.id = it.action
        node.HDPosterUrl = it.image
    end for
    if m.navGrid <> invalid then m.navGrid.content = content
end sub

sub startTask(url as string, cb as string)
    t = CreateObject("roSGNode", "SubsonicTask")
    t.url = url
    t.observeField("status", cb)
    m.task = t
    t.control = "RUN"
end sub

sub loadRecentAlbums()
    if m.baseUrl = "" then
        if m.empty <> invalid then m.empty.text = "Configure settings first."
        return
    end if
    if m.empty <> invalid then m.empty.text = "Loading..."
    url = m.baseUrl + "/rest/getAlbumList2.view?type=newest&size=10&" + SubsonicAuthQuery(m.user, m.pass)
    startTask(url, "onRecentAlbumsTaskDone")
end sub

sub onRecentAlbumsTaskDone()
    t = m.task
    if t = invalid then return
    json = ParseJSON(t.body)
    resp = SubsonicResponse(json)
    content = CreateObject("roSGNode", "ContentNode")
    count = 0
    if SubsonicIsOk(resp) and resp.albumList2 <> invalid and resp.albumList2.album <> invalid then
        for each al in resp.albumList2.album
            node = content.CreateChild("ContentNode")
            node.title = al.name
            node.id = al.id
            if al.coverArt <> invalid and al.coverArt <> "" then
                node.HDPosterUrl = SubsonicCoverArtUrl(m.baseUrl, m.user, m.pass, al.coverArt, 120)
            else
                node.HDPosterUrl = "pkg:/images/placeholder.png"
            end if
            count = count + 1
        end for
    end if
    if m.albumGrid <> invalid then m.albumGrid.content = content
    if count = 0 then
        if SubsonicIsOk(resp) then
            if m.empty <> invalid then m.empty.text = "No recent albums."
        else
            if m.empty <> invalid then m.empty.text = "Network or auth error. Check settings."
        end if
    else
        if m.empty <> invalid then m.empty.text = ""
    end if
end sub

sub onNavSelected()
    if m.navGrid = invalid then return
    idx = m.navGrid.itemSelected
    content = m.navGrid.content
    if content = invalid then return
    child = content.GetChild(idx)
    if child = invalid then return
    action = child.id
    if action = "search" then
        m.top.openScreen = "SearchScreen"
    else if action = "artists" then
        m.top.browseMode = "artists"
        m.top.openScreen = "BrowseScreen"
    else if action = "albums" then
        m.top.browseMode = "albums"
        m.top.openScreen = "BrowseScreen"
    else if action = "playlists" then
        m.top.openScreen = "PlaylistsScreen"
    else if action = "settings" then
        m.top.openScreen = "SettingsScreen"
    end if
end sub

sub onAlbumSelected()
    if m.albumGrid = invalid then return
    idx = m.albumGrid.itemSelected
    content = m.albumGrid.content
    if content = invalid then return
    child = content.GetChild(idx)
    if child = invalid then return
    m.top.drillRequest = { type: "album", id: child.id, name: child.title }
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return false

    if key = "back" then
        return true
    else if key = "up" then
        if m.albumGrid <> invalid and m.albumGrid.hasFocus() then
            if m.navGrid <> invalid then m.navGrid.setFocus(true)
            return true
        end if
        return false
    else if key = "down" then
        if m.navGrid <> invalid and m.navGrid.hasFocus() then
            if m.albumGrid <> invalid then m.albumGrid.setFocus(true)
            return true
        end if
        return false
    end if
    return false
end function