# 美国家宽节点搭建 & Claude 稳定防封实战 SOP

> 一套经过真实生产环境从零跑通（含真实踩坑与排错记录）的 **低成本、高纯净度美国家宽节点** 选型、验货、部署与客户端配置标准作业程序（SOP）。

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](./LICENSE)
[![Stack](https://img.shields.io/badge/Protocol-VLESS%20%2B%20Reality%20%2B%20Vision-blue)](#)
[![Panel](https://img.shields.io/badge/Panel-3X--UI-orange)](#)

---

## ⚠️ 安全与隐私声明

本仓库中的所有 IP 地址、端口、密码、UUID、Reality 密钥、订阅链接均为**脱敏占位符**（如 `<YOUR_VPS_IP>`、`<UUID>`）。你在实际复用时请替换为自己的信息，**切勿将包含真实凭证或节点链接的文件提交到公开仓库**。

---

## 一、背景与架构总览

直接用普通机场、共享机房 VPS 或商用 VPN（如 Windscribe 普通节点）访问 **Claude / ChatGPT / 美区流媒体** 时，由于出口 IP 被大量用户共用或被标记为数据中心（Hosting/VPN），极易触发风控、降智甚至封号。

本 SOP 沉淀了 **3 套不同预算阶梯的稳定方案**，并重点给出实测最省心、三网通用的 **「单机一步到位」** 完整落地步骤：

```mermaid
flowchart LR
    A["本地设备\n(Windows v2rayN / Android v2rayNG / macOS)"] -->|"VLESS + TCP + Reality + Vision\n(高位端口如 24443，无域名)"| B["美国 9929 双 ISP 住宅 IP VPS\n(三网回程 AS9929 优化 + 原生双 ISP 出口)"]
    B -->|"固定独享纯净美国住宅 IP"| C["Claude / ChatGPT / 美区服务"]
```

---

## 二、方案对比与成本决策（先选再付钱）

| 方案 | 架构组成 | 参考月成本 | 适用场景与特点 |
| :--- | :--- | :--- | :--- |
| **方案 1（极致省钱）** | 现有稳定代理（前置） + 独享静态住宅 SOCKS5（如 IPRoyal `ISP Proxies`） | **~¥20 / 月** | 电脑/手机已有稳定节点、熟悉客户端链式代理（`dialer-proxy`），只需给 Claude 锁一个固定美国住宅出口 |
| **方案 2（推荐 · 一步到位）** | **单台优化线路双 ISP 住宅 VPS**（如 LisaHost 美国 9929 双 ISP 精简版） | **~¥61 / 月** | **最省心、彻底脱离第三方机场与 VPN**；自带三网回程 AS9929 加速 + 双 ISP 原生住宅 IP，无需另买中转机 |
| **方案 3（极客双机）** | 美西优化中转机（如 PPFlight GLIDE，联通/移动友好） + 静态住宅 SOCKS5 | **~¥58 / 月** | 中转与落地解耦，换出口 IP 只需 ¥20；注意电信用户勿选 GLIDE |
| **方案 4（物理真家宽）** | 美西优化中转机 + 物理原生家宽 VPS（如 ResiUX 德州 AT&T） | **~¥156+ / 月** | 仅适合美区银行、高额 PayPal 等极端风控业务；仅用于 Claude 属于性能过剩 |

> 💡 **为什么不用 Windscribe？**
> Windscribe 普通节点属于共享商用 VPN 机房 IP，易触发 Claude 风控；其官方静态住宅 IP 强制年付 \$96 且非独享（约 10 人共享），性价比低于上述方案。

---

## 三、SOP 目录导航

建议按顺序阅读与执行：

1. **[01. 商家选型与下单清单](./docs/01-vendor-selection.md)**
   - 辨别「中转线路机」「双 ISP 优化机」「物理家宽落地机」的角色差异
   - 避坑指南（首月月付、48 小时验货窗口、系统镜像选 Debian 勿选 Windows）
2. **[02. 服务器连接与 IP 纯净度硬核验货](./docs/02-vps-init-and-ip-audit.md)**
   - 踩坑排查：`ssh port 22: Connection refused` 时如何通过 VNC + `ss -tlnp` 找真实 SSH 端口
   - 使用 `IP.Check.Place` 核查双 ISP 属性、Scamalytics/AbuseIPDB 欺诈分与原生解锁
3. **[03. BBR 加速 + 3X-UI + VLESS-Reality 一键部署](./docs/03-3xui-vless-reality-deploy.md)**
   - 开启 Linux 内核 TCP BBR
   - 安装 `MHSanaei/3x-ui` 面板（SQLite、随机安全端口、80 端口不通时的 HTTP 回退处理）
   - 创建 `VLESS + TCP + Reality + xtls-rprx-vision` 入站（避开被拦的 80/443 端口、配置 Sniffing 与订阅服务）
4. **[04. 客户端导入、故障排查与 Claude 防封铁律](./docs/04-client-setup-and-troubleshooting.md)**
   - Windows `v2rayN` / Android `v2rayNG` / macOS 订阅导入与单节点秒导
   - 实战排错：延迟 `-1` / 订阅拉不下来的 4 大根因与一键修复
   - 长期稳定使用 Claude 的防封清单
5. **[自动化辅助脚本](./scripts/audit-and-prepare.sh)**
   - 一键检查 SSH 端口、开启 BBR、运行 `IP.Check.Place` 体检并引导安装 `3X-UI`

---

## 四、5 分钟极速上手（单机一步到位路线）

```bash
# 1. 连接服务器（若 22 端口被拒，先在 VNC 运行 ss -tlnp 查真实端口）
ssh -p <SSH_PORT> root@<YOUR_VPS_IP>

# 2. 先验货 IP 纯净度（确认低风险、家宽/双 ISP、原生 US 解锁再部署）
apt update -y && apt install -y curl && bash <(curl -Ls IP.Check.Place)

# 3. 开启内核 BBR 拥塞控制加速
echo -e "net.core.default_qdisc=fq\nnet.ipv4.tcp_congestion_control=bbr" >> /etc/sysctl.conf && sysctl -p

# 4. 安装 3X-UI 面板（数据库选 1 SQLite，端口选 n 随机生成，Fail2ban 默认 n）
bash <(curl -Ls https://raw.githubusercontent.com/mhsanaei/3x-ui/master/install.sh)
```

后续在面板中创建 **VLESS + TCP + Reality + `xtls-rprx-vision`** 入站（建议使用高位端口如 `24443` 避免上游拦截 443），开启订阅服务后导入客户端，访问 `ping0.cc` 核验出口 IP 即可使用。

---

## 五、开源协议

本项目采用 [MIT License](./LICENSE)。仅用于合法合规的网络工程学习与个人运维记录，请遵守当地法律法规与各云服务商条款。
