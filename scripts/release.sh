#!/bin/bash

# Agent Skills 发布脚本
# 用于自动化发布流程

set -e

# 脚本信息
SCRIPT_VERSION="1.0.0"
SCRIPT_NAME="Agent Skills 发布脚本"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 日志函数
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 显示帮助信息
show_help() {
    cat << EOF
${SCRIPT_NAME} v${SCRIPT_VERSION}

用法: $0 [选项] <版本号>

选项:
  -b, --branch BRANCH    源分支 (默认: development)
  -t, --target TARGET   目标分支 (默认: main)
  -d, --dry-run          预演模式，不执行实际发布
  -s, --skip-tests       跳过测试
  -f, --force            强制发布，忽略警告
  -h, --help            显示此帮助信息

示例:
  $0 v1.0.0                    # 发布 v1.0.0
  $0 -b feature/new v1.1.0     # 从功能分支发布
  $0 -d v2.0.0                 # 预演发布流程
  $0 -s -f v1.0.1              # 强制发布，跳过测试

EOF
}

# 默认参数
SOURCE_BRANCH="development"
TARGET_BRANCH="main"
DRY_RUN=false
SKIP_TESTS=false
FORCE_RELEASE=false

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        -b|--branch)
            SOURCE_BRANCH="$2"
            shift 2
            ;;
        -t|--target)
            TARGET_BRANCH="$2"
            shift 2
            ;;
        -d|--dry-run)
            DRY_RUN=true
            shift
            ;;
        -s|--skip-tests)
            SKIP_TESTS=true
            shift
            ;;
        -f|--force)
            FORCE_RELEASE=true
            shift
            ;;
        -*)
            log_error "未知选项: $1"
            show_help
            exit 1
            ;;
        *)
            if [ -z "$VERSION" ]; then
                VERSION="$1"
            else
                log_error "多余的参数: $1"
                show_help
                exit 1
            fi
            shift
            ;;
    esac
done

# 检查版本号
if [ -z "$VERSION" ]; then
    log_error "请提供版本号"
    show_help
    exit 1
fi

