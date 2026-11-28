' Settings screen: server URL, username, password. Persisted in roRegistrySection.

sub init()
    print "SettingsScreen init"
    m.reg = CreateObject("roRegistrySection", "SubsonicSettings")
    m.url = m.top.findNode("url")
    m.user = m.top.findNode("user")
    m.pass = m.top.findNode("pass")
    m.status = m.top.findNode("status")

    ' Dev default for first-run testing (remove before release)
    if m.reg.Read("url") = "" then
        m.reg.Write("url", "https://jams.murderforhope.org")
        m.reg.Write("user", "roku")
        m.reg.Write("pass", "roku")
        m.reg.Flush()
    end if
    ' Load saved values
    m.url.text = m.reg.Read("url")
    m.user.text = m.reg.Read("user")
    m.pass.text = m.reg.Read("pass")

    m.saveBtn = m.top.findNode("save")
    m.testBtn = m.top.findNode("test")
    m.saveBtn.observeField("buttonSelected", "onSave")
    m.testBtn.observeField("buttonSelected", "onTest")
    m.fields = [m.url, m.user, m.pass, m.saveBtn, m.testBtn]
    m.fieldIndex = 0
    m.url.setFocus(true)
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    print "SettingsScreen onKeyEvent: "; key; " press="; press
    if not press then return false
    cur = m.fields[m.fieldIndex]
    ' If current field is in edit mode (keyboard open), let it handle keys
    if cur.active = true then return false
    if key = "down" then
        if m.fieldIndex < m.fields.count() - 1 then
            m.fieldIndex = m.fieldIndex + 1
            m.fields[m.fieldIndex].setFocus(true)
        end if
        return true
    else if key = "up" then
        if m.fieldIndex > 0 then
            m.fieldIndex = m.fieldIndex - 1
            m.fields[m.fieldIndex].setFocus(true)
        end if
        return true
    end if
    return false
end function

sub onSave()
    m.reg.Write("url", m.url.text)
    m.reg.Write("user", m.user.text)
    m.reg.Write("pass", m.pass.text)
    m.reg.Flush()
    m.status.text = "Saved."
end sub

sub onTest()
    m.status.text = "Testing..."
    url = m.url.text + "/rest/ping.view?" + SubsonicAuthQuery(m.user.text, m.pass.text)
    t = CreateObject("roSGNode", "SubsonicTask")
    t.url = url
    t.observeField("status", "onTestTaskDone")
    m.testTask = t
    t.control = "RUN"
end sub

sub onTestTaskDone()
    t = m.testTask
    if t = invalid then return
    json = ParseJSON(t.body)
    resp = SubsonicResponse(json)
    if SubsonicIsOk(resp) then
        m.status.text = "Connection OK"
    else
        m.status.text = "Connection failed"
    end if
end sub