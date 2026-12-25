#!/usr/bin/env bash
# install_agents_skill.sh
# 把工作成果-v2 按纯 skill 方式安装到智能体的技能目录（Codex / Claude / 任意 skills 目录）。
# 装 8 个技能目录和共享目录 codeline-shared/（协作原则.md、Checks.md、文档目录.md、方案与验证环境.md）。
# 技能里的链接在安装时改写到该布局；每个技能的 SKILL.md 指向 codeline-shared/协作原则.md。
# 覆盖前默认把原有同名技能备份到临时目录，支持 dry-run 预览；失败时恢复原状。
#
# 用法：
#   ./install_agents_skill.sh --codex           # ${CODEX_HOME:-$HOME/.codex}/skills
#   ./install_agents_skill.sh --claude          # $HOME/.claude/skills
#   ./install_agents_skill.sh --codeline        # $HOME/.codeline-cli/skills
#   ./install_agents_skill.sh --codex --claude --codeline  # 全部装
#   ./install_agents_skill.sh --skills-dir <目录>
#   ./install_agents_skill.sh --dry-run --codex
#   ./install_agents_skill.sh -h
#
# 退出码：0 成功；1 参数或环境不对；2 目标不合法

set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
DRY_RUN=0
DO_BACKUP=1
SHARED_NAME="codeline-shared"
SKILLS_DIRS=()

usage() {
  cat <<'EOF'
用法:
  install_agents_skill.sh --codex
  install_agents_skill.sh --claude
  install_agents_skill.sh --codeline
  install_agents_skill.sh --codex --claude --codeline
  install_agents_skill.sh --skills-dir <技能目录>

把 8 个技能目录和共享目录 codeline-shared/ 装到智能体的技能目录，不写 AGENTS.md、CLAUDE.md、GEMINI.md 和 .agents/。
每个技能目录含 SKILL.md；共享目录含 协作原则.md（来自 AGENTS.md）、Checks.md、文档目录.md、方案与验证环境.md。

选项:
  --codex             装到 ${CODEX_HOME:-$HOME/.codex}/skills
  --claude            装到 $HOME/.claude/skills
  --codeline          装到 $HOME/.codeline-cli/skills
  --skills-dir <目录> 装到指定目录，可与上面几个目标一起用
  --dry-run           只打印将要执行的动作，不写任何文件
  --no-backup         不备份目标原有同名技能（不建议）
  -h, --help          显示本帮助

示例:
  ./install_agents_skill.sh --codex
  ./install_agents_skill.sh --claude
  ./install_agents_skill.sh --codeline
  ./install_agents_skill.sh --codex --claude --codeline
  ./install_agents_skill.sh --skills-dir ~/.myagent/skills
EOF
}

die() { echo "错误：$1" >&2; exit "${2:-1}"; }

skills_path_exists() { [ -e "$1" ] || [ -L "$1" ]; }

SKILLS_STAGE=""
SKILLS_TARGET=""
SKILLS_ENTRIES=()

finish_skills() {
  local status=$?
  local e
  trap - EXIT
  if [ -n "$SKILLS_STAGE" ] && [ -d "$SKILLS_STAGE" ]; then
    for e in "${SKILLS_ENTRIES[@]}"; do
      if skills_path_exists "$SKILLS_STAGE/old/$e" && ! skills_path_exists "$SKILLS_TARGET/$e"; then
        mv -T -- "$SKILLS_STAGE/old/$e" "$SKILLS_TARGET/$e" 2>/dev/null || true
      fi
    done
    rm -rf -- "$SKILLS_STAGE" 2>/dev/null || true
  fi
  exit "$status"
}

