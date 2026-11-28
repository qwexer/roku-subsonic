' Subsonic authentication helpers.

function GenerateSalt() as string
    dt = CreateObject("roDateTime")
    return NumToStr(dt.GetSecondsSinceEpoch())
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
    ' Manual percent-encoding (roUrlTransfer is MAIN|TASK-only and cannot be
    ' created on the render thread where this is called).
    safe = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.~"
    out = ""
    for i = 0 to len(s) - 1
        c = mid(s, i + 1, 1)
        if instr(safe, c) > 0 then
            out = out + c
        else
            code = asc(c)
            hi = code \ 16
            lo = code mod 16
            hex = "0123456789ABCDEF"
            out = out + "%" + mid(hex, hi + 1, 1) + mid(hex, lo + 1, 1)
        end if
    end for
    return out
end function

function NumToStr(v as dynamic) as string
    s = Str(v)
    while left(s, 1) = " "
        s = mid(s, 2)
    end while
    return s
end function