#!/usr/bin/env bash
# install_agents_skill.sh
# 把本目录的 AGENTS.md、CLAUDE.md、GEMINI.md 与 .agents/ 安装到目标项目。
# 新版复制并核对成功后再替换 AGENTS.md、CLAUDE.md、GEMINI.md 与 .agents/，不保留旧 .agents/ 中的多余文件。
# 覆盖前默认把目标原有的 AGENTS.md、CLAUDE.md、GEMINI.md 和 .agents/ 备份到临时目录。
# 实际安装使用 flock，防止同时安装到同一个目标项目。
#
# 用法：
#   ./install_agents_skill.sh <目标项目路径>
#   ./install_agents_skill.sh --dry-run <目标项目路径>   # 只显示会做什么
#   ./install_agents_skill.sh --no-backup <目标项目路径> # 不备份（不建议）
#   ./install_agents_skill.sh -h
#
# 退出码：0 成功；1 参数或环境不对；2 目标不合法（不存在、就是源目录等）

set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
DRY_RUN=0
DO_BACKUP=1
TARGET=""
PROJECT=""

usage() {
  cat <<'EOF'
用法:
  install_agents_skill.sh [选项] <目标项目路径>
  install_agents_skill.sh [选项] project <项目名>
  install_agents_skill.sh --list-projects

把 AGENTS.md、CLAUDE.md、GEMINI.md 与 .agents/ 拷贝到目标项目。先准备并核对新版，再替换旧文件，切换失败时恢复原文件。
上次安装中断时，重跑会先处理上次的暂存状态。
覆盖前默认备份目标原有的 AGENTS.md、CLAUDE.md、GEMINI.md 与 .agents/。

参数:
  目标项目路径        绝对或相对路径（相对路径按当前目录解析）
  project <项目名>    用预置清单里的项目，不用手敲长路径；--list-projects 查看

选项:
  -p, --project <名>  同 project <项目名>
  -l, --list-projects 列出预置项目及路径
  --dry-run           只打印将要执行的动作，不写任何文件
  --no-backup         不备份目标原有文件（不建议）
  -h, --help          显示本帮助

示例:
  ./install_agents_skill.sh ~/work/order-service
  ./install_agents_skill.sh project codeline2
  ./install_agents_skill.sh -p codeline2

装完先读目标项目的 AGENTS.md，按当前任务进入对应流程。
EOF
}

# ---------- 预置项目 ----------
# 新增常用项目只改下面这一处（需要 bash 4+）。名字用短名，路径写绝对路径。
declare -A PRESETS=(
  [codeline2]="/mnt/d/wsl_space/gcz/codeline2"
  [codes]="/mnt/d/codes"
)

preset_path() {
  if [ -z "${PRESETS[$1]:-}" ]; then return 1; fi
  printf '%s\n' "${PRESETS[$1]}"
}

preset_names() {
  echo "预置项目（在脚本顶部的 PRESETS 里增删）:"
  for name in "${!PRESETS[@]}"; do
    printf '  %-12s %s\n' "$name" "${PRESETS[$name]}"
  done
}

die() { echo "错误：$1" >&2; exit "${2:-1}"; }

# ---------- 解析参数 ----------
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --dry-run) DRY_RUN=1 ;;
    --no-backup) DO_BACKUP=0 ;;
    -p|--project)
      shift
      if [ $# -eq 0 ]; then die "选项 -p/--project 后面要写项目名"; fi
      PROJECT="$1"
      ;;
    -l|--list-projects) preset_names; exit 0 ;;
    project)
      shift
      if [ $# -eq 0 ]; then die "project 后面要写项目名，例：project codeline2"; fi
      PROJECT="$1"
      ;;
    --) shift; break ;;
    -*) die "不认识的选项：$1" ;;
    *)
      if [ -n "$TARGET" ]; then
        die "只接受一个目标路径，收到多个：'$TARGET' 和 '$1'"
      fi
      TARGET="$1"
      ;;
  esac
  shift
