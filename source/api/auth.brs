' Subsonic authentication helpers.

function GenerateSalt() as string
    dt = CreateObject("roDateTime")
    rnd = CreateObject("roRandom")
    rnd.SetSeed(dt.GetSecondsSinceEpoch())
    chars = "abcdefghijklmnopqrstuvwxyz0123456789"
    salt = ""
    for i = 0 to 11
        idx = rnd.GetInteger(0, len(chars) - 1)
        salt = salt + mid(chars, idx + 1, 1)
    end for
    return salt
end function

function Md5Hex(input as string) as string
    digest = CreateObject("roEVPDigest")
    digest.SetMessageDigest("md5")
    digest.Update(input)
    return digest.Final()
end function

function TokenAuth(password as string, salt as string) as string
    return Md5Hex(password + salt)
end function

function UrlEncode(s as string) as string
    ut = CreateObject("roUrlTransfer")
    return ut.Escape(s)
end function

function NumToStr(v as dynamic) as string
    s = Str(v)
    while left(s, 1) = " "
        s = mid(s, 2)
    end while
    return s
end function