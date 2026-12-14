# 04. 客户端配置、实战排错与防泄露防封铁律

---

## 一、全平台客户端推荐与安装

### 1. macOS（Apple Silicon `arm64`）安装 `v2rayN`
- 从官方 Release（[2dust/v2rayN](https://github.com/2dust/v2rayN/releases)）下载对应芯片架构的 **`v2rayN-macos-arm64.dmg`**（注意勿下错成 Intel 的 `v2rayN-macos-64.dmg`）。
- 拖入 `/Applications` 后，在终端执行官方命令解除 macOS 隔离拦截（防止提示“应用已损坏”）：
  ```bash
  xattr -cr /Applications/v2rayN.app
  ```
- 新版 `v2rayN`（如 `v7.25+`）已自带最新 `Xray`（`v26.10+`）、`mihomo` 与 `sing_box` 内核，**开箱即用全部 3 条节点与 TUN 虚拟网卡模式**。
- **开 TUN 模式要点**：开启 TUN 需管理员（`sudo`）授权，开启后浏览器与终端（如 Claude Code）均自动走代理；路由保持 `V4-绕过大陆(Whitelist)` 即可。

### 2. Windows / macOS 通用 Clash 客户端
- 推荐开源的 **[Clash Verge Rev](https://github.com/clash-verge-rev/clash-verge-rev/releases)**（原生内置最新 Mihomo 内核，支持 `VLESS + Reality`、`Hysteria2` 与服务模式 TUN）。
- 导入 Clash 专属订阅链接即可自动获取全部节点与国内直连分流规则。

### 3. 手机端（Android / iOS）
- **Android**：`v2rayNG`（标准订阅需进 **左上角 `≡` → 订阅分组设置** 填入，**切勿**把 `http://` 订阅链接贴进主界面 `+ → 从剪贴板导入`）；或 `Clash Meta for Android` / `FlClash`。
- **iOS**：`Clash Mi` 或 `Shadowrocket`（小火箭）。

---

## 二、真实高频踩坑排错手册

### 故障 1：同局域网其他设备正常，单台电脑连 `VLESS-Reality` 始终 `-1`
- **🔥 根因（`Xray v26.9.8+` 破坏性升级）**：服务端运行 `Xray v26.11+` 时，REALITY **强制要求客户端在 TLS ClientHello 中携带后量子参数 `X25519MLKEM768`**。旧内核客户端（如老版 `v2rayN` 内置的 `Xray 26.1.18` 或老版 Clash）发不出该参数，会被服务端**静默丢弃（日志零报错，客户端直接 `-1`）**。
- **解法**：
  1. **立刻可用**：切换至服务端提供的 **`#3 · VMess + WS`** 兼容节点；
  2. **彻底根治**：在旧电脑的 `v2rayN` 中更新 **Xray-core** 至 `v26.10+`（或安装最新版 **v2rayN / Clash Verge Rev**）。
- **辅助排查**：核对单台电脑**系统时间误差不得超过 90 秒**，且已彻底退出 Windscribe 等其他 VPN。

### 故障 2：手机 Clash Mi 显示“已连接”，但速度 `0 B/s` 或出口仍是国内 IP
- **根因**：切到了 **「全局」模式**，但 `代理` 下的 `GLOBAL` 默认选中了 **`DIRECT`（直连）**！
- **解法**：切回 **「规则」模式**（或在 `GLOBAL` 里手动选中 `US-4837-Team` / `US-4837-Hy2`）。另外界面上的 `0 B/s` 只是静止瞬间网速，测速应打开 `fast.com` 或 `speed.cloudflare.com`。

### 故障 3：Clash Mi 第一次点测延迟显示 `1000ms+`
- **根因**：① Clash 首次冷启动测延迟包含完整握手往返，连点 2~3 次看稳定值；② 若撞上晚高峰（20:00~23:00）且本地为电信宽带连 4837，TCP 单线程易抖动。
- **解法**：刷新订阅切换至 **`Hysteria2`（UDP 加速节点）**，并用 `fast.com` / `speed.cloudflare.com` 测真实下载速度与丢包率。

### 故障 4：`v2rayNG` 粘贴面板导出的 `vmess://` 链接报「无效链接」
- **根因**：① 误把 `http://` 订阅网址粘进了 `+ → 从剪贴板导入`；② `3X-UI v3.12` 自动导出的 `vmess://` JSON 省略了经典字段 `"aid":"0"` 且将 `port` 写为数字、`tls` 写为 `"none"`，严格解析器会拒收。
- **解法**：通过 `≡ → 订阅分组设置` 导入标准订阅 URL，或手工补齐标准单行 JSON（含 `"aid":"0"`、字符串 `"port"`、空字符串 `"tls":""`）或使用 `手动输入 [VMess]` 填 6 项核心字段。

### 故障 5：修改服务端端口后，客户端更新订阅失败
- **根因**：客户端开着「系统代理」且当前活动节点已失效，点“通过代理更新订阅”会导致请求发不到服务器。
- **解法**：先选 **「清除系统代理」**，再点 **「更新当前订阅（不通过代理）」**。

---

## 三、WebRTC & DNS 泄露封堵（保护 Claude 账号必做）

即使连上了干净的美国家宽节点，浏览器的 **WebRTC（UDP STUN）** 仍可能绕过代理泄露真实本地 IP！

1. **Chrome / Edge**：安装扩展 **`WebRTC Leak Prevent`** → 将策略设为 **`Disable non-proxied UDP`** 并保存（若已装 `uBlock Origin`，在其隐私设置中勾选「阻止 WebRTC 泄露本地 IP」即可）。
2. **Brave**：`brave://settings/privacy` → WebRTC IP 处理策略选 **停用非代理 UDP**。
3. **Firefox**：`about:config` → 将 `media.peerconnection.enabled` 设为 `false`。
4. **客户端配合**：电脑端保持开启 **TUN 模式**，接管系统级 UDP 与 DNS 解析。
5. **10 秒双站验收**：
   - [browserleaks.com/webrtc](https://browserleaks.com/webrtc) → `Public IP` 只显示 `<YOUR_VPS_IP>` 或 `n/a`；
   - [browserleaks.com/dns](https://browserleaks.com/dns) → 不出现中国境内运营商 DNS；
   - [ipinfo.io/json](https://ipinfo.io/json) → `"ip"` 与 `<YOUR_VPS_IP>` 完全一致。

---

## 四、Claude 长期防封 4 条铁律

1. **固定单一美国出口**：访问 Claude 永远只走这一个独享美国 IP，绝不混用 Windscribe / 机场 / 多国节点乱跳。
2. **浏览器环境隔离**：在 Chrome 中为 Claude 建一个**独立配置文件（Profile）**，装好防 WebRTC 泄露插件，绝不在未开代理时打开它。
3. **团队多个人号必须隔离 IP**：多位成员使用各自付费 Claude 个人 Pro/Max 号时，通过 `3X-UI` 出站分流做到 **一人一独立美国静态住宅 IP**，杜绝连坐。
4. **正规干净支付**：升级会员优先使用正规海外卡或 **iOS 美区 App Store 礼品卡内购**，远离滥用虚拟卡段。
