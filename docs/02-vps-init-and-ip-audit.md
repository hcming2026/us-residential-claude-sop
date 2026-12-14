# 02. 服务器初始化连接与 IP 纯净度验货

拿到新 VPS 后，**不要急着搭节点，也不要急着登 Claude**。第一步先连上服务器做 **IP 体检**，确认抽到的 IP 干净无污点再继续。

---

## 一、连接服务器与真实踩坑排查

### 常规连接方式（macOS / Linux / Windows Terminal）
```bash
ssh root@<YOUR_VPS_IP>
```

### ⚠️ 实战踩坑 #1：`ssh: connect to host <IP> port 22: Connection refused`

**现象**：刚开机连 22 端口提示 `Connection refused`。

**诊断思路**：
- `Connection refused` 说明 **IP 路由是通的（没有被墙）**，只是目标机器的 `22` 端口没监听。
- 常见原因有两个：
  1. 刚付完款系统还在后台克隆镜像与初始化（等待 3~5 分钟重试）；
  2. **商家模板出于防扫描考虑，将默认 SSH 端口改为了非 22 高位端口**（例如四位或五位数端口）。

**10 秒排查法**：
1. 打开主机商后台的 **VNC 网页控制台**，确认屏幕已停在 `Debian GNU/Linux ... login:`（证明系统已正常启动）。
2. 在 VNC 中输入用户名 `root` 回车，使用控制台的「粘贴内容」功能输入 root 密码回车（Linux 输入密码时屏幕无星号回显，属正常现象）。
3. 登录后执行：
   ```bash
   ss -tlnp
   ```
4. 观察 `sshd` 对应的监听端口（例如 `0.0.0.0:<SSH_PORT>`），之后即可关闭 VNC，回到本地终端用正确端口登录：
   ```bash
   ssh -p <SSH_PORT> root@<YOUR_VPS_IP>
   ```

---

## 二、IP 纯净度与解锁硬核验货

通过 SSH 登录后，执行一站式检测命令（先确保安装 `curl`，再运行社区主流的 `IP.Check.Place` 体检脚本）：

```bash
apt update -y && apt install -y curl && bash <(curl -Ls IP.Check.Place)
```

### 合格验收标准（面向 Claude / AI 场景）

| 检测维度 | 理想/合格表现 | 不合格处理建议 |
| :--- | :--- | :--- |
| **公司类型 / ISP 属性** | 多数主流库显示 **家宽 / ISP**（双 ISP） | 全部显示机房 / Hosting |
| **风险评分（欺诈分）** | `Scamalytics = 0`、`ipapi = 0.00%`、`AbuseIPDB = 0`、`IP2Location` 低风险 | 多家库显示高/极高风险（红/深橙） |
| **风险因子** | `代理 / Tor / VPN / 滥用 / 机器人` 全绿 **否**，地区全 `[US]` | 被标为 VPN / Proxy / Abuse |
| **流媒体与 AI 解锁** | `ChatGPT / TikTok / Netflix / YouTube / Disney+ / Reddit` 全绿 **US 原生** | 出现无法解锁或送中（HK/CN） |
| **黑名单数据库** | 400+ 黑名单库 **黑名单 0 命中** | 命中多个黑名单 |

> 💡 **止损策略**：如果开机验货发现抽到高风险脏 IP，**不要消耗流量、不要部署代理**，立刻在 48 小时保障窗口内发工单申请更换 IP 或按条款退款。

---

## 三、常见疑问：为什么个别检测站仍会标「机房 / 服务器」？

- **行业真相**：双 ISP 住宅 IP VPS（如丽萨主机 9929 / 4837 双 ISP）物理上托管在洛杉矶数据中心机房，但使用的是在主流欧美风控库中登记为 **ISP / 住宅属性** 的原生 IP 段。
- **典型表现**：在 `IPinfo`、`Scamalytics`、`ipapi`、`ipregistry`、`AbuseIPDB` 等核心库中均显示 **家宽 / 0 风险 / 0 黑名单**，但极个别库（如 `IP2Location` 或 `ping0.cc` 部分规则）可能标注 `机房 / 服务器`。
- **对 Claude 的影响**：**无实质影响**。Anthropic / OpenAI 核心看重高权重欺诈分（`0` 分）、400+ 黑名单库 `0` 命中、独享静态不跳 IP 与纯净浏览器环境。只有需要美区银行开户等极端场景，才需要物理客厅光猫拉出的真家宽（但带宽小、无优化且月成本 ¥156+）。
- **误测排查**：如果在检测站看到显示为**国内城市 IP**，说明客户端开了「绕过大陆」导致国内测站走直连，或系统代理未开启；务必用海外测站 **[ipinfo.io/json](https://ipinfo.io/json)** 核对 `"ip"` 是否为你的 `<YOUR_VPS_IP>`。
