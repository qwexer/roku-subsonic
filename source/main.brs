' Roku Subsonic - entry point
sub Main()
    screen = CreateObject("roSGScreen")
    m.port = CreateObject("roMessagePort")
    screen.SetMessagePort(m.port)

    scene = screen.CreateScene("MainScene")
    screen.Show()
    scene.setFocus(true)
    ' keep reference to avoid unused warning
    m.scene = scene

    ' Simple event loop; the scene handles its own navigation.
    while true
        msg = wait(0, m.port)
        if type(msg) = "roSGScreenEvent" then
            if msg.isScreenClosed() then
                return
            end if
        end if
    end while
end sub