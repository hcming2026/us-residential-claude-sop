#!/usr/bin/env bash
# ==============================================================================
# US Residential VPS Audit & Preparation Script (Debian / Ubuntu)
# 用途：检查 SSH 端口 -> 开启 BBR 加速 -> 运行 IP 纯净度验货 -> 可选安装 3X-UI
# 使用前请先阅读脚本内容，切勿在生产关键业务机上盲目执行。
# ==============================================================================

set -euo pipefail

if [[ "$(id -u)" -ne 0 ]]; then
  echo "[ERROR] 请使用 root 权限运行本脚本（sudo bash $0）"
  exit 1
fi

echo "=================================================="
echo "1. 检查当前监听的 TCP 端口（核对真实 SSH 端口）"
echo "=================================================="
ss -tlnp || true
echo ""

echo "=================================================="
echo "2. 安装基础工具 (curl) 并开启内核 TCP BBR 加速"
echo "=================================================="
apt-get update -y
apt-get install -y curl

if ! grep -q "net.ipv4.tcp_congestion_control=bbr" /etc/sysctl.conf; then
  cat <<'EOF' >> /etc/sysctl.conf
net.core.default_qdisc=fq
net.ipv4.tcp_congestion_control=bbr
EOF
fi
sysctl -p
echo "[OK] 当前拥塞控制算法：$(sysctl -n net.ipv4.tcp_congestion_control)"
echo ""

echo "=================================================="
echo "3. 运行 IP.Check.Place 验货脚本（检查双 ISP / 欺诈分 / 解锁）"
echo "=================================================="
bash <(curl -Ls IP.Check.Place)
echo ""

read -r -p "IP 体检是否满意？若确认干净并准备安装 3X-UI 请输入 y 回车，否则直接回车退出 [y/N]: " ans
if [[ "${ans:-N}" =~ ^[Yy]$ ]]; then
  echo "[INFO] 开始安装官方 MHSanaei/3x-ui 面板..."
  echo "[TIP]  建议：数据库选 1 (SQLite)，面板端口选 n (随机安全端口)，Fail2ban 默认 n"
  bash <(curl -Ls https://raw.githubusercontent.com/mhsanaei/3x-ui/master/install.sh)
else
  echo "[INFO] 已退出。如 IP 质量不佳，建议在商家保障窗口内申请更换或退款。"
fi
