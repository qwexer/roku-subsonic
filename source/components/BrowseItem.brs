sub init()
end sub

sub update()
    content = m.top.itemContent
    if content = invalid then return
    m.top.findNode("label").text = content.title
    pc = m.top.findNode("poster")
    if content.HDPosterUrl <> invalid and content.HDPosterUrl <> "" then
        pc.uri = content.HDPosterUrl
    else
        pc.uri = "pkg:/images/placeholder.png"
    end if
end sub