sub init()
    m.query = m.top.findNode("query")
    m.list = m.top.findNode("list")
    m.empty = m.top.findNode("empty")
    m.searchBtn = m.top.findNode("searchBtn")
    m.searchBtn.observeField("buttonSelected", "onSearch")

    reg = CreateObject("roRegistrySection", "SubsonicSettings")
    m.baseUrl = reg.Read("url")
    m.user = reg.Read("user")
    m.pass = reg.Read("pass")

    m.top.setFocus(true)
end sub

sub onSearch()
    q = m.query.text
    if q = "" then return
    res = SubsonicSearch3(m.baseUrl, m.user, m.pass, q)
    content = CreateObject("roSGNode", "ContentNode")
    count = 0
    if res = invalid then
        m.empty.text = "Network or auth error. Check settings."
        m.list.content = content
        return
    end if
    if res <> invalid then
        if res.artist <> invalid then
            for each a in res.artist
                node = content.CreateChild("ContentNode")
                node.title = "Artist: " + a.name
                node.id = a.id
                if a.coverArt <> invalid then
                    node.HDPosterUrl = SubsonicCoverArtUrl(m.baseUrl, m.user, m.pass, a.coverArt, 80)
                else
                    node.HDPosterUrl = "pkg:/images/placeholder.png"
                end if
                count = count + 1
            end for
        end if
        if res.album <> invalid then
            for each al in res.album
                node = content.CreateChild("ContentNode")
                node.title = "Album: " + al.name
                node.id = al.id
                if al.coverArt <> invalid then
                    node.HDPosterUrl = SubsonicCoverArtUrl(m.baseUrl, m.user, m.pass, al.coverArt, 80)
                else
                    node.HDPosterUrl = "pkg:/images/placeholder.png"
                end if
                count = count + 1
            end for
        end if
        if res.song <> invalid then
            for each s in res.song
                node = content.CreateChild("ContentNode")
                node.title = "Track: " + s.title + " - " + s.artist
                node.id = s.id
                if s.coverArt <> invalid then
                    node.HDPosterUrl = SubsonicCoverArtUrl(m.baseUrl, m.user, m.pass, s.coverArt, 80)
                else
                    node.HDPosterUrl = "pkg:/images/placeholder.png"
                end if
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

function onKeyEvent(key as string, press as boolean) as boolean
    if press and key = "OK" then
        if m.query.hasFocus() then
            onSearch()
            return true
        end if
    end if
    return false
end function