done
if [ $# -gt 0 ]; then TARGET="$1"; fi
if [ -n "$PROJECT" ]; then
  if [ -n "$TARGET" ]; then
    die "目标路径和项目名只能给一个"
  fi
  TARGET="$(preset_path "$PROJECT")" || die "没有这个预置项目：$PROJECT（用 --list-projects 查看）"
fi
if [ -z "$TARGET" ]; then usage >&2; die "缺少目标：要么给一个项目路径，要么用 project <项目名>。"; fi

# ---------- 校验源 ----------
[ -f "$SRC_DIR/AGENTS.md" ] || die "源目录里没有 AGENTS.md：$SRC_DIR"
[ -f "$SRC_DIR/CLAUDE.md" ] || die "源目录里没有 CLAUDE.md：$SRC_DIR"
[ -f "$SRC_DIR/GEMINI.md" ] || die "源目录里没有 GEMINI.md：$SRC_DIR"
[ -d "$SRC_DIR/.agents" ]   || die "源目录里没有 .agents/：$SRC_DIR"

# ---------- 校验目标 ----------
[ -e "$TARGET" ] || die "目标路径不存在：$TARGET" 2
[ -d "$TARGET" ] || die "目标不是目录：$TARGET" 2
DST="$(cd "$TARGET" && pwd -P)"

if [ "$DST" = "$SRC_DIR" ]; then
  die "目标就是源目录本身，不做自我覆盖：$DST" 2
fi
case "$DST/" in
  "$SRC_DIR"/*) die "目标在源目录内部，会把资产拷进自己：$DST" 2 ;;
esac
if [ "$DST" = "/" ]; then
  die "拒绝把资产装到根目录" 2
fi

echo "源：$SRC_DIR"
echo "目标：$DST"

path_exists() {
  [ -e "$1" ] || [ -L "$1" ]
}

if [ "$DRY_RUN" -eq 1 ]; then
  if [ "$DO_BACKUP" -eq 1 ] && { path_exists "$DST/AGENTS.md" || path_exists "$DST/CLAUDE.md" || path_exists "$DST/GEMINI.md" || path_exists "$DST/.agents"; }; then
    echo "[dry-run] 会备份原有文件到：${TMPDIR:-/tmp}/agents-skill-backup-$(basename "$DST")-*"
  fi
  echo "[dry-run] 会先复制并核对新版，再替换：$DST/AGENTS.md、$DST/CLAUDE.md、$DST/GEMINI.md 和 $DST/.agents/"
  echo "[dry-run] 未写入任何文件。"
  exit 0
fi

command -v flock >/dev/null || die "安装需要 flock 来防止同时修改同一个项目"
exec {LOCK_FD}<"$DST"
flock -n "$LOCK_FD" || die "无法锁定目标目录，请确认没有其他安装正在运行：$DST"

restore_entry() {
  local stage="$1" entry="$2"
  if ! path_exists "$stage/new/$entry"; then
    mv -T -- "$DST/$entry" "$stage/new/$entry" || return 1
  fi
  if path_exists "$stage/old/$entry"; then
    # 目标应为空。若中断后有人补了文件，保留双方内容。
    if path_exists "$DST/$entry"; then return 1; fi
    mv -T -- "$stage/old/$entry" "$DST/$entry" || return 1
  fi
}

restore_install() {
  local stage="$1" recovery_failed=0
  restore_entry "$stage" AGENTS.md || recovery_failed=1
  restore_entry "$stage" CLAUDE.md || recovery_failed=1
  restore_entry "$stage" GEMINI.md || recovery_failed=1
  restore_entry "$stage" .agents || recovery_failed=1
  if [ "$recovery_failed" -eq 1 ]; then
    die "自动恢复失败，请检查目标文件，原文件和临时文件保留在：$stage"
  fi
  echo "安装未完成，已恢复目标原状态。" >&2
}

clear_stage() {
  local stage="$1" settled="$1.settled"
  # 先移出待恢复的目录名，清理中断时重跑只需继续删除。
  mv -T -- "$stage" "$settled" || die "无法标记待清理的安装暂存目录：$stage"
  rm -rf -- "$settled" || die "无法清理安装暂存目录：$settled"
}

recover_previous_install() {
  local stage
  for stage in "$DST"/.agents-install.????????.settled; do
    if [ -d "$stage" ] && [ ! -L "$stage" ]; then
      rm -rf -- "$stage" || die "无法清理安装暂存目录：$stage"
    fi
  done
  for stage in "$DST"/.agents-install.????????; do
    [ -d "$stage" ] && [ ! -L "$stage" ] || continue
    if [ -d "$stage/switching" ]; then
      echo "发现上次未完成的安装：$stage" >&2
      restore_install "$stage"
    elif [ ! -d "$stage/preparing" ] && [ ! -d "$stage/installed" ]; then
      echo "发现没有安装状态记录的暂存目录，已保留：$stage" >&2
      continue
    fi
    clear_stage "$stage"
  done
}

recover_previous_install

if path_exists "$DST/AGENTS.md" && [ ! -f "$DST/AGENTS.md" ] && [ ! -L "$DST/AGENTS.md" ]; then
  die "目标 AGENTS.md 不是文件：$DST/AGENTS.md" 2
fi
if path_exists "$DST/CLAUDE.md" && [ ! -f "$DST/CLAUDE.md" ] && [ ! -L "$DST/CLAUDE.md" ]; then
  die "目标 CLAUDE.md 不是文件：$DST/CLAUDE.md" 2
fi
if path_exists "$DST/GEMINI.md" && [ ! -f "$DST/GEMINI.md" ] && [ ! -L "$DST/GEMINI.md" ]; then
  die "目标 GEMINI.md 不是文件：$DST/GEMINI.md" 2
fi
if path_exists "$DST/.agents" && [ ! -d "$DST/.agents" ] && [ ! -L "$DST/.agents" ]; then
  die "目标 .agents 不是目录：$DST/.agents" 2
fi

# 暂存和切换使用同一文件系统，通过重命名状态目录记录切换进度。
STAGE_DIR="$(mktemp -d -- "$DST/.agents-install.XXXXXXXX")"
BACKUP_DIR=""
BACKUP_COMPLETE=0

finish_install() {
  local status=$?
  trap - EXIT
  trap '' HUP INT TERM
  if [ -d "$STAGE_DIR/switching" ]; then
    restore_install "$STAGE_DIR"
  fi
  if [ -n "$BACKUP_DIR" ] && [ "$BACKUP_COMPLETE" -eq 0 ]; then
    if ! rm -rf -- "$BACKUP_DIR"; then
      echo "无法清理未完成的备份：$BACKUP_DIR" >&2
    fi
  fi
  clear_stage "$STAGE_DIR"
  exit "$status"
}

trap finish_install EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

mkdir -- "$STAGE_DIR/preparing" "$STAGE_DIR/new" "$STAGE_DIR/old"
cp -a -- "$SRC_DIR/AGENTS.md" "$SRC_DIR/CLAUDE.md" "$SRC_DIR/GEMINI.md" "$STAGE_DIR/new/"

cache_excludes=(--exclude=__pycache__ '--exclude=*.pyc' --exclude=.pytest_cache)
tar -C "$SRC_DIR" "${cache_excludes[@]}" -cf - .agents |
  tar -C "$STAGE_DIR/new" -xf - || die "新版 .agents 复制失败"

cmp -s -- "$SRC_DIR/AGENTS.md" "$STAGE_DIR/new/AGENTS.md" || die "新版 AGENTS.md 核对失败"
cmp -s -- "$SRC_DIR/CLAUDE.md" "$STAGE_DIR/new/CLAUDE.md" || die "新版 CLAUDE.md 核对失败"
cmp -s -- "$SRC_DIR/GEMINI.md" "$STAGE_DIR/new/GEMINI.md" || die "新版 GEMINI.md 核对失败"
diff -qr --no-dereference "${cache_excludes[@]}" -- "$SRC_DIR/.agents" "$STAGE_DIR/new/.agents" ||
  die "新版 .agents 核对失败"

if [ "$DO_BACKUP" -eq 1 ] && { path_exists "$DST/AGENTS.md" || path_exists "$DST/CLAUDE.md" || path_exists "$DST/GEMINI.md" || path_exists "$DST/.agents"; }; then
  BACKUP_DIR="$(mktemp -d -- "${TMPDIR:-/tmp}/agents-skill-backup-$(basename "$DST")-XXXXXXXX")"
  for entry in AGENTS.md CLAUDE.md GEMINI.md .agents; do
    if path_exists "$DST/$entry"; then
      cp -a -- "$DST/$entry" "$BACKUP_DIR/"
    fi
  done
  BACKUP_COMPLETE=1
  echo "已备份原有文件到：$BACKUP_DIR"
fi

mv -T -- "$STAGE_DIR/preparing" "$STAGE_DIR/switching"
for entry in .agents GEMINI.md CLAUDE.md AGENTS.md; do
  if path_exists "$DST/$entry"; then
    mv -T -- "$DST/$entry" "$STAGE_DIR/old/$entry"
  fi
  mv -T -- "$STAGE_DIR/new/$entry" "$DST/$entry"
done
mv -T -- "$STAGE_DIR/switching" "$STAGE_DIR/installed"

# ---------- 结果 ----------
DST_N=$(find "$DST/.agents" -type f | wc -l | tr -d ' ')
echo
echo "安装完成"
echo "  AGENTS.md：$DST/AGENTS.md"
echo "  CLAUDE.md：$DST/CLAUDE.md"
echo "  GEMINI.md：$DST/GEMINI.md"
echo "  .agents/：$DST/.agents/（已安装 $DST_N 个文件）"
if [ -n "$BACKUP_DIR" ]; then
  echo "  备份：$BACKUP_DIR"
else
  echo "  备份：无（目标原本没有这些文件，或用了 --no-backup）"
fi
if [ -d "$DST/docs" ]; then
  echo
  echo "注意：目标已有 docs/，安装不改动它。按 .agents/文档目录.md 核对既有约定；与默认不同时继续用该项目的约定。"
fi
echo
echo "下一步：先读目标项目的 AGENTS.md，按当前任务进入对应流程。"
