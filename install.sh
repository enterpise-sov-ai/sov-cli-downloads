#!/usr/bin/env bash
set -euo pipefail
version='v1.0.1'
base="https://github.com/enterpise-sov-ai/sov-cli-downloads/releases/download/$version"
case "$(uname -s)" in Linux) os=linux;; Darwin) os=darwin;; *) echo "暂不支持该系统" >&2; exit 1;; esac
case "$(uname -m)" in x86_64|amd64) arch=amd64;; arm64|aarch64) arch=arm64;; *) echo "暂不支持该架构" >&2; exit 1;; esac
name="sov-cli-$os-$arch"
dir="$HOME/.local/bin"
mkdir -p "$dir"
if [[ -e "$dir/sov-cli" ]]; then echo "已安装，请执行 sov-cli update"; exit 1; fi
tmp=$(mktemp -d "$dir/.sov-XXXXXX")
trap 'rm -rf "$tmp"' EXIT
cat >"$tmp/public.pem" <<'KEY'
-----BEGIN PUBLIC KEY-----
MIIBojANBgkqhkiG9w0BAQEFAAOCAY8AMIIBigKCAYEAwWYfHSGm5BeISHjGmOIx
zSboZyw2WeBlj1lnxMOvLfnaCHg9Qs4tBmCjYfsHBVCcjqhIrmdw3QCql3bqoAEY
fIe/44rkefdP3FZnZdkQw37VWRIj5+RrIQOEmIzpdjHlcDoONIP9dgYxhg02OKCL
YRl4/XOKgcEBGdtTDNDumpujK0gFqActLxN4Tzfreqk0i0D62vsnNQEhfHJt5Iv9
jxVwYmBwofA3ZoK33tb7ptmywF1+3kbE293vIF+CAbSrKykNkw0zkwXwfITPkcfp
QnQL7TMk9u/38kK0GK3TiX5PkmilG6mx0fcovjCktbhzoryzD5Ywfvf9PEuUNSrP
9C70ilRXnnxJK1LOkqzXJhIa++ZJGylbUwR94DFV6Pzr9vzQvFAuND/MOnpaZH5V
YN0IMQNaXhoA9JX8nnABD2rsld+y9YgcCtX5NJAI5k8E37cgYeHQuIFjzMiKgphf
uMuRdwaVD2x/j2ZgQTOjr3Ak30KAgC1QT5WtVthwrdAbAgMBAAE=
-----END PUBLIC KEY-----
KEY
for part in "$name" "$name.sig"; do
  curl -fsSL --proto '=https' --proto-redir '=https' "$base/$part" -o "$tmp/$part"
done
openssl dgst -sha256 -verify "$tmp/public.pem" -signature "$tmp/$name.sig" "$tmp/$name"
case "$name" in
  sov-cli-darwin-amd64) expected='B/MgsbP1Gq4EsShp6ORES2e9iqmaWqkC9FVrua9AJ98=';;
  sov-cli-darwin-arm64) expected='4gChKJ3zGr3zmaAsBe3+4HTsmNhjxZMCQN6lhdjby9c=';;
  sov-cli-linux-amd64) expected='3e4MouIx8ar2c8xlRpwZp9w9XklzC6fe1L3wIZdKwA8=';;
  sov-cli-linux-arm64) expected='CHUkhhFf4MxXC60d4Edcj9U6Xg9uXWUVuyOQlQIN7h4=';;
esac
actual=$(openssl dgst -sha256 -binary "$tmp/$name" | openssl base64 -A)
[[ "$actual" == "$expected" ]] || { echo "摘要校验失败" >&2; exit 1; }
chmod 755 "$tmp/$name"
mv "$tmp/$name" "$dir/sov-cli"
echo "已安装 ${version}。请将 $dir 加入 PATH，然后执行 sov-cli login 和 sov-cli setup。"
