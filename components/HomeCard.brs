sub init()
    m.poster = m.top.findNode("poster")
    m.label = m.top.findNode("label")
end sub

sub update()
    content = m.top.itemContent
    if content = invalid then return
    m.label.text = content.title
    if content.HDPosterUrl <> invalid and content.HDPosterUrl <> "" then
        m.poster.uri = content.HDPosterUrl
    else
        m.poster.uri = "pkg:/images/placeholder.png"
    end if
end sub