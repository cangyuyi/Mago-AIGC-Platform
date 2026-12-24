#!/usr/bin/env bash
# 单独进程启用浏览器演示，不覆盖用户的 .env 或复用其他服务。
set -euo pipefail
cd "$(dirname "$0")/.."
command -v node >/dev/null || { echo "请安装 Node.js 20 或更高版本" >&2; exit 1; }
node -e 'process.exit(Number(process.versions.node.split(".")[0]) < 20 ? 1 : 0)' || {
  echo "需要 Node.js 20 或更高版本" >&2
  exit 1
}
if [ ! -x apps/web/node_modules/.bin/next ]; then
  echo "首次启动，按锁文件安装前端依赖…"
  ./scripts/pnpm.sh install --filter mago-agent-web... --frozen-lockfile
fi
export NEXT_PUBLIC_DEMO_MODE=true
export NEXT_TELEMETRY_DISABLED=1
port="${PORT:-3000}"
echo "等待 Next.js 就绪后打开 http://127.0.0.1:$port/login，选择「演示登录」。"
echo "本地演示数据保留在浏览器，按 Ctrl+C 停止。"
cd apps/web
if [ "${DEMO_BG:-0}" = 1 ]; then
  log="$(mktemp "${TMPDIR:-/tmp}/mago-demo.XXXXXX")"
  nohup ./node_modules/.bin/next dev -H 127.0.0.1 -p "$port" > "$log" 2>&1 &
  echo "进程 $!，日志 $log"
else
  exec ./node_modules/.bin/next dev -H 127.0.0.1 -p "$port"
fi
