# 分支保护策略

## 🛡️ 主分支 (main) 保护规则

### 保护设置
- **阻止强制推送**: ✅ 启用
- **要求Pull Request审查**: ✅ 启用
- **要求状态检查通过**: ✅ 启用
- **限制推送权限**: ✅ 仅维护者

### 审查要求
- **所需审查人数**: 1
- **审查权限**: 维护者
- ** dismiss stale PR approvals**: ✅ 启用
- **要求新提交的审查**: ✅ 启用

### 状态检查
- **必需的检查**:
  - `validate` (项目规范验证)
  - `test` (功能测试)
  - `build` (构建检查)
  - `security` (安全检查)

- **可选检查**:
  - `docs` (文档检查)

### 合并策略
- **合并方法**: Squash and merge
- **允许合并**: 仅当所有检查通过
- **分支更新**: 自动更新

## 🚀 开发分支 (development) 保护规则

### 保护设置
- **阻止强制推送**: ❌ 禁用（允许开发灵活操作）
- **要求Pull Request审查**: ❌ 禁用（直接推送允许）
- **要求状态检查**: ✅ 启用
- **限制推送权限**: ✅ 维护者和贡献者

### 状态检查
- **必需的检查**:
  - `validate` (项目规范验证)

### 工作流
- 直接推送允许用于快速开发
- 定期合并到main分支
- 功能分支从development创建

## 🌿 功能分支策略

### 分支命名规范
- `feature/功能描述` - 新功能开发
- `fix/问题描述` - 问题修复
- `docs/文档类型` - 文档更新
- `refactor/重构内容` - 代码重构
- `release/版本号` - 发布准备

### 分支生命周期
1. 从 `development` 分支创建功能分支
2. 在功能分支上进行开发
3. 提交Pull Request到 `development` 分支
4. 代码审查和测试
5. 合并到 `development` 分支
6. 删除功能分支

### 发布流程
1. 从 `development` 创建 `release/vX.X.X` 分支
2. 进行发布准备和测试
3. 合并到 `main` 分支（触发自动发布）
4. 合并回 `development` 分支
5. 创建版本标签

## 📋 合并指南

### Pull Request 模板
使用项目根目录下的 `.github/PULL_REQUEST_TEMPLATE.md`

### 提交信息规范
遵循 [Conventional Commits](https://www.conventionalcommits.org/) 规范：

```
<类型>[可选范围]: <描述>

[可选正文]

[可选脚注]
```

类型说明：
- `feat`: 新功能
- `fix`: 问题修复
- `docs`: 文档更新
- `style`: 代码格式调整
- `refactor`: 代码重构
- `test`: 测试相关
- `chore`: 构建或工具链相关

### 代码审查标准
- 代码质量和规范
- 功能正确性
- 测试覆盖率
- 文档完整性
- 性能影响
- 安全考虑

## 🔧 配置说明

### GitHub 配置
在GitHub仓库设置中配置：

1. **Settings > Branches**
2. **Add branch protection rule**
3. **Branch name pattern**: `main`
4. 配置上述保护规则
5. 重复配置 `development` 分支

### CI/CD 集成
通过 `.github/workflows/ci.yml` 实现自动化检查：

- 代码规范检查
- 功能测试验证
- 构建过程验证
- 安全漏洞扫描
- 自动发布流程

## 🚨 注意事项

### 紧急修复
- 可以创建 `hotfix/` 分支直接从 `main` 创建
- 修复后合并到 `main` 和 `development`
- 需要额外的审查和测试

### 版本管理
- 严格遵循语义化版本控制
- 每个发布版本都需要标签
- 保持 CHANGELOG 的更新

### 团队协作
- 维护者：有所有分支的写入权限
- 贡献者：仅 development 分支的写入权限
- 审查者：负责代码质量把控

---

此保护策略确保代码质量和发布稳定性，同时保持开发流程的效率。