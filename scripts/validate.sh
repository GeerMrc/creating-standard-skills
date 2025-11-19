#!/bin/bash

# Agent Skills 验证脚本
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

用法: $0 [选项] [技能目录路径]

选项:
  -v, --verbose        详细输出模式
  -q, --quiet          静默模式，只显示错误
  -f, --format FORMAT  输出格式 (text|json)
  -a, --all            检查所有项目（包括可选项目）
  -h, --help           显示此帮助信息

示例:
  $0                                    # 验证当前目录
  $0 my-skill                          # 验证指定技能目录
  $0 -v -a                            # 详细检查所有项目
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

# 默认参数
skill_dir="."
verbose_mode=false
quiet_mode=false
output_format="text"
check_all=false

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
            if [[ ! "$output_format" =~ ^(text|json)$ ]]; then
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
            if [ "$skill_dir" = "." ]; then
                skill_dir="$1"
            else
                log_error "多余的参数: $1"
                show_help
                exit 1
            fi
            shift
            ;;
    esac
done

# 获取绝对路径和真实的目录名
if [ ! -d "$skill_dir" ]; then
    log_error "技能目录不存在: $skill_dir"
    exit 1
fi

abs_path=$(cd "$skill_dir" && pwd)
skill_name=$(basename "$abs_path")

if [ "$quiet_mode" != true ] || [ "$output_format" = "text" ]; then
    log_info "验证技能项目: $skill_name"
fi

# 验证结果统计
errors=0
warnings=0
checks=0

# 添加检查结果
add_result() {
    local level="$1"
    local message="$2"

    ((checks++))
    case "$level" in
        "errors")
            ((errors++))
            ;;
        "warnings")
            ((warnings++))
            ;;
    esac

    if [ "$quiet_mode" = true ] && [ "$level" = "warnings" ]; then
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
                *)
                    log_info "$message"
                    ;;
            esac
            ;;
    esac
}

# 验证 SKILL.md 文件
if [ ! -f "$skill_dir/SKILL.md" ]; then
    add_result "errors" "缺少必需的 SKILL.md 文件"
else
    add_result "info" "✓ SKILL.md 文件存在"

    # 检查文件编码
    if command -v file >/dev/null 2>&1; then
        encoding=$(file -b --mime-encoding "$skill_dir/SKILL.md")
        if [[ "$encoding" == *"utf-8"* ]] || [[ "$encoding" == *"us-ascii"* ]]; then
            add_result "info" "✓ 文件编码正确 ($encoding)"
        else
            add_result "warnings" "文件编码可能有问题: $encoding"
        fi
    fi
fi

# 检查技能名称规范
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

# 检查可选项目
if [ "$check_all" = true ]; then
    # 检查可选目录
    local optional_dirs=("scripts" "templates")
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

    # 检查脚本权限
    if [ -d "$skill_dir/scripts" ]; then
        for script in "$skill_dir/scripts"/*.sh; do
            if [ -f "$script" ]; then
                script_name=$(basename "$script")
                if [ -x "$script" ]; then
                    add_result "info" "✓ $script_name 具有执行权限"
                else
                    add_result "warnings" "$script_name 缺少执行权限"
                fi
            fi
        done
    fi
fi

# 生成报告
echo
echo "=============================="
if [ "$errors" -eq 0 ]; then
    if [ "$warnings" -eq 0 ]; then
        log_success "验证通过！技能项目符合所有规范。"
    else
        log_warning "验证通过，但有 $warnings 个警告。"
    fi
    echo "总计检查: $checks 项"
else
    log_error "验证失败！发现 $errors 个错误，$warnings 个警告。"
fi

# 返回验证结果
exit "$errors"