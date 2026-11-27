' Main scene: placeholder home. Will be replaced by a screen stack.
sub init()
    m.top.backgroundColor = "0x1a1a2eFF"
    m.top.setFocus(true)
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if press then
        if key = "back" then
            return false ' let the system handle exit
        end if
    end if
    return false
end function