' Subsonic auth helpers. Implement token auth (md5(password+salt)) per spec.
function GenerateSalt() as string
    ' TODO: implement random salt
    return "salty"
end function

function TokenAuth(password as string, salt as string) as string
    ' TODO: md5(password + salt)
    return ""
end function