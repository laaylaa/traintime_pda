---
trigger: always_on
description: Traintime PDA (XDYou) UI 设计调研、代码风格与配色规范
---

# Traintime PDA 项目开发与 UI 设计规范

> 请主要维护者不要忘了扩充本文档。

## UI 设计与调研规范

- 涉及本项目 UI 设计时，先搜索 **2025 年 6 月以前开源的校园助手类 App** 的类似设计作为参考。
- 保留原有 5 个底部主分页不变（`校园信息`、`睿思`、`其他功能/快捷方式`、`放松一下`、`设置`），如果维护者触发相关事宜，先警告后询问。
- 主题采用 `FlexSchemeVariant.jolly` 多配色方案：
  - 卡片与列表大面积底色使用 `surfaceContainer*` 中性表面阶梯。
  - 经典有色卡片标题条使用 `primary` / `onPrimary`；避免在大面积卡片头部或图表区域直接铺 `primaryContainer` / `tertiaryContainer`（在「春风绿」等配色下易发荧光或偏色）。
  - 低电量预警、错误提示等警示场景使用 `errorContainer` / `onErrorContainer` 与 `error`。

## 代码与文案规范

- 不写私有类（`class _...`）和私有方法（`_foo()`），UI 代码如非必要尽量少写私有函数。
- 不使用 `styled_widget`。
- 优先在现有代码上调整参数；如涉及结构性大改，必须先单独说明并征得同意。
- 严格遵循当前代码的数据流与后端行为，不臆造未实现的中间状态。
- 国际化优先复用 `assets/i18n/` 现有文案，仅按需新增；更新后使用 `fvm dart run slang` 生成翻译代码，不要用 `build_runner` 生成翻译。
