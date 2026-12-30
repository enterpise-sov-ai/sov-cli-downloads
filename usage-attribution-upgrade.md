# sov-cli 调用归因升级说明

[v1.8.2](https://github.com/enterpise-sov-ai/sov-cli-downloads/releases/tag/v1.8.2) 停止发送 v1.8.1 引入的 `X-Member-Id`。员工归属由网关根据密钥登记信息确定。企业共享密钥的用量归企业，未核实的记录保留待核对状态。

## 是否需要升级

- 原命令可继续省略两个参数。升级前请确认节点支持新的默认应用标识（Node v0.9.10 或兼容版本）。
- 希望将模型请求或节点任务归到应用、项目或订单时，请升级到明确支持此功能的 CLI，确认目标服务也已支持。
- 自建系统如果读取企业用量接口，需要单独适配企业的新用量契约。升级 CLI 不会自动修改自建系统。

## 安装和检查

首次安装请按[下载说明](README.md)选择系统与架构，并核验发行签名。已有安装先检查稳定版本，确认发行说明包含新功能后再更新。

```sh
sov-cli update --check
sov-cli update
sov-cli node run create --help
sov-cli node schedule create --help
sov-cli relay chat --help
```

核对帮助中出现 `--app-id` 和 `--business-id`，已安装的官方开发 Skill 也应随版本更新。查看帮助不提交模型调用。

## 如何选择标识

`node run create`、`node chat` 和 `node schedule create` 向企业节点发送应用编号 `X-App-Id`，可选传业务编号 `X-Business-Id`。直连模型时，仅向 `https://api.aiwiseflow.com` 发送这些标签。应用默认是 `sov-cli`，显式 `--app-id` 优先。CLI 不提供覆盖员工编号的参数。报表归属以服务端核验为准。能否在用量报表看到结果还取决于服务端的采集配置。

应用参数填写应用标识，业务参数填写项目、活动或订单标识。例如同一活动可使用 `--app-id marketing --business-id campaign-42`。两项都可省略，每项最多 1024 字节，标识不授予权限。重试时沿用原始请求号和标识。不要填入姓名、手机号、密钥或登录令牌。创建智能体模板时沿用原有来源要求。

如果帮助中没有新参数，先核对当前版本和安装位置。若升级失败，按发行页选择已核验的上一版本并恢复匹配的开发 Skill。任务结果不明时先查询原任务，避免重复计费。
