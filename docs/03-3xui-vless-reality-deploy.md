# 03. BBR + 3X-UI 三协议部署、Clash 原生订阅与服务端加固

确认 IP 验货全绿通过后，按本指南一次性完成 **BBR 加速 + 三协议并存（抗封主力 + 晚高峰 UDP 加速 + 老客户端兼容）+ Clash/v2ray 双格式订阅 + 防 DMCA/防扫描安全加固**。

---

## 一、开启内核 TCP BBR 加速

```bash
echo -e "net.core.default_qdisc=fq\nnet.ipv4.tcp_congestion_control=bbr" >> /etc/sysctl.conf && sysctl -p
```

---

## 二、极速安装 `3X-UI`（避开 80 端口超时）

```bash
bash <(curl -Ls https://raw.githubusercontent.com/mhsanaei/3x-ui/master/install.sh)
```

### 实测最顺滑的 5 步交互选项（`3X-UI v3.12+`）
1. **Database Selection**：输入 `1`（**SQLite**，轻量省内存）。
2. **Customize Panel Port settings? `[y/N]`**：输入 `n`（自动生成随机端口、随机路径与随机密码）。
3. **Choose SSL certificate setup method**：输入 **`4`**（Skip SSL，避免因家宽上游拦截 80 端口导致 Let's Encrypt 申请超时卡住 30 秒）。
4. **Bind the panel to 127.0.0.1 only? `[y/N]`**：输入 **`n`**（直接回车，确保浏览器可访问面板；选 `y` 会导致只能通过 SSH 隧道访问）。
5. **Install Fail2ban and enable IP Limit? `[Default n]`**：直接按 **回车** 选 `n`。

安装完成后用浏览器打开 `http://<YOUR_VPS_IP>:<PANEL_PORT>/<BASE_PATH>` 登录。

---

## 三、配置 3 条并存入站（覆盖全部网络与客户端）

> ⚠️ **实战核心避坑**：许多家宽/双 ISP 上游默认拦截入站 **`80` 和 `443`** 端口（表现为 Xray 运行正常但流量始终 `0 B`、客户端测速 `-1`）。以下所有入站统一使用 **高位端口**（如 `24443` / `24444` / `24445`）。

### 1. 主力抗封节点：`#1 · VLESS + TCP + Reality + Vision`（TCP `24443`）
- **Protocol**：`vless` / **Port**：`24443` / **Transport**：`tcp (RAW)`
- **Sniffing**：开启（勾选 `HTTP`、`TLS`、`QUIC`）
- **Security**：`Reality`
  - **uTLS / Fingerprint**：`chrome`
  - **Target (Dest) & SNI**：`addons.mozilla.org:443` 与 `addons.mozilla.org`（实测支持 TLS 1.3 + H2，且在 `Xray 26.11+` 中**零 GFW 警告**；避免使用 `www.microsoft.com` 或 `itunes.apple.com` 等会触发 Xray 警告的域名）
  - **Keys**：点击 **Get New Cert** 自动生成
- **Client Flow**：在 **Clients** 页添加客户端并绑定该入站，**Flow** 务必选 **`xtls-rprx-vision`**。

### 2. 晚高峰 UDP 加速节点：`#2 · Hysteria2 + Salamander`（UDP `24444`）
专治电信跨网或晚高峰丢包卡顿！`3X-UI v3.12+` 已原生支持 `hysteria`（v2）入站，支持在面板内直接粘贴自签证书 PEM（`File Content` 模式）。

- **⚠️ 证书生成关键坑（Go `crypto/x509` 兼容）**：
  macOS LibreSSL 默认生成的 EC 证书带显式曲线参数，会被 Xray/Go 报错 `x509: invalid ECDSA parameters` 拒载！**必须显式加上 `-pkeyopt ec_param_enc:named_curve`**（或使用 RSA-2048）：
  ```bash
  openssl req -x509 -nodes -newkey ec \
    -pkeyopt ec_paramgen_curve:prime256v1 \
    -pkeyopt ec_param_enc:named_curve \
    -keyout /tmp/hy2.key -out /tmp/hy2.crt -days 3650 \
    -subj "/CN=bing.com" -addext "subjectAltName=DNS:bing.com"
  ```
