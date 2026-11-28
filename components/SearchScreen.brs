' Search screen: keyboard query + search3 results.

sub init()
    print "SearchScreen init"
    m.query = m.top.findNode("query")
    m.list = m.top.findNode("list")
    m.empty = m.top.findNode("empty")
    m.searchBtn = m.top.findNode("searchBtn")
    m.searchBtn.observeField("buttonSelected", "onSearch")
    m.list.observeField("itemSelected", "onItemSelected")

    reg = CreateObject("roRegistrySection", "SubsonicSettings")
    m.baseUrl = reg.Read("url")
    m.user = reg.Read("user")
    m.pass = reg.Read("pass")

    m.task = invalid
    m.resultItems = []
    m.query.setFocus(true)
end sub

sub startTask(url as string, cb as string)
    t = CreateObject("roSGNode", "SubsonicTask")
    t.url = url
    t.observeField("status", cb)
    m.task = t
    t.control = "RUN"
end sub

sub onSearchQueryChanged()
    q = m.top.searchQuery
    if q = invalid or q = "" then return
    m.query.text = q
    onSearch()
end sub

sub onSearch()
    q = m.query.text
    if q = "" then return
    m.empty.text = "Searching..."
    m.list.content = CreateObject("roSGNode", "ContentNode")
    url = m.baseUrl + "/rest/search3.view?query=" + UrlEncode(q)
    url = url + "&artistCount=20&albumCount=20&songCount=50"
    url = url + "&" + SubsonicAuthQuery(m.user, m.pass)
    startTask(url, "onSearchTaskDone")
end sub

sub onSearchTaskDone()
    print "SearchScreen onSearchTaskDone"
    t = m.task
    if t = invalid then return
    m.list.setFocus(true)
    json = ParseJSON(t.body)
    resp = SubsonicResponse(json)
    content = CreateObject("roSGNode", "ContentNode")
    count = 0
    m.resultItems = []
    if not SubsonicIsOk(resp) then
        m.empty.text = "Network or auth error. Check settings."
        m.list.content = content
        return
    end if
    res = resp.searchResult3
    if res <> invalid then
        if res.artist <> invalid then
            for each a in res.artist
                node = content.CreateChild("ContentNode")
                node.title = "Artist: " + a.name
                node.id = a.id
                if a.coverArt <> invalid and a.coverArt <> "" then
                    node.HDPosterUrl = SubsonicCoverArtUrl(m.baseUrl, m.user, m.pass, a.coverArt, 80)
                else
                    node.HDPosterUrl = "pkg:/images/placeholder.png"
                end if
                m.resultItems.push({ kind: "artist", id: a.id, name: a.name })
                count = count + 1
            end for
        end if
        if res.album <> invalid then
            for each al in res.album
                node = content.CreateChild("ContentNode")
                node.title = "Album: " + al.name
                node.id = al.id
                if al.coverArt <> invalid and al.coverArt <> "" then
                    node.HDPosterUrl = SubsonicCoverArtUrl(m.baseUrl, m.user, m.pass, al.coverArt, 80)
                else
                    node.HDPosterUrl = "pkg:/images/placeholder.png"
                end if
                m.resultItems.push({ kind: "album", id: al.id, name: al.name })
                count = count + 1
            end for
        end if
        if res.song <> invalid then
            for each s in res.song
                node = content.CreateChild("ContentNode")
                node.title = "Track: " + s.title + " - " + s.artist
                node.id = s.id
                if s.coverArt <> invalid and s.coverArt <> "" then
                    node.HDPosterUrl = SubsonicCoverArtUrl(m.baseUrl, m.user, m.pass, s.coverArt, 80)
                else
                    node.HDPosterUrl = "pkg:/images/placeholder.png"
                end if
                m.resultItems.push({ kind: "track", id: s.id, name: s.title })
                count = count + 1
            end for
        end if
    end if
    m.list.content = content
    if count = 0 then
        m.empty.text = "No results."
    else
        m.empty.text = ""
    end if
end sub

sub onItemSelected()
    idx = m.list.itemSelected
    if idx < 0 or idx >= m.resultItems.count() then return
    item = m.resultItems[idx]
    if item.kind = "track" then
        m.top.playRequest = { trackId: item.id, queue: item.id }
    else if item.kind = "artist" then
        m.top.drillRequest = { type: "artist", id: item.id, name: item.name }
    else if item.kind = "album" then
        m.top.drillRequest = { type: "album", id: item.id, name: item.name }
    end if
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if press and key = "OK" then
        if m.query.hasFocus() then
            onSearch()
            return true
        end if
    end if
    return false
end function