# Word App — 单词学习助手

一款基于 Flutter 的英语单词学习应用，支持 IELTS 和考研双词库，采用 7 词一组 + 错词循环的学习模式，帮助高效记忆单词。

## 功能特色

- 📚 **双词库** — 内置 IELTS 雅思核心词汇和考研英语词汇
- 🎯 **7词一组** — 每 7 个单词为一组，学习节奏适中
- 🔁 **错词循环** — 不认识的单词自动进入循环队列，直到掌握
- 📊 **今日进度** — 每日学习目标追踪，进度一目了然
- 🔥 **连续学习** — 自动记录连续学习天数，激励坚持
- 📅 **学习热力图** — 月度单词学习量可视化日历
- 🔍 **词库搜索** — 按单词或中文释义实时搜索
- 📖 **单词详情** — 词性、释义、例句、同义词、反义词、派生词等完整信息
- 🔔 **每日提醒** — 自定义时间推送学习提醒
- ⚙️ **可调计划** — 自定义每日目标组数和提醒时间
- 💾 **本地持久化** — 所有进度存储在本地，无需联网

## 截图

| 学习主页 | 词库浏览 | 个人中心 |
|---------|---------|---------|
| ![](screenshots/study.png) | ![](screenshots/vocabulary.png) | ![](screenshots/profile.png) |

| 学习模式 | 单词详情 | 学习热力图 |
|---------|---------|----------|
| ![](screenshots/session.png) | ![](screenshots/detail.png) | ![](screenshots/heatmap.png) |

> 截图需放入 `screenshots/` 目录，在功能开发完成后补充。

## 技术栈

- **框架**: Flutter (Dart SDK ^3.12.2)
- **状态管理**: Provider
- **本地存储**: SharedPreferences
- **本地通知**: flutter_local_notifications + timezone + flutter_timezone
- **平台**: Android / iOS / macOS / Windows / Linux / Web

## 项目结构

```
word_app/
├── lib/
│   ├── main.dart                     # 应用入口，AppState 初始化
│   ├── models/
│   │   └── word.dart                 # 单词数据模型
│   ├── services/
│   │   ├── word_service.dart         # 单词加载服务（JSON → List<Word>）
│   │   ├── progress_service.dart     # 学习进度管理（SharedPreferences）
│   │   └── notification_service.dart # 本地通知服务
│   ├── state/
│   │   └── app_state.dart            # 全局共享状态（Provider）
│   ├── pages/
│   │   ├── study/
│   │   │   ├── study_page.dart       # 学习主页
│   │   │   ├── study_session_page.dart # 学习/复习会话页
│   │   │   └── group_summary_page.dart # 本组小结页
│   │   ├── vocabulary/
│   │   │   └── vocabulary_page.dart  # 词库浏览页
│   │   ├── profile/
│   │   │   └── profile_page.dart     # 个人中心页
│   │   └── word_detail_page.dart     # 单词详情页
│   └── widgets/
│       ├── page_header.dart          # 页面标题组件
│       ├── info_section.dart         # 信息区块组件
│       ├── study_heatmap.dart        # 学习热力图组件
│       └── plan_dialog.dart          # 学习计划设置对话框
├── assets/
│   ├── icon.png                      # 应用图标
│   └── words/
│       ├── ielts.json                # IELTS 雅思词汇（~1.6MB）
│       └── kaoyan.json               # 考研英语词汇
└── test/
    ├── widget_test.dart              # Widget 冒烟测试
    └── progress_service_test.dart    # 进度服务单元测试
```

## 快速开始

### 环境要求

- Flutter SDK (^3.12.2+)
- Dart SDK (^3.12.2)
- Android Studio / Xcode (可选，运行模拟器)

### 安装与运行

```bash
# 克隆仓库
git clone https://github.com/YOUR_USERNAME/word_app.git
cd word_app

# 安装依赖
flutter pub get

# 运行（连接设备或模拟器后）
flutter run
```

### 构建 APK

```bash
flutter build apk --release
```

## 词库数据格式

单词数据以 JSON 格式存储在 `assets/words/` 目录下，每词一个对象：

```json
{
  "word": "delve",
  "meaning": "钻研；探索",
  "partOfSpeech": "v.",
  "example": "Thomas Hardy is delving into matters we all recognise.",
  "exampleTranslation": "托马斯·哈代正在探索人类共同的问题。",
  "synonyms": "investigate, explore",
  "antonyms": "ignore, neglect",
  "derivatives": "delver",
  "collocations": "delve into",
  "clozeExample": "Thomas Hardy is ___ into matters we all recognise."
}
```

## 贡献

欢迎提交 Issue 和 Pull Request！

1. Fork 本仓库
2. 创建特性分支 (`git checkout -b feature/amazing-feature`)
3. 提交改动 (`git commit -m 'Add amazing feature'`)
4. 推送到分支 (`git push origin feature/amazing-feature`)
5. 创建 Pull Request

## License

本项目采用 MIT 许可证 — 详见 [LICENSE](LICENSE) 文件。
