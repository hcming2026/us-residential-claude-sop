# 美国家宽节点搭建 & Claude 稳定防封实战 SOP

> 一套经过真实生产环境从零跑通（含团队扩容、多协议兼容排错、防 WebRTC/DNS 泄露与安全加固）的 **高纯净度美国家宽节点** 选型、验货、部署与运维标准作业程序（SOP）。

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](./LICENSE)
[![Protocols](https://img.shields.io/badge/Protocols-VLESS--Reality%20%7C%20Hysteria2%20%7C%20VMess--WS-blue)](#)
[![Panel](https://img.shields.io/badge/Panel-3X--UI%20v3.12%2B-orange)](#)

---

## ⚠️ 安全与隐私声明

本仓库中的所有 IP 地址、端口、密码、UUID、Reality 密钥、TLS 证书与订阅链接均为**脱敏占位符**（如 `<YOUR_VPS_IP>`、`<UUID>`）。复用时请替换为自己的信息，**切勿将包含真实凭证或节点链接的文件提交到公开仓库**。

---

## 一、架构总览（三协议并存 + 安全防线）

直接用普通机场、共享机房 VPS 或商用 VPN（如 Windscribe 普通节点）访问 **Claude / ChatGPT / 美区流媒体** 极易触发风控。本 SOP 采用 **单机三协议并存 + 服务端路由防滥用 + 客户端分流防泄露** 架构，兼顾个人与团队多设备场景：

```mermaid
flowchart LR
    A["多端设备\n(macOS/Win v2rayN · Clash Verge Rev · Clash Mi · v2rayNG)"] -->|"主力抗封: VLESS + Reality (TCP 高位端口)\n晚高峰加速: Hysteria2 + Salamander (UDP)\n旧端兼容: VMess + WS (TCP)"| B["美国双 ISP 住宅 IP VPS\n(BBR + 3X-UI + 屏蔽 BT/内网)"]
    B -->|"固定独享 0 风险美国双 ISP 出口\n(团队多个人号可再按人挂 ¥20 独立住宅 SOCKS5)"| C["Claude / ChatGPT / 美区服务"]
```

---

## 二、方案对比与成本决策

| 方案 | 架构组成 | 参考月成本 | 适用场景 |
| :--- | :--- | :--- | :--- |
| **个人极省钱** | 现有稳定代理 + 独享静态住宅 SOCKS5（如 IPRoyal `ISP Proxies`） | **~¥20 / 月** | 已有稳定代理、懂客户端链式代理，只需给 Claude 锁固定美国住宅出口 |
| **个人一步到位** | 美国 9929 双 ISP 精简版（1核 1G / 50Mbps / 1TB） | **~¥61 / 月** | 单人专享，三网晚高峰最稳、无需另买中转 |
| **团队主力推荐** | **美国 4837 大带宽双 ISP 进阶版**（2核 2G / **500Mbps** / **8TB**） | **~¥90 / 月** | **3~10 人团队办公 / Claude Team / API**，带宽 10 倍、流量 8 倍 |
| **团队多个人号防连坐** | 4837 进阶版入口机（¥90）+ 每人 1 个 IPRoyal 静态住宅 SOCKS5（¥20/人） | **¥90 + ¥20/人** | 团队成员各自使用不同 Claude 个人 Pro/Max 号，实现 **一人一独立美国 IP** 彻底防连坐 |
| **物理客厅真家宽** | 美西优化中转机 + 物理原生家宽（如 ResiUX AT&T） | **~¥156+ / 月** | 美区银行开户、极端严苛问卷（仅用 Claude 性能过剩） |

---

## 三、SOP 文档目录

1. **[01. 商家选型、团队扩容与下单清单](./docs/01-vendor-selection.md)**
   - 区分中转机 / 双 ISP 优化单机 / 物理真家宽 / 静态住宅代理
   - 9929 单人版 vs 4837 团队大带宽版对比、无自助升级时的 48 小时退余额换购实战
   - 团队多个人 Claude 账号如何用“1 入口 + N 独立出口”防连坐封号
2. **[02. 服务器初始化连接与 IP 纯净度验货](./docs/02-vps-init-and-ip-audit.md)**
   - 排查 `ssh port 22: Connection refused`（VNC + `ss -tlnp` 找自定义 SSH 端口）
   - `IP.Check.Place` 体检报告解读，以及如何客观看待「双 ISP 机房托管」vs「物理真家宽」
3. **[03. BBR + 3X-UI 三协议部署、Clash 原生订阅与服务端加固](./docs/03-3xui-vless-reality-deploy.md)**
   - 开启 BBR 与 `3X-UI v3.12+` 极速安装（`1 → n → 4 → n → n`）
   - 三协议并存：`VLESS + Reality`（高位端口 + `addons.mozilla.org` 零警告）、`Hysteria2`（Go 兼容 P-256 命名曲线自签证书 + SHA-256 证书固定）、`VMess + WS`（全版本旧端兼容）
   - 原生 Clash / Mihomo 订阅与国内直连分流配置
   - 服务端安全防线：屏蔽 BitTorrent（防 DMCA 封机）、屏蔽私有内网 IP、UFW 防火墙收口与面板 2FA
4. **[04. 客户端配置、实战排错与防泄露防封铁律](./docs/04-client-setup-and-troubleshooting.md)**
   - Apple Silicon Mac 安装 `v2rayN-macos-arm64.dmg`（`xattr -cr` 解除拦截 + TUN 模式权限）与 Clash Verge Rev / Clash Mi / v2rayNG 配置
   - **高频踩坑全解**：`Xray v26.9.8+` 后量子 `X25519MLKEM768` 导致旧电脑 `-1` 静默拒连、Clash Mi 误选 `GLOBAL -> DIRECT`、`v2rayNG` 导入报无效链接（3X-UI 缺 `aid:"0"`）
   - WebRTC & DNS 泄露彻底封堵指南 + Claude 长期防封铁律
5. **[自动化辅助脚本](./scripts/audit-and-prepare.sh)**
   - 新机一键查 SSH 端口 + 开 BBR + IP 纯净度体检 + 引导装 `3X-UI`

---

## 四、5 分钟极速起步命令

```bash
# 1. 连接服务器（注意使用主机商后台显示的真实 SSH 端口）
ssh -p <SSH_PORT> root@<YOUR_VPS_IP>

# 2. 一键开启 BBR + IP 纯净度硬核验货
apt update -y && apt install -y curl && \
echo -e "net.core.default_qdisc=fq\nnet.ipv4.tcp_congestion_control=bbr" >> /etc/sysctl.conf && \
sysctl -p && bash <(curl -Ls IP.Check.Place)

# 3. 安装 3X-UI（推荐交互：1 -> n -> 4 -> n -> n）
bash <(curl -Ls https://raw.githubusercontent.com/mhsanaei/3x-ui/master/install.sh)
```

---

## 五、开源协议

[MIT License](./LICENSE)。仅用于合法合规的网络工程学习与个人/团队基础设施运维记录，请遵守当地法律法规与云服务商使用条款。
