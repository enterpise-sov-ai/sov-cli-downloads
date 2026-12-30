# sov-cli 官方下载站

Sovereign AI 面向 SaaS 开发者的命令行工具与配套开发 Skill。

请在 [GitHub Releases](https://github.com/enterpise-sov-ai/sov-cli-downloads/releases) 选择对应操作系统和处理器架构的发行文件。下载无需 GitHub 账号。

- [下载首页](https://enterpise-sov-ai.github.io/sov-cli-downloads/)
- [版本记录与发行文件](https://github.com/enterpise-sov-ai/sov-cli-downloads/releases)

本仓库仅用于公开分发。GitHub 自动生成的 Source code 压缩包仅包含下载站文件，不包含 CLI 程序。请使用各版本发布说明中列出的安装包和校验文件。

请勿在公开讨论中提供员工 Key、登录凭证或企业业务数据。

登录前请确认企业服务已部署 CLI 授权页及接口。安装和检查更新无需登录。

使用 [发布公钥](release-public.pem) 核验下载文件。公钥的 DER 格式 SHA-256 指纹为 `26c98126c4f1c56fadb6b5c299a08d73c9d31e6670180a628956784e16db2997`。以 Linux x64 为例，在同一目录中放置公钥、程序和对应的签名文件后执行

```sh
openssl pkey -pubin -in release-public.pem -outform DER | openssl dgst -sha256
openssl dgst -sha256 -verify release-public.pem -signature sov-cli-linux-amd64.sig sov-cli-linux-amd64
```

核对指纹并确认输出 `Verified OK` 后再运行程序。

## 调用归因

支持归因的版本可通过 `--app-id` 和 `--business-id` 指定应用及业务对象。参数范围、升级检查见[调用归因说明](usage-attribution-upgrade.md)。
