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
NC='\033[0m' # No Color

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

用法: $0 [选项] <技能名称> [技能描述]

选项:
  -t, --type TYPE        技能类型 (basic|data-processing|document-generation|api-integration|advanced)
  -d, --description DESC 技能描述 (必需)
  -a, --tools TOOLS      允许的工具列表，用逗号分隔 (默认: Read,Write,Glob,Grep)
  -f, --force            强制覆盖已存在的目录
  -h, --help             显示此帮助信息

示例:
  $0 my-data-tool -t data-processing -d "数据处理和分析工具"
  $0 report-generator -t document-generation -d "自动生成各类报告" -a Read,Write,Grep,Bash

技能类型说明:
  basic              - 基础模板，适用于简单工具类技能
  data-processing    - 数据处理模板，适用于数据转换和分析类技能
  document-generation - 文档生成模板，适用于报告和文档创建类技能
  api-integration    - API集成模板，适用于外部服务集成类技能
  advanced           - 高级交互模板，适用于复杂的多步骤操作技能

EOF
}

# 验证技能名称
validate_skill_name() {
    local name="$1"

    # 检查长度
    if [ ${#name} -gt 64 ]; then
        log_error "技能名称长度不能超过64个字符"
        return 1
    fi

    # 检查格式 (只允许小写字母、数字和连字符)
    if [[ ! "$name" =~ ^[a-z0-9-]+$ ]]; then
        log_error "技能名称只能包含小写字母、数字和连字符"
        return 1
    fi

    # 检查是否以连字符开头或结尾
    if [[ "$name" =~ ^-|-$ ]]; then
        log_error "技能名称不能以连字符开头或结尾"
        return 1
    fi

    # 检查是否有连续连字符
    if [[ "$name" =~ -- ]]; then
        log_error "技能名称不能包含连续的连字符"
        return 1
    fi

    return 0
}

# 验证技能描述
validate_description() {
    local desc="$1"

    # 检查长度
    if [ ${#desc} -gt 1024 ]; then
        log_error "技能描述长度不能超过1024个字符"
        return 1
    fi

    # 检查是否为空
    if [ -z "$desc" ]; then
        log_error "技能描述不能为空"
        return 1
    fi

    return 0
}

# 验证工具列表
validate_tools() {
    local tools="$1"
    local valid_tools="Read,Write,Glob,Grep,Bash,WebFetch,WebSearch"

    IFS=',' read -ra tool_array <<< "$tools"
    for tool in "${tool_array[@]}"; do
        tool=$(echo "$tool" | xargs) # 去除空格
        if [[ ! ",$valid_tools," == *",$tool,"* ]]; then
            log_error "无效的工具: $tool"
            log_error "有效的工具包括: $valid_tools"
            return 1
        fi
    done

    return 0
}

# 创建基础项目结构
create_basic_structure() {
    local skill_name="$1"
    local skill_dir="$skill_name"

    log_info "创建基础项目结构..."

    # 创建主目录
    mkdir -p "$skill_dir"
    mkdir -p "$skill_dir/scripts"
    mkdir -p "$skill_dir/templates"

    log_success "基础项目结构创建完成"
}

# 生成 YAML 前置元数据
generate_yaml_metadata() {
    local skill_name="$1"
    local description="$2"
    local tools="$3"

    cat << EOF
---
name: $skill_name
description: $description
allowed-tools: $tools
---
EOF
}

# 根据类型生成 SKILL.md 内容
generate_skill_content() {
    local skill_type="$1"
    local skill_name="$2"
    local description="$3"
    local yaml_metadata="$4"

    case "$skill_type" in
        "basic")
            generate_basic_skill_content "$skill_name" "$description" "$yaml_metadata"
            ;;
        "data-processing")
            generate_data_processing_skill_content "$skill_name" "$description" "$yaml_metadata"
            ;;
        "document-generation")
            generate_document_generation_skill_content "$skill_name" "$description" "$yaml_metadata"
            ;;
        "api-integration")
            generate_api_integration_skill_content "$skill_name" "$description" "$yaml_metadata"
            ;;
        "advanced")
            generate_advanced_skill_content "$skill_name" "$description" "$yaml_metadata"
            ;;
        *)
            log_error "未知的技能类型: $skill_type"
            return 1
            ;;
    esac
}