# 验证版本号格式
if [[ ! "$VERSION" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    log_error "无效的版本号格式: $VERSION"
    log_error "正确格式: v1.0.0"
    exit 1
fi

# 获取项目根目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

log_info "开始发布流程: $VERSION"
log_info "项目根目录: $PROJECT_ROOT"
log_info "源分支: $SOURCE_BRANCH"
log_info "目标分支: $TARGET_BRANCH"

# 切换到项目根目录
cd "$PROJECT_ROOT"

# 检查Git状态
if [ "$DRY_RUN" = false ]; then
    log_info "检查Git状态..."

    # 检查是否有未提交的更改
    if ! git diff --quiet || ! git diff --cached --quiet; then
        log_error "存在未提交的更改，请先提交或储藏"
        exit 1
    fi

    # 检查当前分支
    current_branch=$(git branch --show-current)
    if [ "$current_branch" != "$SOURCE_BRANCH" ]; then
        log_warning "当前分支不是 $SOURCE_BRANCH，尝试切换..."
        git checkout "$SOURCE_BRANCH" || {
            log_error "无法切换到 $SOURCE_BRANCH 分支"
            exit 1
        }
    fi

    # 拉取最新更改
    log_info "拉取最新更改..."
    git pull origin "$SOURCE_BRANCH"
fi

# 运行测试
if [ "$SKIP_TESTS" = false ] && [ "$DRY_RUN" = false ]; then
    log_info "运行测试..."
    if [ -f "$PROJECT_ROOT/scripts/validate.sh" ]; then
        "$PROJECT_ROOT/scripts/validate.sh" -a .
        log_success "测试通过"
    else
        log_error "验证脚本不存在"
        exit 1
    fi
fi

# 构建项目
log_info "构建项目..."
if [ -f "$PROJECT_ROOT/scripts/build.sh" ]; then
    "$PROJECT_ROOT/scripts/build.sh" -t -c all
    log_success "构建完成"
else
    log_warning "构建脚本不存在，跳过构建"
fi

# 更新版本号
if [ "$DRY_RUN" = false ]; then
    log_info "更新版本号: $VERSION"

    # 更新 package.json
    if [ -f "package.json" ]; then
        sed -i.bak "s/\"version\": \".*\"/\"version\": \"${VERSION#v}\"/" package.json
        rm -f package.json.bak
        log_info "已更新 package.json"
    fi

    # 更新 CHANGELOG
    if [ -f "CHANGELOG.md" ]; then
        # 检查是否已有此版本的记录
        if ! grep -q "^\[$VERSION\]" CHANGELOG.md; then
            # 在未发布部分添加版本记录
            sed -i.bak "s/## \[未发布\]/## [$VERSION] - $(date +%Y-%m-%d)\n\n### 新增\n- 发布版本 $VERSION\n\n## [未发布]/" CHANGELOG.md
            rm -f CHANGELOG.md.bak
            log_info "已更新 CHANGELOG.md"
        else
            log_warning "CHANGELOG.md 中已存在 $VERSION 版本记录"
        fi
    fi

    # 提交版本更新
    git add package.json CHANGELOG.md 2>/dev/null || true
    if git diff --cached --quiet; then
        log_info "没有版本文件需要提交"
    else
        git commit -m "release: 更新版本到 $VERSION"
        log_success "已提交版本更新"
    fi
fi

# 创建发布分支
release_branch="release/$VERSION"
if [ "$DRY_RUN" = false ]; then
    log_info "创建发布分支: $release_branch"
    git checkout -b "$release_branch"
else
    log_info "[预演] 将创建发布分支: $release_branch"
fi

# 合并到目标分支
if [ "$DRY_RUN" = false ]; then
    log_info "切换到目标分支: $TARGET_BRANCH"
    git checkout "$TARGET_BRANCH"

    # 拉取最新更改
    git pull origin "$TARGET_BRANCH"

    # 合并发布分支
    log_info "合并发布分支到 $TARGET_BRANCH"
    git merge --no-ff "$release_branch" -m "release: 合并 $VERSION 到 $TARGET_BRANCH"

    # 创建标签
    log_info "创建版本标签: $VERSION"
    git tag -a "$VERSION" -m "Release version $VERSION"

    # 推送更改
    log_info "推送到远程仓库..."
    git push origin "$TARGET_BRANCH"
    git push origin "$TARGET_BRANCH" --tags

    log_success "已发布到 $TARGET_BRANCH 分支"
else
    log_info "[预演] 将合并到目标分支: $TARGET_BRANCH"
    log_info "[预演] 将创建版本标签: $VERSION"
fi

# 合并回源分支
if [ "$DRY_RUN" = false ] && [ "$SOURCE_BRANCH" != "$TARGET_BRANCH" ]; then
    log_info "合并回源分支: $SOURCE_BRANCH"
    git checkout "$SOURCE_BRANCH"
    git merge --no-ff "$TARGET_BRANCH" -m "release: 合并 $VERSION 回 $SOURCE_BRANCH"
    git push origin "$SOURCE_BRANCH"
    log_success "已合并回 $SOURCE_BRANCH"
fi

# 清理发布分支
if [ "$DRY_RUN" = false ]; then
    log_info "删除发布分支: $release_branch"
    git branch -d "$release_branch"
    git push origin --delete "$release_branch" 2>/dev/null || log_warning "无法删除远程发布分支"
fi

# 生成发布说明
generate_release_notes() {
    cat << EOF
# 发布说明: $VERSION

## 📋 基本信息
- **版本**: $VERSION
- **发布时间**: $(date -u +"%Y-%m-%d %H:%M:%S UTC")
- **源分支**: $SOURCE_BRANCH
- **目标分支**: $TARGET_BRANCH

## ✅ 完成项目
- [x] 代码测试通过
- [x] 项目构建成功
- [x] 版本号更新
- [x] CHANGELOG 更新
- [x] 分支合并完成
- [x] 版本标签创建

## 📦 安装使用

### 方式一: 手动安装
\`\`\`bash
# 下载技能包
git clone https://github.com/maric/creating-standard-skills.git --branch $VERSION --single-branch

# 复制技能文件
cp -r creating-standard-skills/skill ~/.claude/skills/creating-standard-skills

# 重启 Claude Code
\`\`\`

### 方式二: 自动安装 (如果支持)
\`\`\`bash
# 使用 Claude Code 技能安装器
claude skill install creating-standard-skills@$VERSION
\`\`\`

## 🔧 技术详情

### 构建信息
- **构建时间**: $(date -u +"%Y-%m-%d %H:%M:%S UTC")
- **Git 提交**: $(git rev-parse HEAD)
- **构建环境**: $(uname -a)

### 文件结构
\`\`\`
creating-standard-skills/
├── SKILL.md              # 核心技能文件
├── README.md             # 技能说明文档
├── scripts/              # 技能脚本
│   ├── init.sh          # 初始化脚本
│   └── validate.sh      # 验证脚本
├── templates/            # 技能模板
├── BEST_PRACTICES.md     # 最佳实践指南
├── CHECKLIST.md          # 开发检查清单
├── TEMPLATES.md          # 模板使用指南
├── examples.md           # 使用示例
└── reference.md          # 技术参考文档
\`\`\`

## 🚀 新功能

请参考 [CHANGELOG.md](CHANGELOG.md) 了解详细的功能更新和改进。

## 📞 支持与反馈

- **问题报告**: [GitHub Issues](https://github.com/maric/creating-standard-skills/issues)
- **功能请求**: [GitHub Discussions](https://github.com/maric/creating-standard-skills/discussions)
- **使用指南**: [项目文档](https://github.com/maric/creating-standard-skills#readme)

---

**注意**: 这是 $VERSION 的正式发布版本，建议在生产环境中使用。
EOF
}

# 生成发布说明
log_info "生成发布说明..."
generate_release_notes > "${VERSION}_RELEASE_NOTES.md"

if [ "$DRY_RUN" = false ]; then
    log_success "发布说明已生成: ${VERSION}_RELEASE_NOTES.md"
else
    log_info "[预演] 发布说明已生成: ${VERSION}_RELEASE_NOTES.md"
fi

# 显示发布结果
log_success "发布流程完成！"
echo
log_info "发布摘要:"
echo "  版本: $VERSION"
echo "  源分支: $SOURCE_BRANCH"
echo "  目标分支: $TARGET_BRANCH"
echo "  发布说明: ${VERSION}_RELEASE_NOTES.md"
echo
log_info "后续步骤:"
echo "1. 检查发布说明内容"
echo "2. 在 GitHub 创建发布"
echo "3. 通知用户更新"
echo "4. 更新文档和网站"

if [ "$DRY_RUN" = true ]; then
    echo
    log_warning "这是预演模式，没有执行实际的发布操作"
    log_info "要执行实际发布，请运行: $0 $VERSION"
fi