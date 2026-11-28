sub init()
    m.label = m.top.findNode("label")
end sub

sub update()
    content = m.top.itemContent
    if content = invalid then return
    m.label.text = content.title
end sub