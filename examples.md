# Agent Skills 标准化开发技能使用示例

## 基础使用示例

### 示例 1: 创建基础数据处理技能

**用户请求**:
```
请使用 creating-standard-skills 帮我创建一个名为 csv-cleaner 的数据处理技能，功能是清洗CSV文件数据
```

**Claude 响应**:
我将为您创建一个名为 `csv-cleaner` 的数据处理技能。这个技能将帮助您清洗和预处理CSV文件数据。

根据您的需求，我将使用数据处理模板来创建技能项目结构，包含以下核心功能：
- 多格式CSV文件读取
- 数据清洗和预处理
- 缺失值处理
- 重复数据检测和清理
- 数据质量报告生成

项目将包含完整的文档结构、验证脚本和使用示例。您可以使用生成的脚本快速创建和验证技能项目。

### 示例 2: 创建文档生成技能

**用户请求**:
```
我需要一个文档生成技能，能够根据项目信息自动生成技术文档，技能名称是 tech-doc-generator
```

**Claude 响应**:
我将为您创建 `tech-doc-generator` 技能，专门用于自动生成技术文档。

技能功能包括：
- 支持多种文档类型（API文档、用户手册、技术规范）
- 智能内容组织和格式化
- 模板系统支持
- 自动化目录生成
- 图表和代码块集成

使用文档生成模板创建，包含完整的模板系统和示例文件。

## 高级使用示例

### 示例 3: 批量创建技能项目

**用户请求**:
```
请帮我创建以下技能项目：
1. json-converter - JSON格式转换工具
2. log-analyzer - 日志分析工具
3. config-validator - 配置文件验证工具
都使用适合的模板类型
```

**Claude 响应**:
我将为您批量创建这三个技能项目，根据功能选择合适的模板：

1. **json-converter** - 使用数据处理模板
   - 支持多种JSON格式转换
   - 数据验证和格式化
   - 批量处理能力

2. **log-analyzer** - 使用数据处理模板
   - 多种日志格式解析
   - 错误模式识别
   - 统计分析和报告

3. **config-validator** - 使用高级交互模板
   - 多种配置格式支持
   - 交互式验证流程
   - 详细错误报告

每个项目都将包含完整的目录结构、验证脚本和使用文档。

### 示例 4: 技能项目验证和优化

**用户请求**:
```
请验证我现有的 my-data-tool 技能项目是否符合规范，并给出优化建议
```

**Claude 响应**:
我将使用验证脚本来检查您的 `my-data-tool` 技能项目：

**验证检查项目**：
- ✓ SKILL.md 文件存在和格式
- ✓ YAML 元数据规范验证
- ✓ 技能名称规范检查
- ✓ 工具权限配置
- ✓ 目录结构完整性
- ✓ 文档质量评估

**发现的优化点**：
1. 建议添加 examples.md 文件提供使用示例
2. 可以增加数据质量检查功能
3. 建议优化工具权限配置
4. 推荐添加批量处理功能

**具体改进建议**：
- 扩展错误处理机制
- 增加进度指示器
- 优化大文件处理性能
- 添加更多输出格式支持

## 模板使用示例

### 示例 5: 使用脚本工具创建技能

**命令行操作**:
```bash
# 创建数据处理技能
./scripts/init.sh data-analyzer \
  -t data-processing \
  -d "数据分析和可视化工具，支持多种数据格式"

# 创建API集成技能
./scripts/init.sh api-client \
  -t api-integration \
  -d "REST API客户端，支持认证和错误处理" \
  -a Read,Write,Grep,WebFetch

# 验证创建的技能
./scripts/validate.sh -v -a data-analyzer
```

**输出结果**:
```
[INFO] 开始创建技能项目: data-analyzer
[INFO] 技能类型: data-processing
[INFO] 描述: 数据分析和可视化工具，支持多种数据格式
[SUCCESS] 基础项目结构创建完成
[SUCCESS] 技能项目创建完成！

项目位置: /path/to/data-analyzer
下一步操作:
  1. 编辑 data-analyzer/SKILL.md 完善功能描述
  2. 运行 data-analyzer/scripts/validate.sh 验证项目规范
  3. 将项目复制到 ~/.claude/skills/ 目录
  4. 重启 Claude Code 开始使用
```

