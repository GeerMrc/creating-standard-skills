# 贡献指南

感谢您对 Agent Skills 标准化开发技能项目的关注！我们欢迎所有形式的贡献。

## 🚀 快速开始

### 环境要求
- Git 2.0+
- Bash 4.0+
- 基础的命令行操作能力

### 开发设置
1. Fork 项目仓库
2. 克隆您的 Fork:
   ```bash
   git clone https://github.com/YOUR_USERNAME/creating-standard-skills.git
   cd creating-standard-skills
   ```
3. 添加上游仓库:
   ```bash
   git remote add upstream https://github.com/maric/creating-standard-skills.git
   ```
4. 创建开发分支:
   ```bash
   git checkout -b feature/your-feature-name development
   ```

## 📝 贡献类型

### 1. 技能模板贡献
- 新的技能类型模板
- 模板功能增强
- 模板质量改进

### 2. 文档贡献
- 使用示例
- 最佳实践指导
- 翻译和本地化
- 错误修正

### 3. 工具脚本贡献
- 自动化脚本改进
- 验证机制增强
- 性能优化

### 4. Bug 报告
- 功能问题
- 文档错误
- 兼容性问题

## 🔄 工作流程

### 1. 开发流程
```bash
# 1. 保持本地分支最新
git checkout development
git pull upstream development

# 2. 创建功能分支
git checkout -b feature/your-feature-name

# 3. 开发和测试
# 进行您的开发工作...
./scripts/validate.sh -a .

# 4. 提交更改
git add .
git commit -m "feat: 添加新功能描述"

# 5. 推送到您的 Fork
git push origin feature/your-feature-name

# 6. 创建 Pull Request
# 在 GitHub 上提交 PR 到 development 分支
```

### 2. 提交信息规范
遵循 [Conventional Commits](https://www.conventionalcommits.org/) 规范：

```
<类型>[可选范围]: <描述>

[可选正文]

[可选脚注]
```

**类型说明**:
- `feat`: 新功能
- `fix`: 问题修复
- `docs`: 文档更新
- `style`: 代码格式调整（不影响功能）
- `refactor`: 代码重构（既不是新功能也不是修复）
- `perf`: 性能优化
- `test`: 添加或修改测试
- `chore`: 构建过程或辅助工具的变动

**示例**:
```
feat(templates): 添加机器学习技能模板

添加了适用于机器学习项目的技能模板，包括：
- 数据预处理模板
- 模型训练模板
- 部署流水线模板

Closes #123
```

### 3. Pull Request 流程
1. **标题**: 使用清晰的描述性标题
2. **描述**: 详细说明更改内容和原因
3. **测试**: 说明如何测试您的更改
4. **相关Issue**: 引用相关的Issue编号
5. **检查清单**: 确保满足所有要求

## 🧪 测试要求

### 自动化测试
```bash
# 验证项目规范
./scripts/validate.sh -a .

# 测试技能创建
./scripts/init.sh test-skill -t basic -d "测试技能"

# 验证创建的技能
./scripts/validate.sh test-skill
```

### 手动测试
- 验证新功能在不同场景下的表现
- 确保文档准确性和完整性
- 测试与现有功能的兼容性

## 📋 贡献检查清单

### 提交前检查
- [ ] 代码符合项目风格
- [ ] 通过所有自动化测试
- [ ] 添加必要的文档
- [ ] 更新相关的 CHANGELOG
- [ ] 提交信息符合规范

### 技能模板特别检查
- [ ] 符合 Agent Skills 官方规范
- [ ] YAML 元数据格式正确
- [ ] 描述清晰说明功能和触发条件
- [ ] 包含完整的使用示例
- [ ] 遵循最佳实践原则

## 🏷️ 发布流程

### 版本管理
- 遵循语义化版本规范
- 更新 CHANGELOG.md
- 创建版本标签

### 发布检查
- [ ] 所有测试通过
- [ ] 文档完整更新
- [ ] CHANGELOG 记录完整
- [ ] 向后兼容性确认

## 💡 贡献想法

### 寻求灵感
- 查看 [Issues](https://github.com/maric/creating-standard-skills/issues)
- 检查 [Projects](https://github.com/maric/creating-standard-skills/projects)
- 参考 [官方文档](https://docs.claude.com/en/docs/agents-and-tools/agent-skills)

### 提交建议
- 在 Issue 中描述您的想法
- 提供具体的实现建议
- 说明预期收益

## 🤝 社区准则

### 行为准则
- 尊重所有参与者
- 保持友好和专业
- 专注于最有建设性的讨论
- 倾听不同观点

### 沟通方式
- GitHub Issues: 报告问题和功能请求
- GitHub Discussions: 一般讨论和问答
- Pull Request: 代码审查和技术讨论

## 📞 联系方式

如有问题或建议，请通过以下方式联系：
- 创建 GitHub Issue
- 提交 Pull Request
- 在 GitHub Discussions 中讨论

---

感谢您的贡献！您的参与使这个项目变得更好。

## 📚 相关资源

- [Agent Skills 官方文档](https://docs.claude.com/en/docs/agents-and-tools/agent-skills)
- [Conventional Commits 规范](https://www.conventionalcommits.org/)
- [语义化版本规范](https://semver.org/)
- [GitHub Pull Request 指南](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/proposing-changes-to-your-work-with-pull-requests)