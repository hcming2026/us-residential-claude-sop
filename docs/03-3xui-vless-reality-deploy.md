# 03. BBR 加速 + 3X-UI + VLESS-Reality 一键部署

确认 IP 验货全绿通过后，即可在 5 分钟内部署目前抗封性与稳定性最好的 **`VLESS + TCP + Reality + xtls-rprx-vision`** 协议（无需购买域名，无需自备证书）。

---

## 一、开启内核 TCP BBR 拥塞控制

Debian 11+ 内核默认自带 BBR 模块，开启后可显著提升跨境链路（如 AS9929）的吞吐与抗抖动表现：

```bash
echo -e "net.core.default_qdisc=fq\nnet.ipv4.tcp_congestion_control=bbr" >> /etc/sysctl.conf && sysctl -p
```

确认输出包含 `net.ipv4.tcp_congestion_control = bbr` 即可。

---

## 二、一键安装 `3X-UI` 面板

运行官方安装脚本（[MHSanaei/3x-ui](https://github.com/MHSanaei/3x-ui)）：

```bash
bash <(curl -Ls https://raw.githubusercontent.com/mhsanaei/3x-ui/master/install.sh)
```

### 安装交互推荐选择
1. **Database Selection**：选 `1`（**SQLite**，单人/轻量使用最省内存）。
2. **Customize Panel Port settings? [y/N]**：选 `n`（自动生成随机安全端口、随机路径与随机账号密码，防全网扫描）。
3. **SSL Certificate Setup**：
   - 若尝试 `2`（Let's Encrypt IP 证书）时提示 `Timeout during connect ... Check external port 80`，说明上游默认封禁了 80 端口，安装脚本会自动继续完成；
   - 完成后注意：若无有效证书，面板访问地址需改用 **`http://<YOUR_VPS_IP>:<PANEL_PORT>/<BASE_PATH>`**（去掉 `https` 中的 `s`）。
4. **Install Fail2ban and enable IP Limit? [Default n]**：直接按回车选 `n`。

安装完成后，妥善保存终端输出的 `Access URL`、`Username`、`Password`（也可在服务器 `/etc/x-ui/install-result.env` 中查看）。

---

## 三、创建 `VLESS + Reality` 节点（含真实避坑）

登录 `3X-UI` Web 面板后：

1. 进入左侧 **Inbounds（入站列表）** → 点击 **Add Inbound（添加入站）**。
2. 按下表填写核心参数：

| 字段 | 推荐配置 | 原因与避坑说明 |
| :--- | :--- | :--- |
| **Remark（备注）** | `US-Claude` | 方便客户端识别 |
| **Protocol（协议）** | `vless` | 轻量高效，原生配合 Reality |
| **Port（端口）** | **高位端口（如 `24443`）** | ⚠️ **实战踩坑 #2**：部分家宽/双 ISP 上游默认拦截入站 `80` 和 `443` 端口（表现为 Xray 正常运行但收不到任何流量、客户端测速 `-1`）。优先使用随机高位端口！ |
| **Client → Flow（流控）** | **`xtls-rprx-vision`** | 必选！消除 TLS-in-TLS 指纹特征，显著提升稳定性 |
| **Network（传输）** | `TCP (RAW)` | Reality 标准搭配 |
| **Sniffing（流量探测）** | **开启**（勾选 `HTTP`、`TLS`、`QUIC`） | 保障分流与域名识别准确 |
| **Security（安全）** | **`Reality`** | 无需域名即可模拟真实 TLS 1.3 握手 |
| **uTLS / Fingerprint** | `chrome` | 模拟主流浏览器 TLS 指纹 |
| **Target (Dest) & SNI** | 支持 TLS 1.3 + H2 的冷门/干净大站（如 `itunes.apple.com:443` 或其他非警告目标） | ⚠️ **实战踩坑 #3**：避免 `www.microsoft.com` 等会被 Xray 启动日志警告的目标；尽量选同区域低延迟、支持 TLS 1.3 + H2 + X25519 的正规站点 |
| **Keys（密钥对）** | 点击 **Get New Cert** 自动生成 | 自动填满 Private Key / Public Key 与 Short IDs |

3. 点击 **Create / Update** 保存，回到 **Overview（概览）** 确认 `Xray · Running` 且无 `ERROR` 日志。

---

## 四、开启订阅服务（方便多端一键同步）

如果需要在电脑 `v2rayN` 或手机 `v2rayNG` 里使用订阅链接一键更新：
1. 进入 **Panel Settings（面板设置）→ Subscription（订阅设置）**。
2. 开启 **Subscription Service（订阅服务）**，保持默认端口（如 `2096`）和随机路径，保存并重启面板。
3. 回到 **Clients（客户端）** → 点击节点对应的 **QR Code / Info** 即可复制完整的订阅链接：
   ```text
   http://<YOUR_VPS_IP>:2096/<SUB_PATH>/<SUB_ID>
   ```
   *(若服务器启用了 `ufw` 防火墙，记得放行面板端口、节点端口与订阅端口：`ufw allow <PANEL_PORT>/tcp && ufw allow 24443/tcp && ufw allow 2096/tcp`。)*

---

## 五、部署后安全加固清单

- [ ] 在 **Panel Settings → Authentication** 中修改初始随机面板密码为强密码；
- [ ] 修改服务器 `root` 密码或配置 SSH 公钥登录；
- [ ] 定期通过 `x-ui` 命令行菜单更新 Xray 内核，避免客户端与服务端版本差距过大。
