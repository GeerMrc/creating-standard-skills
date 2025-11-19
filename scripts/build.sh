#!/bin/bash

# Agent Skills 构建脚本
# 用于构建技能发布包

set -e

# 脚本信息
SCRIPT_VERSION="1.0.0"
SCRIPT_NAME="Agent Skills 构建脚本"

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

用法: $0 [选项] [构建目标]

选项:
  -o, --output DIR      输出目录 (默认: dist/)
  -v, --verbose         详细输出
  -c, --clean           清理输出目录
  -t, --test            构建前运行测试
  -h, --help            显示此帮助信息

构建目标:
  skill                 构建技能包 (默认)
  docs                  构建文档
  all                   构建所有内容

示例:
  $0                    # 构建技能包到 dist/
  $0 -o build/ skill    # 构建技能包到 build/
  $0 -t -c all          # 清理并构建所有内容

EOF
}

# 默认参数
OUTPUT_DIR="dist"
BUILD_TARGET="skill"
VERBOSE=false
CLEAN_BUILD=false
RUN_TESTS=false

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        -o|--output)
            OUTPUT_DIR="$2"
            shift 2
            ;;
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        -c|--clean)
            CLEAN_BUILD=true
            shift
            ;;
        -t|--test)
            RUN_TESTS=true
            shift
            ;;
        -*)
            log_error "未知选项: $1"
            show_help
            exit 1
            ;;
        *)
            BUILD_TARGET="$1"
            shift
            ;;
    esac
done

# 检查构建目标
if [[ ! "$BUILD_TARGET" =~ ^(skill|docs|all)$ ]]; then
    log_error "无效的构建目标: $BUILD_TARGET"
    log_error "有效目标: skill, docs, all"
    exit 1
fi

# 获取项目根目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

log_info "开始构建: $BUILD_TARGET"
log_info "项目根目录: $PROJECT_ROOT"
log_info "输出目录: $OUTPUT_DIR"

# 切换到项目根目录
cd "$PROJECT_ROOT"

# 清理输出目录
if [ "$CLEAN_BUILD" = true ]; then
    log_info "清理输出目录..."
    rm -rf "$OUTPUT_DIR"
fi

# 创建输出目录
mkdir -p "$OUTPUT_DIR"

# 运行测试
if [ "$RUN_TESTS" = true ]; then
    log_info "运行测试..."
    if [ -f "$PROJECT_ROOT/scripts/validate.sh" ]; then
        "$PROJECT_ROOT/scripts/validate.sh" -a .
        log_success "测试通过"
    else
        log_error "验证脚本不存在"
        exit 1
    fi
fi

# 构建技能包
build_skill() {
    log_info "构建技能包..."

    local skill_dir="$OUTPUT_DIR/skill"
    mkdir -p "$skill_dir"

    # 复制核心技能文件
    log_info "复制核心技能文件..."
    cp SKILL.md "$skill_dir/"
    cp README.md "$skill_dir/" 2>/dev/null || log_warning "README.md 不存在"

    # 复制参考文档
    log_info "复制参考文档..."
    cp BEST_PRACTICES.md "$skill_dir/" 2>/dev/null || log_warning "BEST_PRACTICES.md 不存在"
    cp CHECKLIST.md "$skill_dir/" 2>/dev/null || log_warning "CHECKLIST.md 不存在"
    cp TEMPLATES.md "$skill_dir/" 2>/dev/null || log_warning "TEMPLATES.md 不存在"
    cp examples.md "$skill_dir/" 2>/dev/null || log_warning "examples.md 不存在"
    cp reference.md "$skill_dir/" 2>/dev/null || log_warning "reference.md 不存在"

    # 复制脚本
    if [ -d "scripts" ]; then
        log_info "复制脚本文件..."
        mkdir -p "$skill_dir/scripts"
        cp -r scripts/* "$skill_dir/scripts/"

        # 设置执行权限
        find "$skill_dir/scripts" -name "*.sh" -exec chmod +x {} \;
    fi

    # 复制模板
    if [ -d "templates" ]; then
        log_info "复制模板文件..."
        mkdir -p "$skill_dir/templates"
        if [ "$(ls -A templates/ 2>/dev/null)" ]; then
            cp -r templates/* "$skill_dir/templates/"
        else
            log_info "templates 目录为空，跳过复制"
        fi
    fi

    # 复制示例
    if [ -d "examples" ]; then
        log_info "复制示例文件..."
        mkdir -p "$skill_dir/examples"
        if [ "$(ls -A examples/ 2>/dev/null)" ]; then
            cp -r examples/* "$skill_dir/examples/"
        else
            log_info "examples 目录为空，跳过复制"
        fi
    fi

    # 验证构建的技能
    log_info "验证构建的技能..."
    if [ -f "$skill_dir/scripts/validate.sh" ]; then
        "$skill_dir/scripts/validate.sh" "$skill_dir"
    fi

    log_success "技能包构建完成: $skill_dir"
}

# 构建文档
build_docs() {
    log_info "构建文档..."

    local docs_dir="$OUTPUT_DIR/docs"
    mkdir -p "$docs_dir"

    # 复制开发文档
    log_info "复制开发文档..."
    cp DEVELOPMENT.md "$docs_dir/" 2>/dev/null || log_warning "DEVELOPMENT.md 不存在"
    cp CHANGELOG.md "$docs_dir/" 2>/dev/null || log_warning "CHANGELOG.md 不存在"
    cp CONTRIBUTING.md "$docs_dir/" 2>/dev/null || log_warning "CONTRIBUTING.md 不存在"

    # 复制项目配置
    cp package.json "$docs_dir/" 2>/dev/null || log_warning "package.json 不存在"
    cp .gitignore "$docs_dir/" 2>/dev/null || log_warning ".gitignore 不存在"

    log_success "文档构建完成: $docs_dir"
}

# 构建所有内容
build_all() {
    build_skill
    build_docs

    # 创建发布信息
    log_info "生成发布信息..."
    cat > "$OUTPUT_DIR/RELEASE_INFO.txt" << EOF
Agent Skills 标准化开发技能发布包
构建时间: $(date -u +"%Y-%m-%d %H:%M:%S UTC")
构建目标: $BUILD_ROOT
版本信息: $(grep '"version"' package.json 2>/dev/null || echo "未知")

目录结构:
├── skill/              # 技能包目录
│   ├── SKILL.md       # 核心技能文件
│   ├── README.md      # 技能说明
│   ├── scripts/       # 技能脚本
│   ├── templates/     # 技能模板
│   └── *.md          # 参考文档
└── docs/               # 开发文档
    ├── DEVELOPMENT.md # 开发指南
    ├── CHANGELOG.md   # 更新日志
    └── CONTRIBUTING.md # 贡献指南

使用方法:
1. 将 skill/ 目录复制到 ~/.claude/skills/creating-standard-skills/
2. 重启 Claude Code
3. 开始使用技能功能

更多信息请参考 docs/ 目录中的文档。
EOF

    log_success "所有内容构建完成: $OUTPUT_DIR"
}

# 执行构建
case "$BUILD_TARGET" in
    "skill")
        build_skill
        ;;
    "docs")
        build_docs
        ;;
    "all")
        build_all
        ;;
esac

log_success "构建完成！"

# 显示构建结果
if [ "$VERBOSE" = true ]; then
    log_info "构建结果:"
    tree "$OUTPUT_DIR" 2>/dev/null || find "$OUTPUT_DIR" -type f | sort
fi