- **面板配置**：
  - **Protocol**：`hysteria` / **Port**：`24444` / **Stream**：Version `2`，开启默认 `Salamander` 混淆，QUIC 拥塞控制保持 `BBR`；
  - **Security (TLS)**：`SNI = bing.com`，`ALPN = h3`，**Digital Certificate 1** 选 **`File Content`** 粘贴上述 PEM 证书与私钥；
  - **证书固定（强烈推荐）**：点击 **Pinned Peer Cert SHA-256** 下的 **`Fill from this inbound's certificate`** 自动填入指纹（Clash/Mihomo 订阅会自动生成 `fingerprint`，比 `skip-cert-verify` 更安全）；
  - **Sniffing**：开启（`HTTP`、`TLS`、`QUIC`），并将现有客户端同时绑定到 `#2` 入站。

### 3. 全版本旧端兼容节点：`#3 · VMess + WebSocket`（TCP `24445`）
用于解决旧内核客户端无法连接 `Xray v26.9.8+` REALITY（详见 [04 文档](./04-client-setup-and-troubleshooting.md)），所有设备升级完毕后可在面板一键关闭开关备用：
- **Protocol**：`vmess` / **Port**：`24445`
- **Stream**：`ws`（WebSocket），`Path` 填 `/claude-stream`，`Host` 留空
- **Security**：`None`（VMess AEAD 原生加密，无证书与后量子兼容门槛）
- **Sniffing**：开启（`HTTP`、`TLS`、`QUIC`），同样绑定到客户端。

---

## 四、开启双格式订阅（v2ray + Clash 原生分流）

1. 进入 **Panel Settings → Subscription → General**：
   - 开启 **Subscription Service**（HTTP，默认端口 `2096`）
   - 开启 **Clash / Mihomo subscription**
2. 进入 **Panel Settings → Subscription → Clash / Mihomo**：
   - 开启 **Enable routing**，在全局路由规则中锁死 AI 走代理、国内/局域网自动直连：
     ```text
     DOMAIN-SUFFIX,anthropic.com,PROXY
     DOMAIN-SUFFIX,claude.ai,PROXY
     DOMAIN-SUFFIX,claude.com,PROXY
     DOMAIN-SUFFIX,openai.com,PROXY
     DOMAIN-SUFFIX,chatgpt.com,PROXY
     DOMAIN-SUFFIX,google.com,PROXY
     DOMAIN-SUFFIX,github.com,PROXY
     GEOIP,LAN,DIRECT,no-resolve
     GEOIP,CN,DIRECT
     DOMAIN-SUFFIX,cn,DIRECT
     ```
3. 保存并重启面板后，在 **Clients → Client Information** 中同时拿到两套自动同步全部 3 条节点的订阅链接：
   - **v2rayN / v2rayNG 订阅**：`http://<YOUR_VPS_IP>:2096/<SUB_PATH>/<SUB_ID>`
   - **Clash / Mihomo 订阅**：`http://<YOUR_VPS_IP>:2096/<CLASH_PATH>/<SUB_ID>`（加 `?view=raw` 可直出 YAML）

---

## 五、服务端安全与防滥用加固（必做！）

1. **Xray 路由拦截防 DMCA / 保 IP 清白**：
   在面板 **Xray Configs → Routing** 中添加并启用两条指向 `blocked` 出站的规则：
   - 拦截协议 **`bittorrent`**（防止团队成员后台忘关迅雷/BT 触发美国机房 DMCA 投诉，瞬间毁掉 0 风险极品 IP 甚至封机！）
   - 拦截 IP **`geoip:private`**（阻止私网/局域网探测包出站）
2. **轮换全部初始密码 + 开启面板 2FA**：
   - 终端运行 `passwd` 修改服务器 `root` 密码；
   - 面板 **Panel Settings → Authentication** 修改初始面板密码，并开启 **Two-Factor Authentication (2FA)**。
3. **UFW 防火墙最小化放行**：
   ```bash
   apt install -y ufw
   ufw default deny incoming
   ufw default allow outgoing
   ufw allow <SSH_PORT>/tcp
   ufw allow <PANEL_PORT>/tcp
   ufw allow 2096/tcp
   ufw allow 24443/tcp
   ufw allow 24444/udp
   ufw allow 24445/tcp
   ufw --force enable && ufw status
   ```
