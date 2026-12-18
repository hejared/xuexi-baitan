# 学习摆摊

> 学习摆摊，把做题变成小生意。

在线体验：<https://37npgm3o7z6k36yubl6.traesite.cn>

学习摆摊是一个面向 C / Python 初学者的单页学习应用：把选择题、代码补全、段位星数、金币、错题本、宠物养成和好友对战放进同一个“摆摊”场景里，让做题有即时反馈。

开发全流程记录：[DEVELOPMENT.md](DEVELOPMENT.md)

## 适合谁

- 正在入门 C 语言或 Python 的学生
- 想用短时间刷题获得即时反馈、但不想面对枯燥题库的人
- 喜欢宠物养成、排行榜和好友对战等轻游戏化机制的学习者

## 功能清单

- **C / Python 选择题与代码补全**：选择题四选一；代码补全一道题留一个空、给 4 个选项，选对判分。
- **星数段位**：简单题 +0.5 星、中等题 +1 星、困难题 +2 星，只有第一次做对才加星。
- **金币系统**：做题获得金币，有每日金币上限；金币可用于宠物和皮肤。
- **错题本与薄弱点**：答错自动进入错题本，按知识点统计薄弱项。
- **宠物养成与商店**：宠物经验、皮肤、头像、主题等外观收集。
- **Supabase 真人排行榜**：C / Python 段位榜分语言统计，本周金币统一榜，番茄坚持榜统一展示。
- **8 位账号登录**：云端保存进度，换设备可用 8 位账号恢复。
- **好友对战**：手动输入 6 位邀请码加入，固定 5 题、24 小时有效，赢 +20 金币、输 +5 金币，不改变星数。
- **番茄钟**：25 分钟专注计时并获得金币奖励。

## 题库规模

以下数量按当前代码中的题库数组实际统计：

| 题库 | 数量 | 题号范围 |
|---|---:|---|
| C 语言选择题 | 120 道 | c01–c120 |
| Python 选择题 | 90 道 | p01–p90 |
| C 语言代码补全 | 20 道 | cf1–cf20 |
| Python 代码补全 | 20 道 | pf1–pf20 |
| **合计** | **250 道** | — |

## 技术栈

- 单页前端：原生 HTML + CSS + JavaScript，无构建步骤。
- 后端：Supabase（PostgreSQL + REST API），主要表为 `players`、`weekly_scores`、`pomodoro_scores`、`battles`。
- 部署：任意静态站点托管即可。
- 本项目全程使用 TRAE 构建，参加 TRAE AI 全国大学生创造力大赛学习科研赛道。

## 本地运行

1. 克隆仓库并进入目录：

   ```bash
   git clone https://github.com/hejared/xuexi-baitan.git
   cd xuexi-baitan
   ```

2. 启动一个本地静态服务器：

   ```bash
   python -m http.server 8000
   ```

3. 浏览器打开 <http://localhost:8000>。

首次打开时项目还没有 Supabase 配置，排行榜、账号同步和好友对战会不可用；按下一节配置后即可完整运行。

## Supabase 配置

1. 在 [Supabase](https://supabase.com/) 创建一个自己的项目。
2. 打开项目的 SQL Editor，新建查询，粘贴并运行 [`supabase/schema.sql`](supabase/schema.sql)。
3. 在 Supabase 项目的 Settings → API 中找到：
   - Project URL
   - Publishable key（可公开的前端 key）
4. 复制配置模板并填写：

   ```bash
   cp config.example.js config.js
   ```

   ```js
   // config.js
   window.XUEJI_CONFIG = {
     SUPABASE_URL: 'https://your-project.supabase.co',
     SUPABASE_PUBLISHABLE_KEY: 'your-publishable-key',
   };
   ```

5. 刷新页面。`.env.example` 只作为部署平台环境变量的参考，静态页面实际读取 `config.js`。

> `config.js` 已被 `.gitignore` 排除，不会进入仓库。不要把任何高权限密钥写进前端。
>
> `schema.sql` 为了演示方便，给 anon 角色开放了读写策略；正式上线时建议接入 Supabase Auth 并收紧 RLS。

## 截图

### 首页

![首页](docs/screenshots/home.png)

首页：宠物形象、最近 7 天金币进账与今日出摊任务。

### 做题

![做题](docs/screenshots/quiz.png)

做题：C / Python 题库切换与按难度分组的题号进度列表。

### 排行榜

![排行榜](docs/screenshots/leaderboard.png)

排行榜：C 语言段位榜、本周金币榜与番茄坚持榜，顶部可发起好友对战。

### 宠物商店

![宠物商店](docs/screenshots/pet-shop.png)

宠物商店：宠物皮肤与网页主题兑换，支持预览和切换。

## 目录结构

```text
.
├── index.html              # 单页应用（页面、样式、题库、逻辑）
├── config.example.js       # 前端 Supabase 配置模板
├── .env.example            # 部署平台环境变量占位示例
├── supabase/
│   └── schema.sql          # 建表、索引与 RLS 策略
├── docs/
│   └── screenshots/        # 项目真实截图
├── LICENSE
└── README.md
```

## License

[MIT](LICENSE) © 2026 hejared
