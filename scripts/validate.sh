#!/bin/bash

# Agent Skills 项目验证脚本
# 验证技能项目是否符合官方规范

set -e

# 脚本信息
SCRIPT_VERSION="1.0.0"
SCRIPT_NAME="Agent Skills 验证脚本"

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

用法: $0 [选项] [技能目录路径]

选项:
  -v, --verbose        详细输出模式
  -q, --quiet          静默模式，只显示错误
  -f, --format FORMAT  输出格式 (text|json|yaml)
  -a, --all            检查所有项目（包括可选项目）
  -h, --help           显示此帮助信息

示例:
  $0                                    # 验证当前目录
  $0 my-skill                          # 验证指定技能目录
  $0 -v -a ~/.claude/skills/*           # 详细检查所有技能
  $0 -f json my-skill > validation.json # 输出JSON格式结果

检查项目:
  必需项目:
    ✓ SKILL.md 文件存在和格式
    ✓ YAML 元数据规范
    ✓ 技能名称规范
    ✓ 工具权限配置

  可选项目 (使用 -a 选项检查):
    ✓ 项目结构完整性
    ✓ 文档完整性
    ✓ 脚本权限
    ✓ 最佳实践遵循

EOF
}

# 验证结果统计
results_errors=0
results_warnings=0
results_info=0
results_checks=0

# 输出格式
output_format="text"
verbose_mode=false
quiet_mode=false
check_all=false

# 添加检查结果
add_result() {
    local level="$1"
    local message="$2"
    local details="$3"

    ((results_checks++))
    case "$level" in
        "errors") ((results_errors++)) ;;
        "warnings") ((results_warnings++)) ;;
        "info") ((results_info++)) ;;
    esac

    if [ "$quiet_mode" = true ] && [ "$level" = "info" ]; then
        return
    fi

    case "$output_format" in
        "text")
            case "$level" in
                "errors")
                    log_error "$message"
                    ;;
                "warnings")
                    log_warning "$message"
                    ;;
                "info")
                    log_info "$message"
                    ;;
            esac
            if [ -n "$details" ] && [ "$verbose_mode" = true ]; then
                echo "  $details"
            fi
            ;;
        "json"|"yaml")
            # JSON/YAML 格式将在最后统一输出
            ;;
    esac
}

# 验证 SKILL.md 文件
validate_skill_md() {
    local skill_dir="$1"
    local skill_md="$skill_dir/SKILL.md"

    if [ ! -f "$skill_md" ]; then
        add_result "errors" "缺少必需的 SKILL.md 文件"
        return 1
    fi

    add_result "info" "✓ SKILL.md 文件存在"

    # 检查文件编码
    if command -v file >/dev/null 2>&1; then
        encoding=$(file -b --mime-encoding "$skill_md")
        if [[ "$encoding" == *"utf-8"* ]] || [[ "$encoding" == *"us-ascii"* ]]; then
            add_result "info" "✓ 文件编码正确 ($encoding)"
        else
            add_result "warnings" "文件编码可能有问题: $encoding"
        fi
    fi

    # 检查 YAML 前置元数据
    if command -v python3 >/dev/null 2>&1; then
        local python_script="
import yaml
import sys
import re

def validate_skill_md(file_path):
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()

        # 检查是否有 YAML 前置元数据
        if not content.startswith('---'):
            print('MISSING_YAML')
            return

        # 提取 YAML 内容
        end_index = content.find('---', 3)
        if end_index == -1:
            print('INVALID_YAML')
            return

        yaml_content = content[3:end_index].strip()

        try:
            data = yaml.safe_load(yaml_content)
        except yaml.YAMLError as e:
            print(f'YAML_PARSE_ERROR: {e}')
            return

        # 验证必需字段
        required_fields = ['name', 'description']
        missing_fields = []
        for field in required_fields:
            if field not in data:
                missing_fields.append(field)

        if missing_fields:
            print(f'MISSING_FIELDS: {missing_fields}')

        # 验证字段格式
        if 'name' in data:
            name = data['name']
            if not isinstance(name, str):
                print('INVALID_NAME_TYPE')
            elif len(name) > 64:
                print('NAME_TOO_LONG')
            elif not re.match(r'^[a-z0-9-]+$', name):
                print('INVALID_NAME_FORMAT')
            elif name.startswith('-') or name.endswith('-'):
                print('INVALID_NAME_EDGE')
            elif '--' in name:
                print('INVALID_NAME_DOUBLE_DASH')

        if 'description' in data:
            desc = data['description']
            if not isinstance(desc, str):
                print('INVALID_DESC_TYPE')
            elif len(desc) > 1024:
                print('DESC_TOO_LONG')
            elif len(desc.strip()) == 0:
                print('EMPTY_DESCRIPTION')

        if 'allowed-tools' in data:
            tools = data['allowed-tools']
            if isinstance(tools, str):
                tool_list = [t.strip() for t in tools.split(',')]
            elif isinstance(tools, list):
                tool_list = tools
            else:
                print('INVALID_TOOLS_TYPE')
                return

            valid_tools = ['Read', 'Write', 'Glob', 'Grep', 'Bash', 'WebFetch', 'WebSearch']
            for tool in tool_list:
                if tool not in valid_tools:
                    print(f'INVALID_TOOL: {tool}')

        print('VALID')

    except Exception as e:
        print(f'ERROR: {e}')

if __name__ == '__main__':
    validate_skill_md('$skill_md')
"

        local validation_result
        validation_result=$(python3 -c "$python_script" 2>&1)

        case "$validation_result" in
            "VALID")
                add_result "info" "✓ YAML 格式和内容验证通过"
                ;;
            "MISSING_YAML")
                add_result "errors" "SKILL.md 缺少 YAML 前置元数据"
                ;;
            "INVALID_YAML")
                add_result "errors" "YAML 前置元数据格式无效"
                ;;
            "YAML_PARSE_ERROR:"*)
                add_result "errors" "YAML 解析错误: ${validation_result#YAML_PARSE_ERROR: }"
                ;;
            "MISSING_FIELDS:"*)
                local fields="${validation_result#MISSING_FIELDS: }"
                add_result "errors" "YAML 缺少必需字段: $fields"
                ;;
            "INVALID_NAME_TYPE")
                add_result "errors" "name 字段必须是字符串"
                ;;
            "NAME_TOO_LONG")
                add_result "errors" "name 字段长度超过64字符"
                ;;
            "INVALID_NAME_FORMAT")
                add_result "errors" "name 字段只能包含小写字母、数字和连字符"
                ;;
            "INVALID_NAME_EDGE")
                add_result "errors" "name 字段不能以连字符开头或结尾"
                ;;
            "INVALID_NAME_DOUBLE_DASH")
                add_result "errors" "name 字段不能包含连续连字符"
                ;;
            "INVALID_DESC_TYPE")
                add_result "errors" "description 字段必须是字符串"
                ;;
            "DESC_TOO_LONG")
                add_result "errors" "description 字段长度超过1024字符"
                ;;
            "EMPTY_DESCRIPTION")
                add_result "errors" "description 字段不能为空"
                ;;
            "INVALID_TOOLS_TYPE")
                add_result "errors" "allowed-tools 字段类型无效"
                ;;
            "INVALID_TOOL:"*)
                local tool="${validation_result#INVALID_TOOL: }"
                add_result "errors" "无效的工具: $tool"
                ;;
            "ERROR:"*)
                local error="${validation_result#ERROR: }"
                add_result "errors" "验证过程中出错: $error"
                ;;
        esac
    else
        add_result "warnings" "未安装 python3，跳过详细 YAML 验证"
    fi

    # 检查文件大小
    local file_size
    file_size=$(stat -f%z "$skill_md" 2>/dev/null || stat -c%s "$skill_md" 2>/dev/null || echo "0")
    if [ "$file_size" -gt 1048576 ]; then  # 1MB
        add_result "warnings" "SKILL.md 文件较大 ($(($file_size / 1024))KB)，可能影响加载性能"
    fi
}

# 验证技能目录结构
validate_directory_structure() {
    local skill_dir="$1"
    # 获取绝对路径和真实的目录名
    local abs_path
    abs_path=$(cd "$skill_dir" && pwd)
    local skill_name
    skill_name=$(basename "$abs_path")

    add_result "info" "检查目录结构..."

    # 检查目录名称规范
    if [[ ! "$skill_name" =~ ^[a-z0-9-]+$ ]]; then
        add_result "errors" "技能目录名称包含无效字符"
    else
        add_result "info" "✓ 技能目录名称格式正确"
    fi

    if [ ${#skill_name} -gt 64 ]; then
        add_result "errors" "技能目录名称长度超过64字符"
    else
        add_result "info" "✓ 技能目录名称长度符合要求"
    fi

    if [ "$check_all" = true ]; then
        # 检查可选目录
        local optional_dirs=("scripts" "templates" "examples")
        for dir in "${optional_dirs[@]}"; do
            if [ -d "$skill_dir/$dir" ]; then
                add_result "info" "✓ $dir 目录存在"
            else
                add_result "warnings" "$dir 目录不存在（可选）"
            fi
        done

        # 检查可选文件
        local optional_files=("README.md" "reference.md" "examples.md")
        for file in "${optional_files[@]}"; do
            if [ -f "$skill_dir/$file" ]; then
                add_result "info" "✓ $file 文件存在"
            else
                add_result "warnings" "$file 文件不存在（可选）"
            fi
        done
    fi
}

# 验证脚本文件
validate_scripts() {
    local skill_dir="$1"

    if [ ! -d "$skill_dir/scripts" ]; then
        if [ "$check_all" = true ]; then
            add_result "warnings" "scripts 目录不存在"
        fi
        return
    fi

    add_result "info" "检查脚本文件..."

    local scripts_found=false
    for script in "$skill_dir/scripts"/*.sh "$skill_dir/scripts"/*.py; do
        if [ -f "$script" ]; then
            scripts_found=true
            local script_name=$(basename "$script")

            # 检查执行权限
            if [ -x "$script" ]; then
                add_result "info" "✓ $script_name 具有执行权限"
            else
                add_result "warnings" "$script_name 缺少执行权限"
            fi

            # 检查 shebang
            if [[ "$script_name" == *.sh ]]; then
                local first_line
                first_line=$(head -n1 "$script")
                if [[ "$first_line" == "#!"*bash* ]] || [[ "$first_line" == "#!"*sh* ]]; then
                    add_result "info" "✓ $script_name 包含正确的 shebang"
                else
                    add_result "warnings" "$script_name 缺少 shebang 或格式不正确"
                fi
            fi

            # 检查文件大小
            local file_size
            file_size=$(stat -f%z "$script" 2>/dev/null || stat -c%s "$script" 2>/dev/null || echo "0")
            if [ "$file_size" -gt 104857 ]; then  # 100KB
                add_result "warnings" "$script_name 文件较大 ($(($file_size / 1024))KB)"
            fi
        fi
    done

    if [ "$scripts_found" = false ]; then
        add_result "warnings" "scripts 目录为空"
    fi
}

# 验证文档质量
validate_documentation() {
    local skill_dir="$1"

    if [ "$check_all" != true ]; then
        return
    fi

    add_result "info" "检查文档质量..."

    # 检查 README.md
    if [ -f "$skill_dir/README.md" ]; then
        local readme_size
        readme_size=$(wc -c < "$skill_dir/README.md" 2>/dev/null || echo "0")
        if [ "$readme_size" -lt 100 ]; then
            add_result "warnings" "README.md 内容过短"
        else
            add_result "info" "✓ README.md 内容长度合理"
        fi
    fi

    # 检查参考文档
    if [ -f "$skill_dir/reference.md" ]; then
        add_result "info" "✓ 包含参考文档"
    fi

    # 检查示例文档
    if [ -f "$skill_dir/examples.md" ]; then
        add_result "info" "✓ 包含使用示例"
    fi
}

# 生成报告
generate_report() {
    local skill_dir="$1"

    case "$output_format" in
        "text")
            echo
            echo "=============================="
            if [ "$results_errors" -eq 0 ]; then
                if [ "$results_warnings" -eq 0 ]; then
                    log_success "验证通过！技能项目符合所有规范。"
                else
                    log_warning "验证通过，但有 $results_warnings 个警告。"
                fi
            else
                log_error "验证失败！发现 $results_errors 个错误，$results_warnings 个警告。"
            fi
            echo "总计检查: $results_checks 项"
            ;;
        "json")
            cat << EOF
{
  "skill_directory": "$skill_dir",
  "validation_time": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
  "results": {
    "total_checks": $results_checks,
    "errors": $results_errors,
    "warnings": $results_warnings,
    "info": $results_info
  },
  "status": $([ "$results_errors" -eq 0 ] && echo '"pass"' || echo '"fail"')
}
EOF
            ;;
        "yaml")
            cat << EOF
skill_directory: "$skill_dir"
validation_time: "$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
results:
  total_checks: $results_checks
  errors: $results_errors
  warnings: $results_warnings
  info: $results_info
status: $([ "$results_errors" -eq 0 ] && echo "pass" || echo "fail")
EOF
            ;;
    esac
}

# 验证单个技能项目
validate_skill() {
    local skill_dir="$1"

    if [ ! -d "$skill_dir" ]; then
        log_error "技能目录不存在: $skill_dir"
        return 1
    fi

    # 获取绝对路径和真实的目录名
    local abs_path
    abs_path=$(cd "$skill_dir" && pwd)
    local skill_name
    skill_name=$(basename "$abs_path")

    if [ "$quiet_mode" != true ] || [ "$output_format" = "text" ]; then
        log_info "验证技能项目: $skill_name"
    fi

    # 执行各项验证
    validate_skill_md "$skill_dir"
    validate_directory_structure "$skill_dir"

    if [ "$check_all" = true ]; then
        validate_scripts "$skill_dir"
        validate_documentation "$skill_dir"
    fi

    # 生成报告
    generate_report "$skill_dir"

    # 返回验证结果
    return "$results_errors"
}

# 主函数
main() {
    local skill_dirs=()

    # 解析命令行参数
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                exit 0
                ;;
            -v|--verbose)
                verbose_mode=true
                shift
                ;;
            -q|--quiet)
                quiet_mode=true
                shift
                ;;
            -f|--format)
                output_format="$2"
                if [[ ! "$output_format" =~ ^(text|json|yaml)$ ]]; then
                    log_error "无效的输出格式: $output_format"
                    show_help
                    exit 1
                fi
                shift 2
                ;;
            -a|--all)
                check_all=true
                shift
                ;;
            -*)
                log_error "未知选项: $1"
                show_help
                exit 1
                ;;
            *)
                skill_dirs+=("$1")
                shift
                ;;
        esac
    done

    # 如果没有指定目录，使用当前目录
    if [ ${#skill_dirs[@]} -eq 0 ]; then
        skill_dirs+=(".")
    fi

    # 验证所有指定的目录
    local total_errors=0
    for skill_dir in "${skill_dirs[@]}"; do
        # 处理通配符展开的目录
        if [ -d "$skill_dir" ]; then
            validate_skill "$skill_dir"
            local current_errors=$?
            total_errors=$((total_errors + current_errors))
        else
            log_error "目录不存在: $skill_dir"
            total_errors=$((total_errors + 1))
        fi
    done

    # 返回总体结果
    exit $total_errors
}

# 检查是否直接运行此脚本
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi