' Error classification helpers for Subsonic responses.

function SubsonicErrorMessage(resp as dynamic) as string
    if resp = invalid then
        return "Network error or invalid response."
    end if
    if resp.status = "failed" then
        if resp.error <> invalid then
            if resp.error.message <> invalid then
                return resp.error.message
            end if
            if resp.error.code <> invalid then
                code = resp.error.code
                if code = 40 then return "Authentication failed. Check credentials."
                if code = 50 then return "User not found."
                if code = 70 then return "Server error."
                return "Error code " + NumToStr(code)
            end if
        end if
        return "Request failed."
    end if
    return ""
end function

function IsAuthError(resp as dynamic) as boolean
    if resp = invalid then return false
    if resp.status = "failed" and resp.error <> invalid then
        if resp.error.code = 40 then return true
    end if
    return false
end function