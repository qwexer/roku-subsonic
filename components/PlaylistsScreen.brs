' Playlists screen: list playlists, load entries.

sub init()
    print "PlaylistsScreen init"
    m.list = m.top.findNode("list")
    m.list.observeField("itemSelected", "onItemSelected")

    reg = CreateObject("roRegistrySection", "SubsonicSettings")
    m.baseUrl = reg.Read("url")
    m.user = reg.Read("user")
    m.pass = reg.Read("pass")

    m.task = invalid
    m.pendingPlaylistId = ""
    loadPlaylists()
    m.list.setFocus(true)
end sub

sub startTask(url as string, cb as string)
    t = CreateObject("roSGNode", "SubsonicTask")
    t.url = url
    t.observeField("status", cb)
    m.task = t
    t.control = "RUN"
end sub

sub loadPlaylists()
    m.list.content = CreateObject("roSGNode", "ContentNode")
    url = m.baseUrl + "/rest/getPlaylists.view?" + SubsonicAuthQuery(m.user, m.pass)
    startTask(url, "onPlaylistsTaskDone")
end sub

sub onPlaylistsTaskDone()
    print "PlaylistsScreen onPlaylistsTaskDone"
    t = m.task
    if t = invalid then return
    json = ParseJSON(t.body)
    resp = SubsonicResponse(json)
    content = CreateObject("roSGNode", "ContentNode")
    if SubsonicIsOk(resp) then
        playlists = []
        if resp.playlists <> invalid and resp.playlists.playlist <> invalid then
            playlists = resp.playlists.playlist
        end if
        for each p in playlists
            node = content.CreateChild("ContentNode")
            node.title = p.name
            node.id = p.id
            node.HDPosterUrl = "pkg:/images/placeholder.png"
        end for
    end if
    m.list.content = content
    m.list.setFocus(true)
end sub

sub onItemSelected()
    idx = m.list.itemSelected
    content = m.list.content
    child = content.GetChild(idx)
    if child = invalid then return
    m.pendingPlaylistId = child.id
    url = m.baseUrl + "/rest/getPlaylist.view?id=" + UrlEncode(child.id) + "&" + SubsonicAuthQuery(m.user, m.pass)
    startTask(url, "onPlaylistDetailTaskDone")
end sub

sub onPlaylistDetailTaskDone()
    print "PlaylistsScreen onPlaylistDetailTaskDone"
    t = m.task
    if t = invalid then return
    json = ParseJSON(t.body)
    resp = SubsonicResponse(json)
    if not SubsonicIsOk(resp) then return
    pl = resp.playlist
    if pl = invalid or pl.entry = invalid then return
    ids = ""
    firstId = ""
    for each s in pl.entry
        if ids = "" then
            ids = s.id
            firstId = s.id
        else
            ids = ids + "," + s.id
        end if
    end for
    reg = CreateObject("roRegistrySection", "SubsonicSettings")
    reg.Write("pendingQueue", ids)
    reg.Flush()
    if firstId <> "" then
        m.top.playRequest = { trackId: firstId, queue: ids }
    end if
end sub

' (no local key handling; MainScene handles back)