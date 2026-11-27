' Settings screen: server URL, username, password. Persisted in roRegistrySection.

sub init()
    m.reg = CreateObject("roRegistrySection", "SubsonicSettings")
    m.url = m.top.findNode("url")
    m.user = m.top.findNode("user")
    m.pass = m.top.findNode("pass")
    m.status = m.top.findNode("status")

    ' Load saved values
    m.url.text = m.reg.Read("url")
    m.user.text = m.reg.Read("user")
    m.pass.text = m.reg.Read("pass")

    m.saveBtn = m.top.findNode("save")
    m.testBtn = m.top.findNode("test")
    m.saveBtn.observeField("buttonSelected", "onSave")
    m.testBtn.observeField("buttonSelected", "onTest")
    m.top.setFocus(true)
end sub

sub onSave()
    m.reg.Write("url", m.url.text)
    m.reg.Write("user", m.user.text)
    m.reg.Write("pass", m.pass.text)
    m.reg.Flush()
    m.status.text = "Saved."
end sub

sub onTest()
    m.status.text = "Testing..."
    ok = SubsonicPing(m.url.text, m.user.text, m.pass.text)
    if ok then
        m.status.text = "Connection OK"
    else
        m.status.text = "Connection failed"
    end if
end sub