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
