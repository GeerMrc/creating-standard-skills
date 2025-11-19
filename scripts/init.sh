#!/bin/bash

# Agent Skills 项目初始化脚本
# 用于快速创建符合官方规范的技能项目结构

set -e

# 脚本信息
SCRIPT_VERSION="1.0.0"
SCRIPT_NAME="Agent Skills 初始化脚本"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 日志函数
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# 显示帮助信息
show_help() {
    cat << EOF
${SCRIPT_NAME} v${SCRIPT_VERSION}

用法: $0 [选项] <技能名称> [技能描述]

选项:
  -t, --type TYPE        技能类型 (basic|data-processing|document-generation|api-integration|advanced)
  -d, --description DESC 技能描述 (必需)
  -a, --tools TOOLS      允许的工具列表，用逗号分隔 (默认: Read,Write,Glob,Grep)
  -f, --force            强制覆盖已存在的目录
  -h, --help             显示此帮助信息

示例:
  $0 my-data-tool -t data-processing -d "数据处理和分析工具"
  $0 report-generator -t document-generation -d "自动生成各类报告"

技能类型说明:
  basic              - 基础模板，适用于简单工具类技能
  data-processing    - 数据处理模板，适用于数据转换和分析类技能
  document-generation - 文档生成模板，适用于报告和文档创建类技能
  api-integration    - API集成模板，适用于外部服务集成类技能
  advanced           - 高级交互模板，适用于复杂的多步骤操作技能

EOF
}

# 默认参数
skill_type="basic"
description=""
tools="Read,Write,Glob,Grep"
force=false

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        -t|--type)
            skill_type="$2"
            shift 2
            ;;
        -d|--description)
            description="$2"
            shift 2
            ;;
        -a|--tools)
            tools="$2"
            shift 2
            ;;
        -f|--force)
            force=true
            shift
            ;;
        -*)
            log_error "未知选项: $1"
            show_help
            exit 1
            ;;
        *)
            if [ -z "$skill_name" ]; then
                skill_name="$1"
            else
                log_error "多余的参数: $1"
                show_help
                exit 1
            fi
            shift
            ;;
    esac
done

# 检查必需参数
if [ -z "$skill_name" ]; then
    log_error "请提供技能名称"
    show_help
    exit 1
fi

if [ -z "$description" ]; then
    log_error "请提供技能描述"
    show_help
    exit 1
fi

# 验证技能名称
if [[ ! "$skill_name" =~ ^[a-z0-9-]+$ ]]; then
    log_error "技能名称只能包含小写字母、数字和连字符"
    exit 1
fi

if [ ${#skill_name} -gt 64 ]; then
    log_error "技能名称长度不能超过64个字符"
    exit 1
fi

# 检查目录是否已存在
if [ -d "$skill_name" ] && [ "$force" != true ]; then
    log_error "目录 '$skill_name' 已存在。使用 -f 选项强制覆盖。"
    exit 1
fi

if [ "$force" = true ] && [ -d "$skill_name" ]; then
    log_warning "删除已存在的目录: $skill_name"
    find "$skill_name" -delete
fi

# 开始创建
log_info "开始创建技能项目: $skill_name"
log_info "技能类型: $skill_type"
log_info "描述: $description"
log_info "工具权限: $tools"

# 创建项目结构
log_info "创建基础项目结构..."
mkdir -p "$skill_name"
mkdir -p "$skill_name/scripts"
mkdir -p "$skill_name/templates"

# 生成 YAML 前置元数据
yaml_metadata=$(cat << EOF
---
name: $skill_name
description: $description
allowed-tools: $tools
---
EOF
)

# 生成技能内容
case "$skill_type" in
    "basic")
        cat > "$skill_name/SKILL.md" << EOF
$yaml_metadata

# $skill_name

## 功能概述
$description

## 快速开始
请告诉我您想要创建的技能类型和具体需求。

## 使用方法

### 基本功能
- 功能描述和示例

### 高级功能
- 进阶使用方法

## 注意事项
- 使用限制和注意事项
- 依赖要求
- 常见问题解决

## 相关文档
- [详细参考](reference.md)
- [使用示例](examples.md)
EOF
        ;;
    *)
        log_error "未知的技能类型: $skill_type"
        exit 1
        ;;
