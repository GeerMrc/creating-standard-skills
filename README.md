# Agent Skills 标准化开发技能

## 项目概述

`creating-standard-skills` 是一个专门用于快速创建符合官方 Agent Skills 标准的技能项目的核心技能。

## 核心功能

- 🚀 **一键生成标准化技能项目结构**
- 📋 **提供符合官方规范的 SKILL.md 模板**
- 🔍 **内建规范验证和质量检查机制**
- 📚 **集成官方最佳实践和开发指南**
- ⚡ **支持多种技能类型的专门化模板**

## 项目结构

```
creating-standard-skills/
├── SKILL.md              # 核心技能指令文件
├── README.md             # 项目说明文档
├── BEST_PRACTICES.md     # 最佳实践指南
├── CHECKLIST.md          # 开发检查清单
├── TEMPLATES.md          # 模板使用指南
├── scripts/              # 自动化脚本
│   ├── init.sh          # 项目初始化脚本
│   └── validate.sh      # 项目验证脚本
├── templates/            # 模板文件目录
└── examples/             # 示例文件目录
```

## 快速开始

### 安装技能

1. 将此技能目录复制到 `~/.claude/skills/`：
```bash
cp -r creating-standard-skills ~/.claude/skills/
```

2. 重启 Claude Code

### 创建新技能

在 Claude Code 中使用：
```
请使用 creating-standard-skills 帮我创建一个名为 data-analyzer 的数据处理技能
```

### 使用脚本工具

```bash
# 初始化新技能项目
./scripts/init.sh my-skill -t data-processing -d "数据分析工具"

# 验证技能项目
./scripts/validate.sh -v -a
```

## 支持的技能类型

- **基础模板** (`basic`) - 简单工具类技能
- **数据处理模板** (`data-processing`) - 数据转换和分析类技能
- **文档生成模板** (`document-generation`) - 报告和文档创建类技能
- **API集成模板** (`api-integration`) - 外部服务集成类技能
- **高级交互模板** (`advanced`) - 复杂的多步骤操作技能

## 验证和使用

### 验证技能项目
```bash
# 基础验证
./scripts/validate.sh

# 详细验证
./scripts/validate.sh -v -a

# JSON格式输出
./scripts/validate.sh -f json
```

### 质量检查清单

使用 [CHECKLIST.md](CHECKLIST.md) 确保技能项目符合所有规范：

- ✅ 基础结构检查
- ✅ YAML 元数据验证
- ✅ 内容质量审查
- ✅ 功能测试验证
- ✅ 兼容性检查
- ✅ 文档完整性

## 开发指南

### 最佳实践

参考 [BEST_PRACTICES.md](BEST_PRACTICES.md) 了解：
- 核心开发原则
- 渐进式披露架构
- 评估驱动开发
- 代码执行环境最佳实践
- 反模式避免

### 模板系统

参考 [TEMPLATES.md](TEMPLATES.md) 了解：
- 不同类型技能的模板结构
- 模板定制方法
- 最佳实践集成

## 技术特性

### 自动化工具

- **项目初始化**：自动生成符合规范的技能项目结构
- **规范验证**：全面的 YAML、结构和质量检查
- **模板生成**：基于类型的专门化模板生成
- **质量保证**：内建的验证和检查机制

### 标准化集成

- **官方规范**：完全符合 Agent Skills 官方开发标准
- **最佳实践**：集成官方推荐的开发模式和架构
- **质量控制**：内建验证机制确保项目质量
- **兼容性**：支持多模型和多环境兼容

## 贡献和反馈

此技能基于官方 Agent Skills 文档和最佳实践创建。如果您发现问题或有改进建议，请：

1. 验证问题：使用 `./scripts/validate.sh` 检查
2. 查阅文档：参考相关指南和最佳实践
3. 提交反馈：通过适当渠道报告问题

## 相关资源

- [Agent Skills 官方文档](https://docs.claude.com/en/docs/agents-and-tools/agent-skills)
- [Agent Skills 快速入门](https://docs.claude.com/en/docs/agents-and-tools/agent-skills/quickstart)
- [Agent Skills 最佳实践](https://docs.claude.com/en/docs/agents-and-tools/agent-skills/best-practices)

## 版本信息

- **当前版本**: 1.0.0
- **基于规范**: Agent Skills 官方标准 (2025年)
- **兼容性**: Claude Code CLI
- **维护状态**: 活跃维护

---

让 Agent Skills 开发更简单、更标准、更高效！