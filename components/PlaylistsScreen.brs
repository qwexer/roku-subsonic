sub init()
    m.list = m.top.findNode("list")
    m.list.observeField("itemSelected", "onItemSelected")

    reg = CreateObject("roRegistrySection", "SubsonicSettings")
    m.baseUrl = reg.Read("url")
    m.user = reg.Read("user")
    m.pass = reg.Read("pass")

    playlists = SubsonicGetPlaylists(m.baseUrl, m.user, m.pass)
    content = CreateObject("roSGNode", "ContentNode")
    if playlists <> invalid then
        for each p in playlists
            node = content.CreateChild("ContentNode")
            node.title = p.name
            node.id = p.id
            node.HDPosterUrl = "pkg:/images/placeholder.png"
        end for
    end if
    m.list.content = content
    m.top.setFocus(true)
end sub

sub onItemSelected()
    idx = m.list.itemSelected
    content = m.list.content
    child = content.GetChild(idx)
    if child = invalid then return
    pl = SubsonicGetPlaylist(m.baseUrl, m.user, m.pass, child.id)
    if pl = invalid or pl.entry = invalid then return
    ids = ""
    for each s in pl.entry
        if ids = "" then
            ids = s.id
        else
            ids = ids + "," + s.id
        end if
    end for
    reg = CreateObject("roRegistrySection", "SubsonicSettings")
    reg.Write("pendingQueue", ids)
    reg.Flush()
end sub