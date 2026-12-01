# 01 · skillmd-lint

在把技能发布出去之前，先检查它的 `SKILL.md` frontmatter。这是 Agent Skills
生态里最容易出错、也最容易自动化的一步：字段名写错、name 不是 kebab-case、
description 超长，都会让宿主在加载技能时静默跳过它。

## 用途

- 只读检查，不修改文件，不联网，不依赖任何第三方包（纯 POSIX sh + awk）。
- 覆盖规则：E001 无 frontmatter / E002 未闭合 / E005 缺少必填键 / E006 空值 /
  E007 name 非法（必须 lowercase-kebab-case）/ E011 description 超过 1024 字符 /
  E012 重复键 / E014 未知键 / E099 文件不可读。
- 退出码语义：`0` 全部通过，`1` 有 lint 错误，`2` 用法错误。可直接接进 CI。

## 用法

```sh
sh bin/skillmd-lint path/to/SKILL.md            # 单个文件
sh bin/skillmd-lint skills/*/SKILL.md           # 批量
sh bin/skillmd-lint                            # 无参数 -> usage，退出码 2
```

在 CI 里：

```sh
set -e
find skills -name SKILL.md -print0 | xargs -0 -n1 sh bin/skillmd-lint
```

## 验证

```sh
sh bin/verify.sh
```

`bin/verify.sh` 会跑完 `tests/fixtures/good/*`（期望退出码 0）与
`tests/fixtures/bad/*`（期望退出码 1），逐条打印 PASS/FAIL 并汇总。全部通过时
脚本自身退出码为 0。

## 已知限制

- 只解析单行 `key: value`，不支持 YAML 多行块（`|` / `>`）和嵌套结构。这足以
  覆盖当前 SKILL.md 的实际写法，复杂 frontmatter 请用 yq 类工具。
- 路径含空格时批量用法会失效（上面的 `find -print0` 写法可避免）。
