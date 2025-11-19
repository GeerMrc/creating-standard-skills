# 开发文档

## 项目结构

```
creating-standard-skills/
├── .gitignore              # Git忽略文件配置
├── .github/                # GitHub配置文件
│   └── workflows/          # CI/CD工作流
├── scripts/                # 开发和构建脚本
│   ├── init.sh            # 项目初始化脚本
│   ├── validate.sh        # 项目验证脚本
│   ├── build.sh           # 构建脚本
│   └── release.sh         # 发布脚本
├── docs/                   # 开发文档
│   ├── DEVELOPMENT.md     # 开发文档（本文件）
│   ├── CHANGELOG.md       # 版本更新日志
│   └── CONTRIBUTING.md    # 贡献指南
├── src/                    # 源代码和模板
│   ├── templates/         # 技能模板
│   └── assets/           # 静态资源
└── skill/                  # 技能发布目录（main分支）
    ├── SKILL.md          # 技能核心文件
    ├── README.md         # 技能说明文档
    ├── BEST_PRACTICES.md # 最佳实践指南
    ├── CHECKLIST.md      # 开发检查清单
    ├── TEMPLATES.md      # 模板使用指南
    ├── examples.md       # 使用示例
    ├── reference.md      # 技术参考文档
    └── scripts/          # 技能脚本
```

## 分支管理策略

### 主分支 (main)
- **用途**: 技能发布的最终版本
- **内容**: 标准化的Agent Skills目录结构
- **状态**: 只读，通过PR合并
- **更新**: 仅从development分支接受合并请求

### 开发分支 (development)
- **用途**: 开发和测试新功能
- **内容**: 完整的开发环境和工具
- **状态**: 活跃开发
- **更新**: 直接提交和功能分支合并

### 功能分支 (feature/*)
- **用途**: 开发特定功能
- **命名**: `feature/功能描述`
- **生命周期**: 从development分支创建，合并回development

### 发布分支 (release/*)
- **用途**: 准备发布版本
- **命名**: `release/v1.0.0`
- **生命周期**: 从development分支创建，测试完成后合并到main和development

## 开发流程

### 1. 功能开发
```bash
# 从development分支创建功能分支
git checkout development
git pull origin development
git checkout -b feature/new-feature-name

# 开发完成后
git add .
git commit -m "feat: 添加新功能描述"
git push origin feature/new-feature-name
```

### 2. 发布流程
```bash
# 创建发布分支
git checkout development
git pull origin development
git checkout -b release/v1.0.0

# 更新版本号和CHANGELOG
vim package.json
vim CHANGELOG.md

# 提交发布准备
git add .
git commit -m "release: 准备v1.0.0版本发布"

# 合并到main分支
git checkout main
git merge --no-ff release/v1.0.0
git tag v1.0.0

# 合并回development
git checkout development
git merge --no-ff release/v1.0.0

# 推送更新
git push origin main --tags
git push origin development
git push origin release/v1.0.0
```

## 构建和发布

### 本地构建
```bash
# 验证项目
npm run validate

# 运行测试
npm test

# 构建技能包
npm run build
```

### 自动化发布
```bash
# 执行发布脚本
./scripts/release.sh v1.0.0
```

## 代码规范

### 提交信息格式
遵循Conventional Commits规范：
- `feat:` 新功能
- `fix:` 问题修复
- `docs:` 文档更新
- `style:` 代码格式调整
- `refactor:` 代码重构
- `test:` 测试相关
- `chore:` 构建或工具链相关

### 技能开发规范
- 专注单一能力
- 使用渐进式披露架构
- 遵循官方最佳实践
- 包含完整的使用示例
- 提供清晰的错误处理

## 质量保证

### 自动化检查
- 语法检查
- 格式验证
- 技能规范验证
- 文档完整性检查

### 手动测试
- 功能完整性测试
- 用户体验测试
- 兼容性测试
- 性能测试

## 贡献指南

1. Fork项目仓库
2. 创建功能分支
3. 开发和测试功能
4. 提交Pull Request
5. 代码审查和合并

详细贡献指南请参考 [CONTRIBUTING.md](CONTRIBUTING.md)