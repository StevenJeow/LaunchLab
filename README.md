<p align="center">
  <img src="entry/src/main/resources/base/media/icon.png" width="160" alt="LaunchLab 应用图标">
</p>

<h1 align="center">LaunchLab</h1>

<p align="center">运载火箭资料库 · HarmonyOS 原生应用</p>

<p align="center">
  <img alt="HarmonyOS" src="https://img.shields.io/badge/HarmonyOS-NEXT-000000?style=flat-square">
  <img alt="ArkTS" src="https://img.shields.io/badge/ArkTS-ArkUI-0b3d92?style=flat-square">
  <img alt="version" src="https://img.shields.io/badge/version-1.0.0-12B76A?style=flat-square">
</p>

---

## 简介

**LaunchLab** 是一个面向航天爱好者的运载火箭资料查询应用，基于 HarmonyOS NEXT（ArkTS + ArkUI）原生开发。

应用收录了国内外主流运载火箭型号的基础参数、研制历程、构型动力与任务定位，目标是做一个**查得动、看得懂、翻得快**的火箭资料库。

深空背景配银白箭体，是它的视觉基调——一枚斜向上升的火箭，尾焰橙黄。

## 功能

### 已实现

- **火箭检索** — 支持中文名与英文名关键词搜索，输入即过滤
- **型号列表** — 卡片式展示，含缩略图、型号名、一句话简介、所属国家旗帜
- **本地缓存加载** — 启动即拉取全量数据，搜索在本地完成，无网络往返延迟

### 开发中

- **详情页** — 顶部大图、状态标签、参数卡片、成功率、各级参数表、时间轴、长文介绍
- **型号筛选** — 按国家 / 状态 / 运力区间筛选
- **收藏与对比** — 收藏常用型号，多型号参数横向对比

## 数据源

型号数据来自独立维护的静态数据仓库，以 JSON 形式托管在 GitHub Pages：

```
https://data.launchlab.stevenjeow.com/data/rockets.json
```

当前收录 **50 个火箭型号**，字段包含：

| 分类 | 字段 |
| --- | --- |
| 标识 | `id` `name` `nameEn` `family` `variant` `flag` `country` |
| 状态 | `status` `serviceStatus` `maidenFlight` `totalLaunches` `successLaunches` `failLaunches` |
| 尺寸运力 | `height` `diameter` `launchMass` `leo` `sso` `gto` `stages` |
| 构型 | `stageDetail` `fairing` `construction` |
| 内容 | `overview` `development` `purpose` `features` `timeline` `iterations` |
| 其他 | `manufacturer` `agency` `launchSite` `launchCost` `imageUrl` `wikiUrl` |

## 技术栈

| 项 | 说明 |
| --- | --- |
| 平台 | HarmonyOS NEXT（仅手机） |
| 语言 | ArkTS |
| UI | ArkUI 声明式开发 |
| 包名 | `com.stevenjeow.launchlab` |
| modelVersion | `26.0.0` |
| 网络 | `@ohos.net.http` |
| 长文渲染 | `@luvi/lv-markdown-in` 3.4.7 |

## 项目结构

```
LaunchLab/
├── AppScope/                        # 应用级配置与全局资源
│   ├── app.json5                    # 包名、版本、应用图标与名称
│   └── resources/base/media/        # 分层图标（前景 / 背景）
├── entry/                           # 主模块
│   ├── src/main/ets/
│   │   ├── entryability/            # 应用入口 Ability
│   │   ├── entrybackupability/      # 备份扩展
│   │   └── pages/
│   │       ├── Index.ets            # 首页（标题 + 搜索入口）
│   │       ├── SearchPage.ets       # 搜索页（数据拉取 + 过滤 + 列表）
│   │       └── RocketDetailPage.ets # 详情页（开发中）
│   ├── src/main/resources/
│   │   ├── base/element/            # 颜色、字号、字符串
│   │   ├── base/media/              # 图标、启动图
│   │   ├── base/profile/            # 页面注册、备份配置
│   │   └── rawfile/                 # 内置字体
│   └── src/main/module.json5        # 模块配置、权限声明
├── hvigor/                          # 构建配置
├── build-profile.json5              # 工程构建配置
└── oh-package.json5                 # 三方依赖
```

## 构建运行

**环境要求**

- DevEco Studio 5.x 及以上
- HarmonyOS SDK API 26
- Node.js 18+（DevEco 自带）

**步骤**

```bash
# 1. 安装依赖
ohpm install

# 2. 命令行构建 HAP（也可直接用 DevEco 的 Run）
hvigorw assembleHap --mode module -p product=default

# 3. 安装到设备
hdc install -r entry/build/default/outputs/default/entry-default-signed.hap
```

> 签名材料（`.p12` / `.cer` / `.p7b`）不入库，需在 DevEco 的 **Project Structure → Signing Configs** 中自行配置。

## 页面注册

新增页面后需在 `entry/src/main/resources/base/profile/main_pages.json` 中登记，否则路由跳转会失败：

```json
{
  "src": [
    "pages/Index",
    "pages/SearchPage",
    "pages/RocketDetailPage"
  ]
}
```

## 版本

| 版本 | 内容 |
| --- | --- |
| 1.0.0 | 首页、搜索页、型号列表；详情页开发中 |

## 作者

**Steven Jeow**

Email:stevenjeow@gmail.com

## 许可

本项目采用 [MIT](LICENSE) 许可，可自由使用、修改、再分发，引用请注明来源。