### 示例 6: 验证和修复项目

**命令行操作**:
```bash
# 验证当前目录
./scripts/validate.sh

# 详细验证特定技能
./scripts/validate.sh -v -a my-skill

# JSON格式输出
./scripts/validate.sh -f json my-skill > validation.json
```

**验证结果示例**:
```
[INFO] 验证技能项目: my-skill
[INFO] ✓ SKILL.md 文件存在
[INFO] ✓ 文件编码正确 (utf-8)
[SUCCESS] ✓ YAML 格式和内容验证通过
[INFO] ✓ 技能名称格式正确
[INFO] ✓ scripts 目录存在
[WARNING] templates 目录不存在（可选）
[SUCCESS] ✓ init.sh 具有执行权限
[INFO] ✓ 检查文档质量...

==============================
[SUCCESS] 验证通过！技能项目符合所有规范。
总计检查: 15 项
```

## 最佳实践示例

### 示例 7: 渐进式功能开发

**场景**: 从简单功能开始，逐步添加复杂特性

**阶段 1: 基础功能**
```yaml
---
name: simple-converter
description: 简单的文件格式转换工具
allowed-tools: Read,Write,Glob
---

# 文件转换工具

## 基础功能
- 支持JSON到CSV转换
- 基本的错误处理
```

**阶段 2: 扩展功能**
```yaml
---
name: data-converter
description: 支持多种格式的数据转换工具，包含数据清洗和验证功能
allowed-tools: Read,Write,Glob,Grep,Bash
---

# 数据转换工具

## 核心功能
- 📊 多格式数据读取和转换
- 🔧 数据清洗和预处理
- ✅ 数据验证和质量检查
```

### 示例 8: 错误处理和恢复

**实现健壮的错误处理**:

```markdown
## 错误处理机制

### 自动重试策略
- 指数退避重试（最多3次）
- 可重试错误智能识别
- 详细的错误日志记录

### 错误分类处理
- **输入错误**: 提供具体的修正建议
- **权限错误**: 指导权限设置方法
- **格式错误**: 展示正确的格式示例
- **网络错误**: 自动重试和降级处理

### 用户友好的错误消息
```
[ERROR] 无法读取文件 "data.csv"
[原因] 文件权限不足
[建议] 运行: chmod 644 data.csv
[帮助] 查看文档: reference.md#权限设置
```

## 集成使用示例

### 示例 9: 技能链组合使用

**场景**: 多个技能协同完成复杂任务

```bash
# 步骤 1: 使用数据获取技能获取数据
use "data-fetcher" to download weather data

# 步骤 2: 使用数据处理技能清洗数据
use "data-cleaner" to process the weather data

# 步骤 3: 使用文档生成技能创建报告
use "report-generator" to create weather analysis report
```

### 示例 10: CI/CD 集成

**自动化验证流程**:

```yaml
# .github/workflows/skill-validation.yml
name: Skill Validation

on: [push, pull_request]

jobs:
  validate:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v2

    - name: Validate Skills
      run: |
        for skill in ~/.claude/skills/*/; do
          if [ -f "$skill/scripts/validate.sh" ]; then
            "$skill/scripts/validate.sh" -f json > validation.json
            # 检查验证结果
            if ! grep -q '"status": "pass"' validation.json; then
              echo "Skill validation failed for $skill"
              cat validation.json
              exit 1
            fi
          fi
        done
```

## 故障排除示例

### 示例 11: 常见问题解决

**问题 1: 技能不被发现**
```bash
# 检查技能目录结构
tree ~/.claude/skills/my-skill/

# 验证技能配置
cd ~/.claude/skills/my-skill/
./scripts/validate.sh -v
```

**问题 2: YAML 格式错误**
```yaml
# ❌ 错误格式
---
name:My Skill
description: Invalid YAML format
---

# ✅ 正确格式
---
name: my-skill
description: 有效的YAML格式描述
---
```

**问题 3: 权限配置问题**
```bash
# 修复脚本权限
chmod +x scripts/*.sh

# 验证修复结果
./scripts/validate.sh -a
```

这些示例展示了如何有效使用 `creating-standard-skills` 技能来创建、验证和优化 Agent Skills 项目。通过遵循最佳实践和使用提供的工具，您可以快速创建符合官方规范的高质量技能项目。