# 生成基础技能内容
generate_basic_skill_content() {
    local skill_name="$1"
    local description="$2"
    local yaml_metadata="$3"

    cat << EOF > "$skill_name/SKILL.md"
$yaml_metadata

# $skill_name

## 功能概述
$description

## 快速开始
\`\`\`
# 基本使用示例
请使用 $skill_name 帮我 [具体任务]
\`\`\`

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
}

# 生成数据处理技能内容
generate_data_processing_skill_content() {
    local skill_name="$1"
    local description="$2"
    local yaml_metadata="$3"

    cat << EOF > "$skill_name/SKILL.md"
$yaml_metadata

# $skill_name

## 核心功能
- 📊 多格式数据读取和处理
- 🔧 数据清洗和预处理
- 📈 数据统计和分析
- ✅ 数据质量检查

## 支持的数据格式
- CSV文件 (.csv, .tsv)
- JSON文件 (.json, .jsonl)
- Excel文件 (.xlsx, .xls)
- XML文件 (.xml)

## 使用方法

### 数据清洗
\`\`\`
请帮我清洗这个数据文件：[文件路径]
需要处理的问题：[具体问题描述]
\`\`\`

### 数据分析
\`\`\`
请分析这个数据集：[文件路径]
重点关注：[分析维度]
\`\`\`

## 数据质量检查
- 缺失值检测
- 重复数据识别
- 异常值检测
- 数据类型一致性

## 相关文档
- [详细参考](reference.md)
- [使用示例](examples.md)
- [模板说明](templates/README.md)
EOF
}

# 生成文档生成技能内容
generate_document_generation_skill_content() {
    local skill_name="$1"
    local description="$2"
    local yaml_metadata="$3"

    cat << EOF > "$skill_name/SKILL.md"
$yaml_metadata

# $skill_name

## 支持的文档类型
- 📋 业务文档 (项目报告、会议纪要)
- 📚 技术文档 (API文档、用户手册)
- 📊 数据报告 (统计分析、可视化报告)

## 文档模板

### 项目报告模板
\`\`\`
请生成项目报告：
项目名称：[项目名称]
报告周期：[开始日期] 到 [结束日期]
包含内容：[进度、成果、问题、计划]
\`\`\`

### 技术文档模板
\`\`\`
请生成技术文档：
文档类型：[API文档/用户手册/技术规范]
技术栈：[相关技术信息]
目标读者：[开发者/用户/管理员]
\`\`\`

## 自动化功能
- 智能内容生成
- 格式化处理
- 图表集成

## 相关文档
- [详细参考](reference.md)
- [使用示例](examples.md)
- [模板说明](templates/README.md)
EOF
}

# 生成API集成技能内容
generate_api_integration_skill_content() {
    local skill_name="$1"
    local description="$2"
    local yaml_metadata="$3"

    cat << EOF > "$skill_name/SKILL.md"
$yaml_metadata

# $skill_name

## 支持的 API 类型
- 🔌 REST API
- 📊 GraphQL
- 🔐 认证机制 (API Key, OAuth 2.0)

## 使用方法

### 基本 API 调用
\`\`\`
请调用这个API：
端点：[API URL]
方法：[GET/POST/PUT/DELETE]
参数：[请求参数]
认证：[认证信息]
\`\`\`

### 数据获取和处理
\`\`\`
请从API获取数据并处理：
API地址：[API URL]
数据处理：[处理要求]
输出格式：[期望格式]
\`\`\`

## 错误处理机制
- 自动重试策略
- 指数退避重试
- 错误分类处理

## 性能优化
- 请求合并和批处理
- 缓存机制
- 连接池管理

## 相关文档
- [详细参考](reference.md)
- [使用示例](examples.md)
- [API配置](templates/api-config.md)
EOF
}

# 生成高级交互技能内容
generate_advanced_skill_content() {
    local skill_name="$1"
    local description="$2"
    local yaml_metadata="$3"

    cat << EOF > "$skill_name/SKILL.md"
$yaml_metadata

# $skill_name

## 核心特性
- 🔄 多步骤工作流支持
- 💬 用户交互和确认
- 🔧 状态管理和恢复
- 🚀 批处理和自动化

## 使用模式

### 引导式工作流
\`\`\`
请帮我完成 [复杂任务名称]
我将引导您完成整个流程：
1. [步骤1描述]
2. [步骤2描述]
3. [步骤3描述]
\`\`\`

### 自定义流程
\`\`\`
我需要执行自定义流程：
流程描述：[流程概述]
步骤定义：[详细步骤]
条件判断：[分支条件]
\`\`\`

## 状态管理
- 工作流状态跟踪
- 中断和恢复支持
- 数据持久化存储

## 错误处理和恢复
- 自动重试机制
- 降级执行方案
- 用户介入处理

## 相关文档
- [详细参考](reference.md)
- [使用示例](examples.md)
- [工作流模板](templates/workflows.md)
EOF
}

# 创建附加文件
create_additional_files() {
    local skill_name="$1"
    local skill_dir="$skill_name"

    log_info "创建附加文件..."

    # 创建 README.md
    cat << EOF > "$skill_dir/README.md"
# $skill_name

## 安装和使用

1. 将此技能目录放置在 \`.claude/skills/\` 下
2. 重启 Claude Code
3. 开始使用技能功能

## 文件结构

\`\`\`
$skill_name/
├── SKILL.md              # 核心技能文件
├── README.md             # 项目说明
├── reference.md          # 详细参考文档 (可选)
├── examples.md           # 使用示例 (可选)
├── templates/            # 模板文件 (可选)
└── scripts/              # 辅助脚本 (可选)
\`\`\`

## 开发说明

本项目使用 [creating-standard-skills](https://github.com/anthropics/claude-code-skills) 创建。

要了解更多信息，请参考 [Agent Skills 官方文档](https://docs.claude.com/en/docs/agents-and-tools/agent-skills)。
EOF

    # 创建 reference.md 模板
    cat << EOF > "$skill_dir/reference.md"
# $skill_name 参考文档

## 技术详情

### 工具权限说明
此技能使用以下工具：
- \`Read\`: 读取文件内容
- \`Write\`: 创建和修改文件
- \`Glob\`: 文件模式匹配
- \`Grep\`: 文本搜索

### 实现原理
[详细说明技能的实现原理和技术细节]

## API 参考

### 核心函数
\`\`\`
# 函数说明
function_name(parameters) {
    // 函数实现
}
\`\`\`

## 配置选项
[说明可配置的选项和参数]

## 故障排除
[常见问题和解决方案]
EOF

    # 创建 examples.md 模板
    cat << EOF > "$skill_dir/examples.md"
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

    # 创建 templates/README.md
    cat << EOF > "$skill_dir/templates/README.md"
# 模板文件说明

此目录包含技能使用的模板文件。

## 模板列表
- \`basic.md\`: 基础模板
- \`advanced.md\`: 高级模板

## 使用方法
[说明如何使用这些模板]
EOF

    log_success "附加文件创建完成"
}

# 创建验证脚本
create_validation_script() {
    local skill_name="$1"
    local skill_dir="$skill_name"

    cat << 'EOF' > "$skill_dir/scripts/validate.sh"
#!/bin/bash

# Agent Skills 验证脚本
# 验证技能项目是否符合官方规范

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(dirname "$SCRIPT_DIR")"
SKILL_NAME="$(basename "$SKILL_DIR")"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# 验证结果
errors=0
warnings=0

echo "验证技能项目: $SKILL_NAME"
echo "=============================="

# 检查必需文件
echo "检查必需文件..."

if [ ! -f "$SKILL_DIR/SKILL.md" ]; then
    log_error "缺少必需的 SKILL.md 文件"
    ((errors++))
else
    log_info "✓ SKILL.md 文件存在"

    # 验证 YAML 格式
    if command -v python3 >/dev/null 2>&1; then
        if python3 -c "
import yaml
import sys
try:
    with open('$SKILL_DIR/SKILL.md', 'r', encoding='utf-8') as f:
        content = f.read()
        # 提取 YAML 前置元数据
        if content.startswith('---'):
            end_index = content.find('---', 3)
            if end_index != -1:
                yaml_content = content[3:end_index].strip()
                yaml.safe_load(yaml_content)
                print('YAML 格式正确')
            else:
                print('未找到 YAML 结束标记', file=sys.stderr)
                sys.exit(1)
        else:
            print('未找到 YAML 前置元数据', file=sys.stderr)
            sys.exit(1)
except Exception as e:
    print(f'YAML 解析错误: {e}', file=sys.stderr)
    sys.exit(1)
" 2>/dev/null; then
            log_info "✓ YAML 格式正确"
        else
            log_error "YAML 格式错误"
            ((errors++))
        fi
    else
        log_warning "未安装 python3，跳过 YAML 格式验证"
        ((warnings++))
    fi
fi

# 检查技能名称规范
echo "检查技能名称规范..."
if [[ ! "$SKILL_NAME" =~ ^[a-z0-9-]+$ ]]; then
    log_error "技能名称包含无效字符"
    ((errors++))
else
    log_info "✓ 技能名称格式正确"
fi

if [ ${#SKILL_NAME} -gt 64 ]; then
    log_error "技能名称长度超过64字符"
    ((errors++))
else
    log_info "✓ 技能名称长度符合要求"
fi

# 检查目录结构
echo "检查目录结构..."
if [ -d "$SKILL_DIR/scripts" ]; then
    log_info "✓ scripts 目录存在"
else
    log_warning "scripts 目录不存在（可选）"
    ((warnings++))
fi

if [ -d "$SKILL_DIR/templates" ]; then
    log_info "✓ templates 目录存在"
else
    log_warning "templates 目录不存在（可选）"
    ((warnings++))
fi

# 检查脚本权限
if [ -d "$SKILL_DIR/scripts" ]; then
    for script in "$SKILL_DIR/scripts"/*.sh; do
        if [ -f "$script" ]; then
            if [ -x "$script" ]; then
                log_info "✓ $(basename "$script") 具有执行权限"
            else
                log_warning "$(basename "$script") 缺少执行权限"
                ((warnings++))
            fi
        fi
    done
fi

# 总结
echo "=============================="
if [ $errors -eq 0 ]; then
    if [ $warnings -eq 0 ]; then
        log_info "验证通过！技能项目符合所有规范。"
    else
        log_warning "验证通过，但有 $warnings 个警告。"
    fi
    exit 0
else
    log_error "验证失败！发现 $errors 个错误，$warnings 个警告。"
    exit 1
fi
EOF

    chmod +x "$skill_dir/scripts/validate.sh"
    log_success "验证脚本创建完成"
}

# 主函数
main() {
    local skill_name=""
    local skill_type="basic"
    local description=""
    local tools="Read,Write,Glob,Grep"
    local force=false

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

    # 验证参数
    if ! validate_skill_name "$skill_name"; then
        exit 1
    fi

    if ! validate_description "$description"; then
        exit 1
    fi

    if ! validate_tools "$tools"; then
        exit 1
    fi

    # 检查目录是否已存在
    if [ -d "$skill_name" ] && [ "$force" != true ]; then
        log_error "目录 '$skill_name' 已存在。使用 -f 选项强制覆盖。"
        exit 1
    fi

    if [ "$force" = true ] && [ -d "$skill_name" ]; then
        log_warning "删除已存在的目录: $skill_name"
        rm -rf "$skill_name"
    fi

    # 开始创建
    log_info "开始创建技能项目: $skill_name"
    log_info "技能类型: $skill_type"
    log_info "描述: $description"
    log_info "工具权限: $tools"

    # 创建项目结构
    create_basic_structure "$skill_name"

    # 生成 YAML 元数据
    yaml_metadata=$(generate_yaml_metadata "$skill_name" "$description" "$tools")

    # 生成技能内容
    generate_skill_content "$skill_type" "$skill_name" "$description" "$yaml_metadata"

    # 创建附加文件
    create_additional_files "$skill_name"

    # 创建验证脚本
    create_validation_script "$skill_name"

    log_success "技能项目创建完成！"
    echo
    log_info "项目位置: $(pwd)/$skill_name"
    log_info "下一步操作:"
    echo "  1. 编辑 $skill_name/SKILL.md 完善功能描述"
    echo "  2. 运行 $skill_name/scripts/validate.sh 验证项目规范"
    echo "  3. 将项目复制到 ~/.claude/skills/ 目录"
    echo "  4. 重启 Claude Code 开始使用"
}

# 检查是否直接运行此脚本
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi