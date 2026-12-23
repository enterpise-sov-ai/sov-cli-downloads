$ErrorActionPreference = 'Stop'
$version = 'v1.0.1'
$arch = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString()
switch ($arch) {
    'X64' { $name = 'sov-cli-windows-amd64.exe'; $expected = '5672c8b02b77160e0d8f2e2e0beb097ca306069a6b0ced0b45a344e250ee7d4a' }
    'Arm64' { $name = 'sov-cli-windows-arm64.exe'; $expected = '25bd379630cc1a5d06bb567a7fef94ec7d54b8b6856d50c9fc8b6589e2aa47cb' }
    default { throw '暂不支持该架构' }
}
$dir = Join-Path $env:LOCALAPPDATA 'sov-cli'
$dest = Join-Path $dir 'sov-cli.exe'
if (Test-Path $dest) { throw '已安装，请执行 sov-cli update' }
$tmp = Join-Path $dir ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $tmp -Force | Out-Null
try {
    $url = "https://github.com/enterpise-sov-ai/sov-cli-downloads/releases/download/$version/$name"
    $file = Join-Path $tmp $name
    Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $file
    Invoke-WebRequest -UseBasicParsing -Uri "$url.sig" -OutFile "$file.sig"
    if ((Get-FileHash $file -Algorithm SHA256).Hash -ne $expected) { throw '摘要校验失败' }
    $param = New-Object System.Security.Cryptography.RSAParameters
    $param.Modulus = [Convert]::FromBase64String('wWYfHSGm5BeISHjGmOIxzSboZyw2WeBlj1lnxMOvLfnaCHg9Qs4tBmCjYfsHBVCcjqhIrmdw3QCql3bqoAEYfIe/44rkefdP3FZnZdkQw37VWRIj5+RrIQOEmIzpdjHlcDoONIP9dgYxhg02OKCLYRl4/XOKgcEBGdtTDNDumpujK0gFqActLxN4Tzfreqk0i0D62vsnNQEhfHJt5Iv9jxVwYmBwofA3ZoK33tb7ptmywF1+3kbE293vIF+CAbSrKykNkw0zkwXwfITPkcfpQnQL7TMk9u/38kK0GK3TiX5PkmilG6mx0fcovjCktbhzoryzD5Ywfvf9PEuUNSrP9C70ilRXnnxJK1LOkqzXJhIa++ZJGylbUwR94DFV6Pzr9vzQvFAuND/MOnpaZH5VYN0IMQNaXhoA9JX8nnABD2rsld+y9YgcCtX5NJAI5k8E37cgYeHQuIFjzMiKgphfuMuRdwaVD2x/j2ZgQTOjr3Ak30KAgC1QT5WtVthwrdAb')
    $param.Exponent = [Convert]::FromBase64String('AQAB')
    $rsa = [System.Security.Cryptography.RSA]::Create()
    $rsa.ImportParameters($param)
    if (!$rsa.VerifyData([IO.File]::ReadAllBytes($file),[IO.File]::ReadAllBytes("$file.sig"),[Security.Cryptography.HashAlgorithmName]::SHA256,[Security.Cryptography.RSASignaturePadding]::Pkcs1)) { throw '签名校验失败' }
    Move-Item $file $dest
    $userPath = [Environment]::GetEnvironmentVariable('Path','User')
    if (($userPath -split ';') -notcontains $dir) { [Environment]::SetEnvironmentVariable('Path',"$dir;$userPath",'User') }
    $env:Path = "$dir;$env:Path"
    Write-Host "已安装 ${version}。请执行 sov-cli login 和 sov-cli setup。"
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force
}
