' Subsonic / OpenSubsonic API client.

function SubsonicApiVersion() as string
    return "1.16.1"
end function

function SubsonicClientName() as string
    return "roku-subsonic"
end function

function SubsonicAuthQuery(user as string, token as string, salt as string) as string
    q = "u=" + UrlEncode(user)
    q = q + "&t=" + token
    q = q + "&s=" + salt
    q = q + "&v=" + SubsonicApiVersion()
    q = q + "&c=" + SubsonicClientName()
    q = q + "&f=json"
    return q
end function

function NewUrlTransfer() as object
    ut = CreateObject("roUrlTransfer")
    ut.SetCertificatesFile("common:/certs/ca-bundle.crt")
    ut.InitClientCertificates()
    return ut
end function

function HttpGetJson(url as string) as dynamic
    ut = NewUrlTransfer()
    ut.SetUrl(url)
    body = ut.GetToString()
    if body = invalid or body = "" then
        return invalid
    end if
    json = ParseJSON(body)
    return json
end function

function SubsonicResponse(json as dynamic) as dynamic
    if json = invalid then return invalid
    if type(json) <> "roAssociativeArray" then return invalid
    if json["subsonic-response"] <> invalid then
        return json["subsonic-response"]
    end if
    if json.subsonicResponse <> invalid then
        return json.subsonicResponse
    end if
    return invalid
end function

function SubsonicIsOk(resp as dynamic) as boolean
    if resp = invalid then return false
    if resp.status = "ok" then return true
    return false
end function

' Connection test.
function SubsonicPing(baseUrl as string, user as string, password as string) as boolean
    salt = GenerateSalt()
    token = TokenAuth(password, salt)
    url = baseUrl + "/rest/ping.view?" + SubsonicAuthQuery(user, token, salt)
    json = HttpGetJson(url)
    resp = SubsonicResponse(json)
    return SubsonicIsOk(resp)
end function

' Artists list (flattened).
function SubsonicGetArtists(baseUrl as string, user as string, password as string) as object
    salt = GenerateSalt()
    token = TokenAuth(password, salt)
    url = baseUrl + "/rest/getArtists.view?" + SubsonicAuthQuery(user, token, salt)
    json = HttpGetJson(url)
    resp = SubsonicResponse(json)
    if not SubsonicIsOk(resp) then return invalid
    result = []
    if resp.artists <> invalid and resp.artists.index <> invalid then
        for each idx in resp.artists.index
            if idx.artist <> invalid then
                for each a in idx.artist
                    result.push(a)
                end for
            end if
        end for
    end if
    return result
end function

function SubsonicGetArtist(baseUrl as string, user as string, password as string, artistId as string) as dynamic
    salt = GenerateSalt()
    token = TokenAuth(password, salt)
    url = baseUrl + "/rest/getArtist.view?id=" + UrlEncode(artistId) + "&" + SubsonicAuthQuery(user, token, salt)
    json = HttpGetJson(url)
    resp = SubsonicResponse(json)
    if not SubsonicIsOk(resp) then return invalid
    return resp.artist
end function

function SubsonicGetAlbum(baseUrl as string, user as string, password as string, albumId as string) as dynamic
    salt = GenerateSalt()
    token = TokenAuth(password, salt)
    url = baseUrl + "/rest/getAlbum.view?id=" + UrlEncode(albumId) + "&" + SubsonicAuthQuery(user, token, salt)
    json = HttpGetJson(url)
    resp = SubsonicResponse(json)
    if not SubsonicIsOk(resp) then return invalid
    return resp.album
end function

function SubsonicGetSong(baseUrl as string, user as string, password as string, songId as string) as dynamic
    salt = GenerateSalt()
    token = TokenAuth(password, salt)
    url = baseUrl + "/rest/getSong.view?id=" + UrlEncode(songId) + "&" + SubsonicAuthQuery(user, token, salt)
    json = HttpGetJson(url)
    resp = SubsonicResponse(json)
    if not SubsonicIsOk(resp) then return invalid
    return resp.song
end function

function SubsonicSearch3(baseUrl as string, user as string, password as string, query as string) as dynamic
    salt = GenerateSalt()
    token = TokenAuth(password, salt)
    url = baseUrl + "/rest/search3.view?query=" + UrlEncode(query)
    url = url + "&artistCount=20&albumCount=20&songCount=50"
    url = url + "&" + SubsonicAuthQuery(user, token, salt)
    json = HttpGetJson(url)
    resp = SubsonicResponse(json)
    if not SubsonicIsOk(resp) then return invalid
    return resp.searchResult3
end function

function SubsonicCoverArtUrl(baseUrl as string, user as string, password as string, coverArtId as string, size as integer) as string
    ' Use a stable salt so URLs are identical across calls and Roku can cache images.
    salt = "roku-subsonic"
    token = TokenAuth(password, salt)
    url = baseUrl + "/rest/getCoverArt.view?id=" + UrlEncode(coverArtId)
    url = url + "&size=" + NumToStr(size)
    url = url + "&" + SubsonicAuthQuery(user, token, salt)
    return url
end function

function SubsonicGetPlaylists(baseUrl as string, user as string, password as string) as dynamic
    salt = GenerateSalt()
    token = TokenAuth(password, salt)
    url = baseUrl + "/rest/getPlaylists.view?" + SubsonicAuthQuery(user, token, salt)
    json = HttpGetJson(url)
    resp = SubsonicResponse(json)
    if not SubsonicIsOk(resp) then return invalid
    if resp.playlists <> invalid and resp.playlists.playlist <> invalid then
        return resp.playlists.playlist
    end if
    return []
end function

function SubsonicGetPlaylist(baseUrl as string, user as string, password as string, playlistId as string) as dynamic
    salt = GenerateSalt()
    token = TokenAuth(password, salt)
    url = baseUrl + "/rest/getPlaylist.view?id=" + UrlEncode(playlistId) + "&" + SubsonicAuthQuery(user, token, salt)
    json = HttpGetJson(url)
    resp = SubsonicResponse(json)
    if not SubsonicIsOk(resp) then return invalid
    return resp.playlist
end function

function SubsonicGetRandomSongs(baseUrl as string, user as string, password as string, count as integer) as dynamic
    salt = GenerateSalt()
    token = TokenAuth(password, salt)
    url = baseUrl + "/rest/getRandomSongs.view?size=" + NumToStr(count) + "&" + SubsonicAuthQuery(user, token, salt)
    json = HttpGetJson(url)
    resp = SubsonicResponse(json)
    if not SubsonicIsOk(resp) then return invalid
    if resp.randomSongs <> invalid and resp.randomSongs.song <> invalid then
        return resp.randomSongs.song
    end if
    return []
end function

function SubsonicStreamUrl(baseUrl as string, user as string, password as string, songId as string) as string
    salt = "roku-subsonic"
    token = TokenAuth(password, salt)
    url = baseUrl + "/rest/stream.view?id=" + UrlEncode(songId)
    url = url + "&" + SubsonicAuthQuery(user, token, salt)
    return url
end function