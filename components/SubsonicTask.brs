sub init()
    m.top.functionName = "doGet"
end sub

sub doGet()
    ut = CreateObject("roUrlTransfer")
    ut.SetCertificatesFile("common:/certs/ca-bundle.crt")
    ut.InitClientCertificates()
    ut.SetUrl(m.top.url)
    body = ut.GetToString()
    if body = invalid then body = ""
    m.top.body = body
    m.top.status = "done"
end sub