esac

# 创建附加文件
log_info "创建附加文件..."

cat > "$skill_name/README.md" << EOF
# $skill_name

## 安装和使用

1. 将此技能目录放置在 \`.claude/skills/\` 下
2. 重启 Claude Code
3. 开始使用技能功能

## 文件结构

\`\`\`
$skill_name/
├── SKILL.md              # 核心技能文件
├── README.md             # 项目说明文档
├── reference.md          # 详细参考文档 (可选)
├── examples.md           # 使用示例 (可选)
├── templates/            # 模板文件 (可选)
└── scripts/              # 辅助脚本 (可选)
\`\`\`

此项目基于 [Agent Skills 标准化开发技能](https://github.com/maric/creating-standard-skills) 创建。
EOF

# 创建参考文档模板
cat > "$skill_name/reference.md" << EOF
# $skill_name 参考文档

## 技术详情

### 工具权限说明
此技能使用以下工具：
- \`Read\`: 读取文件内容
- \`Write\`: 创建和修改文件
- \`Glob\`: 文件模式匹配
- \`Grep\`: 文本搜索

## 配置选项
[说明可配置的选项和参数]

## 故障排除
[常见问题和解决方案]
EOF

# 创建示例文档模板
cat > "$skill_name/examples.md" << EOF
# $skill_name 使用示例

## 基础示例

### 示例 1: 基本功能
\`\`\`
用户: 请使用 $skill_name 处理这个文件
Claude: 我将使用 $skill_name 来处理您的文件...
\`\`\`

## 高级示例

### 示例 2: 复杂场景
\`\`\`
用户: 请使用 $skill_name 完成复杂任务
Claude: 我将按以下步骤执行...
\`\`\`

## 最佳实践
- 使用建议
- 性能优化提示
- 常见错误避免
EOF

# 创建验证脚本
cat > "$skill_name/scripts/validate.sh" << 'EOF'
#!/bin/bash

# Agent Skills 验证脚本
# 验证技能项目是否符合官方规范

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# 获取技能目录
skill_dir="$(dirname "$0")/.."

echo "验证技能项目: $(basename "$skill_dir")"
echo "=============================="

# 检查必需文件
if [ ! -f "$skill_dir/SKILL.md" ]; then
    log_error "缺少必需的 SKILL.md 文件"
    exit 1
else
    log_info "✓ SKILL.md 文件存在"
fi

# 检查目录名称
skill_name=$(basename "$skill_dir")
if [[ "$skill_name" =~ ^[a-z0-9-]+$ ]] && [ ${#skill_name} -le 64 ]; then
    log_info "✓ 技能名称格式正确"
else
    log_error "技能名称格式不正确"
    exit 1
fi

echo "=============================="
log_info "验证通过！技能项目符合基本规范。"
EOF

chmod +x "$skill_name/scripts/validate.sh"

# 创建模板说明
cat > "$skill_name/templates/README.md" << EOF
# 模板文件说明

此目录包含技能使用的模板文件。

## 模板列表
- \`basic.md\`: 基础模板
- \`advanced.md\`: 高级模板

## 使用方法
[说明如何使用这些模板]
EOF

log_success "技能项目创建完成！"
echo
log_info "项目位置: $(pwd)/$skill_name"
log_info "下一步操作:"
echo "  1. 编辑 $skill_name/SKILL.md 完善功能描述"
echo "  2. 运行 $skill_name/scripts/validate.sh 验证项目规范"
echo "  3. 将项目复制到 ~/.claude/skills/ 目录"
echo "  4. 重启 Claude Code 开始使用"