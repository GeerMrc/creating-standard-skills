# Agent Skills 标准化开发技能

## 技能概述

这是一个专门用于快速创建符合官方 Agent Skills 标准的技能项目的核心技能。

## 核心功能

- 🚀 一键生成标准化技能项目结构
- 📋 提供符合官方规范的 SKILL.md 模板
- 🔍 内建规范验证和质量检查机制
- 📚 集成官方最佳实践和开发指南
- ⚡ 支持多种技能类型的专门化模板

## 安装使用

### 安装技能
1. 将整个 `creating-standard-skills` 目录复制到您的 Claude Code 技能目录：
```bash
cp -r creating-standard-skills ~/.claude/skills/
```

2. 重启 Claude Code

### 使用技能

在 Claude Code 中直接使用：

**创建新技能**：
```
请使用 creating-standard-skills 帮我创建一个名为 my-data-tool 的数据处理技能
```

**获取技能模板**：
```
我需要一个文档生成类型的技能模板
```

**验证技能项目**：
```
请验证我的技能项目是否符合官方标准
```

## 支持的技能类型

- 📊 数据处理类 (API集成、数据转换、格式化工具)
- 📝 文档生成类 (报告生成、文档转换、模板填充)
- 🛠️ 文件操作类 (批处理、文件转换、资源管理)
- 🔧 开发工具类 (代码生成、测试辅助、部署工具)

## 相关文档

- [Agent Skills 最佳实践](BEST_PRACTICES.md)
- [开发检查清单](CHECKLIST.md)
- [模板使用说明](TEMPLATES.md)
- [使用示例](examples.md)
- [技术参考](reference.md)

## 常见问题

**Q: 如何选择合适的技能名称？**
A: 使用小写字母、数字和连字符，最大64字符，名称应该清晰反映技能功能。

**Q: 技能不生效怎么办？**
A: 检查技能文件位置、YAML 格式、工具权限配置。

---

**让 Agent Skills 开发更简单、更标准、更高效！**