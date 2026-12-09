# 简账 · 极简记账

一个极简的 HarmonyOS 记账小应用：记一笔，算清这个月。

## 用途

给不想装臃肿理财 App、只想随手记收支的人用。打开就是本月结余，
新增一笔只要选类型、分类、填金额；月底看分类占比就知道钱花在哪。
所有账目只存在本机，不联网、不上传、不接任何后端。

## 功能

- 收支记录列表，按日期倒序，收入红色、支出黑色
- 本月汇总：收入 / 支出 / 结余
- 分类筛选：全部 / 餐饮 / 交通 / 购物 / 工资 / 其他
- 新增一笔：金额、收入或支出、分类、备注
- 删除一笔
- 本月支出分类占比统计（条形图 + 百分比 + 金额）
- 本地持久化：HarmonyOS 版用 AppStorage，网页预览版用 localStorage

## 架构

```mermaid
flowchart TD
  A[pages/Index.ets 页面] --> B[components/RecordCard.ets 记录卡片]
  A --> C[service/LedgerService.ets 持久化服务]
  C --> D[AppStorage 本机存储]
  A --> E[model/Ledger.ets 模型与汇总纯函数]
  C --> E
  F[preview/index.html 网页预览] -.同逻辑.-> E
```

- `model/Ledger.ets`：账目类型、演示数据、筛选/月汇总/分类占比/金额格式化纯函数
- `service/LedgerService.ets`：唯一持久化入口，负责加载、新增、删除与落盘
- `pages/Index.ets`：汇总卡、占比图、新增表单、筛选与列表
- `components/RecordCard.ets`：单条账目卡片

## 目录

```
harmony-ledger/
├── AppScope/app.json5
├── build-profile.json5
├── oh-package.json5
├── hvigorfile.ts
├── entry/
│   ├── build-profile.json5
│   ├── oh-package.json5
│   ├── hvigorfile.ts
│   └── src/main/
│       ├── module.json5
│       ├── ets/
│       │   ├── entryability/EntryAbility.ets
│       │   ├── pages/Index.ets
│       │   ├── model/Ledger.ets
│       │   ├── service/LedgerService.ets
│       │   └── components/RecordCard.ets
│       └── resources/base/
│           ├── element/string.json
│           ├── element/color.json
│           └── profile/main_pages.json
└── preview/index.html
```

## 网页预览运行

零依赖，浏览器直接打开 `preview/index.html` 即可；或起本地服务：

```bash
cd preview && python3 -m http.server 8000
```

然后访问 http://127.0.0.1:8000 。预览版与 HarmonyOS 版同逻辑，
数据存在浏览器 localStorage。

## HarmonyOS 构建说明

用 DevEco Studio 打开工程根目录，等待 oh-package 依赖同步后，
选择 entry 模块、default 产品，连接真机或模拟器运行；
或在 DevEco 终端用 hvigor 构建：

```bash
hvigorw assembleHap --mode module -p module=entry -p product=default -p buildMode=debug --no-daemon
```

目标/编译 SDK 26.0.0，兼容 SDK 6.1.1(24)，包名 `com.tieniu.ledger`。

## 演示数据声明

首次打开灌入的账目全部为虚构演示数据，不含任何真实个人财务数据；
应用不接任何后端、不联网，增删的账目只保存在本机。

## 作者

tieniu8

## 许可

MIT，见 LICENSE。