# 按纯 skill 安装：8 个技能目录 + 共享文档目录，不写 AGENTS.md 等入口文件。
install_skills() {
  local skills_dir="$1"
  [ -f "$SRC_DIR/AGENTS.md" ] || die "源目录里没有 AGENTS.md：$SRC_DIR"
  [ -d "$SRC_DIR/.agents/skills" ] || die "源目录里没有 .agents/skills/：$SRC_DIR"
  local doc
  for doc in Checks.md 文档目录.md 方案与验证环境.md; do
    [ -f "$SRC_DIR/.agents/$doc" ] || die "源目录里没有 .agents/$doc：$SRC_DIR"
  done

  local names=() d
  for d in "$SRC_DIR/.agents/skills"/*/; do
    [ -f "$d/SKILL.md" ] || continue
    names+=("$(basename "$d")")
  done
  [ "${#names[@]}" -gt 0 ] || die "源目录里没有可安装的技能：$SRC_DIR/.agents/skills"

  echo "源：$SRC_DIR"
  echo "技能目录：$skills_dir"
  if [ "$DRY_RUN" -eq 1 ]; then
    [ -d "$skills_dir" ] || echo "[dry-run] 会创建技能目录：$skills_dir"
    echo "[dry-run] 会安装技能：${names[*]}"
    echo "[dry-run] 会安装共享文档：$SHARED_NAME/（协作原则.md、Checks.md、文档目录.md、方案与验证环境.md）"
    echo "[dry-run] 未写入任何文件。"
    return 0
  fi

  if [ -e "$skills_dir" ] && [ ! -d "$skills_dir" ]; then
    die "技能目录不是目录：$skills_dir" 2
  fi
  command -v flock >/dev/null || die "安装需要 flock 来防止同时修改同一个技能目录"
  mkdir -p -- "$skills_dir" || die "无法创建技能目录：$skills_dir"
  skills_dir="$(cd "$skills_dir" && pwd -P)"
  [ "$skills_dir" != "/" ] || die "拒绝把技能装到根目录" 2
  case "$skills_dir/" in
    "$SRC_DIR"/*) die "技能目录在源目录内部：$skills_dir" 2 ;;
  esac

  local entries=("$SHARED_NAME" "${names[@]}")
  local stage
  stage="$(mktemp -d -- "$skills_dir/.agents-install.XXXXXXXX")"
  SKILLS_STAGE="$stage"
  SKILLS_TARGET="$skills_dir"
  SKILLS_ENTRIES=("${entries[@]}")
  trap finish_skills EXIT

  mkdir -p -- "$stage/new/$SHARED_NAME" "$stage/old"
  local name
  for name in "${names[@]}"; do
    cp -a -- "$SRC_DIR/.agents/skills/$name" "$stage/new/$name" || die "复制技能失败：$name"
  done
  for doc in Checks.md 文档目录.md 方案与验证环境.md; do
    cp -a -- "$SRC_DIR/.agents/$doc" "$stage/new/$SHARED_NAME/" || die "复制共享文档失败：$doc"
  done
  cp -a -- "$SRC_DIR/AGENTS.md" "$stage/new/$SHARED_NAME/协作原则.md" || die "复制协作原则失败"

  # 改写链接：共享文档集中在 codeline-shared/，技能之间保持同级
  sed -i \
    -e 's#](\.\./\.\./Checks\.md#](../'"$SHARED_NAME"'/Checks.md#g' \
    -e 's#](\.\./\.\./文档目录\.md#](../'"$SHARED_NAME"'/文档目录.md#g' \
    -e 's#](\.\./\.\./方案与验证环境\.md#](../'"$SHARED_NAME"'/方案与验证环境.md#g' \
    "$stage/new"/*/SKILL.md
  sed -i 's#](skills/#](../#g' "$stage/new/$SHARED_NAME/Checks.md"
  sed -i \
    -e 's#](\.agents/skills/#](../#g' \
    -e 's#](\.agents/文档目录\.md#](文档目录.md#g' \
    "$stage/new/$SHARED_NAME/协作原则.md"

  # 每个技能指向协作原则，任一技能被加载都能找到通用原则与共享文档
  local pointer="通用协作原则与文档落点见 [协作原则](../$SHARED_NAME/协作原则.md)；项目根有 \`docs/不变量.md\` 时先读它（不变量与架构红线，人维护，模型只读不改），没有就跳过。"
  local f
  for f in "$stage/new"/*/SKILL.md; do
    awk -v p="$pointer" '{print} /^---$/ && ++n == 2 {print ""; print p}' "$f" > "$f.tmp" && mv -- "$f.tmp" "$f"
  done

  if grep -RIn -e '\.\./\.\./' -e '\.agents/' --include='*.md' "$stage/new" >/dev/null; then
    die "构建后的文档仍残留源目录布局的链接"
  fi
  local missing=0 md target base
  while IFS= read -r md; do
    base="$(dirname "$md")"
    while IFS= read -r target; do
      case "$target" in http*|mailto:*|\#*|'') continue ;; esac
      target="${target%%#*}"
      if [ ! -e "$base/$target" ]; then
        echo "错误：$md 的链接目标不存在：$target" >&2
        missing=1
      fi
    done < <(grep -oE '\]\([^)]+\)' "$md" | sed -E 's/^\]\(//; s/\)$//')
  done < <(find "$stage/new" -type f -name '*.md')
  [ "$missing" -eq 0 ] || die "生成的技能文档存在无效链接"

  local backup="" e any=0
  if [ "$DO_BACKUP" -eq 1 ]; then
    for e in "${entries[@]}"; do
      if skills_path_exists "$skills_dir/$e"; then any=1; fi
    done
    if [ "$any" -eq 1 ]; then
      backup="$(mktemp -d -- "${TMPDIR:-/tmp}/agents-skill-backup-skills-XXXXXXXX")"
      for e in "${entries[@]}"; do
        if skills_path_exists "$skills_dir/$e"; then
          cp -a -- "$skills_dir/$e" "$backup/" || die "备份失败：$skills_dir/$e"
        fi
      done
      echo "已备份原有技能到：$backup"
    fi
  fi

  for e in "${entries[@]}"; do
    if skills_path_exists "$skills_dir/$e"; then
      mv -T -- "$skills_dir/$e" "$stage/old/$e" || die "移动原技能失败：$skills_dir/$e"
    fi
    mv -T -- "$stage/new/$e" "$skills_dir/$e" || die "安装技能失败：$skills_dir/$e"
  done
  trap - EXIT
  rm -rf -- "$stage"

  echo
  echo "安装完成"
  echo "  技能：${names[*]}"
  echo "  共享文档：$skills_dir/$SHARED_NAME/"
  if [ -n "$backup" ]; then
    echo "  备份：$backup"
  else
    echo "  备份：无（目标原本没有这些目录，或用了 --no-backup）"
  fi
  echo
  echo "下一步：在智能体里正常提需求，技能按描述匹配后读取；通用原则在 $SHARED_NAME/协作原则.md。"
}

# ---------- 解析参数 ----------
add_skills_dir() {
  local d="$1" x
  for x in "${SKILLS_DIRS[@]:-}"; do
    if [ "$x" = "$d" ]; then return 0; fi
  done
  SKILLS_DIRS+=("$d")
}

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --dry-run) DRY_RUN=1 ;;
    --no-backup) DO_BACKUP=0 ;;
    --codex) add_skills_dir "${CODEX_HOME:-$HOME/.codex}/skills" ;;
    --claude) add_skills_dir "$HOME/.claude/skills" ;;
    --codeline) add_skills_dir "$HOME/.codeline-cli/skills" ;;
    --skills-dir)
      shift
      if [ $# -eq 0 ]; then die "选项 --skills-dir 后面要写技能目录路径"; fi
      add_skills_dir "$1"
      ;;
    --) shift; break ;;
    -*) die "不认识的选项：$1" ;;
    *) die "不认识的参数：$1（用 --codex、--claude、--codeline 或 --skills-dir <目录>）" ;;
  esac
  shift
done
if [ $# -gt 0 ]; then die "不认识的参数：$1（用 --codex、--claude、--codeline 或 --skills-dir <目录>）"; fi
if [ "${#SKILLS_DIRS[@]}" -eq 0 ]; then
  usage >&2
  die "至少给一个目标：--codex、--claude、--codeline 或 --skills-dir <目录>"
fi

for dir in "${SKILLS_DIRS[@]}"; do
  install_skills "$dir"
done
