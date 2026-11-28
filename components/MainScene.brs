' Main scene: screen stack navigation.
sub init()

    m.top.backgroundColor = "0x1a1a2eFF"
    m.stack = m.top.findNode("screenStack")
    m.title = m.top.findNode("title")
    m.subtitle = m.top.findNode("subtitle")
    m.hint = m.top.findNode("hint")
    m.screens = []
    pushScreen("HomeScreen")

    ' First launch: prompt for settings if none stored
    reg = CreateObject("roRegistrySection", "SubsonicSettings")
    if reg.Read("url") = "" then
        pushScreen("SettingsScreen")
    end if
end sub

sub updateChrome()
    hasScreen = (m.screens.count() > 0)
    m.title.visible = not hasScreen
    m.subtitle.visible = not hasScreen
    m.hint.visible = not hasScreen
end sub

sub pushScreen(name as string)
    screen = CreateObject("roSGNode", name)
    if screen = invalid then return
    ' Hide the previous screen so it does not show through
    if m.screens.count() > 0 then
        m.screens[m.screens.count() - 1].visible = false
    end if
    m.stack.appendChild(screen)
    m.screens.push(screen)
    updateChrome()
    ' Observe play/drill requests if the screen supports them
    if screen.hasField("playRequest") then
        screen.observeField("playRequest", "onPlayRequest")
    end if
    if screen.hasField("drillRequest") then
        screen.observeField("drillRequest", "onDrillRequest")
    end if
    if screen.hasField("openScreen") then
        screen.observeField("openScreen", "onOpenScreen")
    end if
    screen.setFocus(true)

end sub

sub popScreen()
    if m.screens.count() = 0 then return
    screen = m.screens.pop()
    m.stack.removeChild(screen)
    if m.screens.count() > 0 then
        m.screens[m.screens.count() - 1].visible = true
        m.screens[m.screens.count() - 1].setFocus(true)
    else
        m.top.setFocus(true)
    end if
    updateChrome()
end sub

sub onPlayRequest(event as object)
    data = event.GetData()
    if data = invalid then return
    trackId = data.trackId
    queueStr = data.queue
    if trackId = invalid or trackId = "" then return
    ' split queue string into array
    ids = []
    if queueStr <> invalid and queueStr <> "" then
        ' manual split on comma
        cur = ""
        for i = 0 to len(queueStr) - 1
            c = mid(queueStr, i + 1, 1)
            if c = "," then
                if cur <> "" then ids.push(cur)
                cur = ""
            else
                cur = cur + c
            end if
        end for
        if cur <> "" then ids.push(cur)
    end if
    if ids.count() = 0 then ids.push(trackId)
    ' push NowPlayingScreen on top
    pushScreen("NowPlayingScreen")
    if m.screens.count() > 0 then
        np = m.screens[m.screens.count() - 1]
        np.queueIds = ids
        np.playTrackId = trackId
    end if
end sub

sub onDrillRequest(event as object)
    data = event.GetData()
    if data = invalid then return
    dtype = data.type
    if dtype = "artist" then
        pushScreen("BrowseScreen")
        if m.screens.count() > 0 then
            bs = m.screens[m.screens.count() - 1]
            bs.openArtistId = data.id
            bs.openArtistName = data.name
        end if
    else if dtype = "album" then
        pushScreen("BrowseScreen")
        if m.screens.count() > 0 then
            bs = m.screens[m.screens.count() - 1]
            bs.openAlbumId = data.id
            bs.openAlbumName = data.name
        end if
    end if
end sub

sub onOpenScreen(event as object)
    screen = event.getRoSGNode()
    if screen = invalid then return
    name = screen.openScreen
    if name = invalid or name = "" then return
    ' capture args before reset
    pendingQuery = ""
    if screen.hasField("pendingSearchQuery") then pendingQuery = screen.pendingSearchQuery
    browseMode = ""
    if screen.hasField("browseMode") then browseMode = screen.browseMode
    pushScreen(name)
    if m.screens.count() > 0 then
        topScreen = m.screens[m.screens.count() - 1]
        if name = "BrowseScreen" and topScreen.hasField("mode") then
            topScreen.mode = browseMode
        end if
        if name = "SearchScreen" and topScreen.hasField("searchQuery") then
            if pendingQuery <> "" then topScreen.searchQuery = pendingQuery
        end if
    end if
    ' reset trigger fields
    screen.openScreen = ""
    if screen.hasField("pendingSearchQuery") then screen.pendingSearchQuery = ""
    if screen.hasField("browseMode") then screen.browseMode = ""
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return false
    if m.screens.count() > 0 then
        ' Let the top screen handle first; if it returns false, handle back here
        if key = "back" then
            popScreen()
            return true
        end if
        return false
    end if
    ' Home-level shortcuts
    if key = "OK" then
        pushScreen("BrowseScreen")
        if m.screens.count() > 0 then
            bs = m.screens[m.screens.count() - 1]
            if bs.hasField("mode") then bs.mode = "artists"
        end if
        return true
    else if key = "options" or key = "*" then
        pushScreen("SettingsScreen")
        return true
    else if key = "play" then
        pushScreen("SearchScreen")
        return true
    end if
    return false
end function