# Agent Skills 标准化开发技能参考文档

## 技术实现详情

### 技能发现机制

Agent Skills 通过以下三个来源自动发现技能：

1. **个人技能**: `~/.claude/skills/` - 个人工作流程
2. **项目技能**: `.claude/skills/` - 团队共享，自动加入 git
3. **插件技能**: 随 Claude Code 插件自动提供

### 集成架构

技能通过 `container` 参数集成到 Messages API：

```python
container={
    "skills": [
        {
            "type": "anthropic",
            "skill_id": "creating-standard-skills",
            "version": "latest"
        }
    ]
}
```

## 工具权限系统

### 权限配置

通过 `allowed-tools` 字段限制 Claude 可用的工具：

```yaml
allowed-tools: Read, Write, Grep, Glob, Bash
```

### 可用工具类型

- **Read**: 读取文件内容
- **Write**: 创建和修改文件
- **Grep**: 文本搜索和模式匹配
- **Glob**: 文件路径模式匹配
- **Bash**: 执行系统命令
- **WebFetch**: 获取网页内容
- **WebSearch**: 执行网络搜索

## YAML 元数据规范

### 必需字段

```yaml
---
name: skill-name              # 最多64字符，小写字母数字连字符
description: 技能描述         # 最多1024字符
allowed-tools: Read,Write     # 工具权限列表
---
```

### 字段验证规则

- **name**:
  - 长度: ≤ 64 字符
  - 格式: `[a-z0-9-]+`
  - 不能以连字符开头或结尾
  - 不能包含连续连字符

- **description**:
  - 长度: ≤ 1024 字符
  - 必须描述功能和使用场景
  - 不能为空或只有空格

- **allowed-tools**:
  - 必须是有效的工具名称
  - 遵循最小权限原则
  - 支持逗号分隔的字符串或数组格式

## 渐进式披露架构

### 分层设计

```markdown
# SKILL.md (第一层)
- 核心功能和快速开始
- 基本使用方法
- 指向详细文档的链接

# reference.md (第二层)
- 详细的技术实现
- API 参考
- 配置选项

# examples.md (第三层)
- 实际使用案例
- 最佳实践示例
- 故障排除指南
```

### 条件加载策略

```markdown
## 详细指南
- [完整开发指南](BEST_PRACTICES.md)
- [检查清单](CHECKLIST.md)
- [模板说明](TEMPLATES.md)
- [使用示例](examples.md)
```

## 脚本系统

### 初始化脚本 (init.sh)

**功能**：一键创建标准化技能项目结构

**使用方法**：
```bash
./scripts/init.sh <技能名称> -t <类型> -d <描述>
```

**支持的类型**：
- `basic`: 基础模板
- `data-processing`: 数据处理模板
- `document-generation`: 文档生成模板
- `api-integration`: API集成模板
- `advanced`: 高级交互模板

### 验证脚本 (validate.sh)

**功能**：全面验证技能项目是否符合官方规范

**使用方法**：
```bash
# 基础验证
./scripts/validate.sh

# 详细验证
./scripts/validate.sh -v -a

# 输出格式选择
./scripts/validate.sh -f json
```

**检查项目**：
- SKILL.md 文件存在和格式
- YAML 元数据规范
- 技能名称规范
- 工具权限配置
- 目录结构完整性
- 文档质量
- 脚本权限

## 模板系统架构

### 模板类型映射

```python
template_mapping = {
    "basic": {
        "description": "基础模板，适用于简单工具类技能",
        "features": ["基本功能", "使用示例", "注意事项"],
        "tools": ["Read", "Write", "Glob", "Grep"]
    },
    "data-processing": {
        "description": "数据处理模板，适用于数据转换和分析类技能",
        "features": ["多格式支持", "数据质量检查", "统计分析"],
        "tools": ["Read", "Write", "Glob", "Grep", "Bash"]
    }
}
```

### 模板生成逻辑

```python
def generate_template(skill_type, skill_name, description, tools):
    yaml_metadata = generate_yaml_metadata(skill_name, description, tools)

    template_generators = {
        "basic": generate_basic_template,
        "data-processing": generate_data_processing_template,
        "document-generation": generate_document_generation_template,
        "api-integration": generate_api_integration_template,
        "advanced": generate_advanced_template
    }

    generator = template_generators.get(skill_type)
    if generator:
        return generator(skill_name, description, yaml_metadata)
    else:
        raise ValueError(f"未知的技能类型: {skill_type}")
```

## 质量保证机制

### 验证检查流程

```python
validation_workflow = [
    "check_skill_md_exists",      # 检查 SKILL.md 存在
    "validate_yaml_format",       # 验证 YAML 格式
    "check_required_fields",      # 检查必需字段
    "validate_field_formats",     # 验证字段格式
    "check_directory_structure",  # 检查目录结构
    "validate_file_permissions",  # 验证文件权限
    "check_documentation_quality" # 检查文档质量
]
```

### 错误分类系统

- **错误 (Errors)**: 必须修复的问题
  - 缺少必需文件或字段
  - 格式不符合规范
  - 权限配置错误

- **警告 (Warnings)**: 建议修复的问题
  - 缺少可选文件或目录
  - 文档内容不完整
  - 性能优化建议

- **信息 (Info)**: 正常状态的确认
  - 文件存在检查
  - 格式验证通过
  - 权限配置正确

## 扩展和定制

### 自定义模板

创建自定义模板的步骤：

1. **分析需求**: 确定技能的核心功能和目标用户
2. **选择基础**: 基于现有模板进行修改
3. **定制内容**: 调整功能描述和使用说明
4. **测试验证**: 使用验证脚本检查规范
5. **文档更新**: 更新相关文档和示例

### 插件集成

支持通过插件扩展功能：

```python
# 插件接口定义
class SkillPlugin:
    def __init__(self):
        self.name = ""
        self.version = ""
        self.description = ""

    def validate(self, skill_path):
        """验证技能项目"""
        pass

    def enhance(self, skill_config):
        """增强技能配置"""
        pass

    def generate(self, template_type):
        """生成增强模板"""
        pass
```

## 性能优化

### 上下文管理

- **按需加载**: 只在需要时加载详细内容
- **分层架构**: 减少单个文件的复杂度
- **链接引用**: 避免重复内容

### 文件大小优化

- SKILL.md 建议大小: < 50KB
- 脚本文件建议大小: < 100KB
- 总项目建议大小: < 1MB

## 故障排除

### 常见问题

1. **技能不被发现**
   - 检查文件路径是否正确
   - 验证 YAML 格式是否有效
   - 确认工具权限配置

2. **验证失败**
   - 查看详细错误信息
   - 对照检查清单修复问题
   - 重新运行验证

3. **模板生成问题**
   - 确认技能类型是否有效
   - 检查参数格式是否正确
   - 验证权限配置

### 调试模式

```bash
# 启用详细输出
./scripts/validate.sh -v

# 检查特定项目
./scripts/validate.sh -a

# 输出调试信息
./scripts/init.sh --debug my-skill
```

## 参考资源

### 官方文档
- [Agent Skills Overview](https://docs.claude.com/en/docs/agents-and-tools/agent-skills/overview)
- [Agent Skills Quickstart](https://docs.claude.com/en/docs/agents-and-tools/agent-skills/quickstart)
- [Agent Skills Best Practices](https://docs.claude.com/en/docs/agents-and-tools/agent-skills/best-practices)

### 技术规范
- [YAML 1.2 Specification](https://yaml.org/spec/1.2/spec.html)
- [Markdown Reference](https://commonmark.org/)
- [Bash Scripting Guide](https://www.gnu.org/software/bash/manual/)