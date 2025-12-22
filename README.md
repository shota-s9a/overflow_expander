# OverflowExpander

テキストが指定行数を超えた場合に「もっとみる」ボタンを表示し、タップで全文を展開/折りたたみできるFlutterウィジェット。

## Features

- テキストが指定行数を超えた場合のみ「もっとみる」ボタンを表示
- 展開/折りたたみのアニメーション対応
- ボタンの配置（インライン/別行）を選択可能
- テキストスタイル、ボタンスタイルのカスタマイズ
- コントローラーによる外部制御
- 状態変更時のコールバック

## Installation

`pubspec.yaml`に以下を追加:

```yaml
dependencies:
  overflow_expander: ^0.0.1
```

## Usage

### 基本的な使用

```dart
import 'package:overflow_expander/overflow_expander.dart';

OverflowExpander(
  text: 'ここに長いテキストが入ります。' * 10,
  maxLines: 3,
)
```

### カスタマイズ

```dart
OverflowExpander(
  text: '商品の詳細説明がここに入ります...',
  maxLines: 5,
  expandText: '続きを読む',
  collapseText: '折りたたむ',
  linkPosition: LinkPosition.separate,
  linkStyle: TextStyle(
    color: Colors.red,
    fontWeight: FontWeight.bold,
  ),
  textStyle: TextStyle(fontSize: 16),
  animation: true,
  animationDuration: Duration(milliseconds: 300),
)
```

### コントローラーを使用

```dart
final controller = ExpanderController();

Column(
  children: [
    OverflowExpander(
      text: '長いテキスト...',
      controller: controller,
    ),
    ElevatedButton(
      onPressed: () => controller.toggle(),
      child: Text('外部から切り替え'),
    ),
  ],
)
```

### コールバックの使用

```dart
OverflowExpander(
  text: '記事の内容...',
  onExpandChanged: (isExpanded) {
    if (isExpanded) {
      print('ユーザーが記事を展開しました');
    }
  },
)
```

## Parameters

| パラメータ | 型 | デフォルト | 説明 |
|----------|-----|-----------|------|
| `text` | `String` | required | 表示するテキスト |
| `maxLines` | `int` | `3` | 折りたたみ時の最大行数 |
| `expandText` | `String` | `'もっとみる'` | 展開ボタンのテキスト |
| `collapseText` | `String` | `'閉じる'` | 折りたたみボタンのテキスト |
| `textStyle` | `TextStyle?` | `null` | テキストのスタイル |
| `linkStyle` | `TextStyle?` | `null` | ボタンのスタイル |
| `linkPrefix` | `String` | `'... '` | ボタンの前の文字列（インライン時のみ） |
| `linkPosition` | `LinkPosition` | `inline` | ボタンの配置位置 |
| `initiallyExpanded` | `bool` | `false` | 初期状態 |
| `animation` | `bool` | `true` | アニメーション有効化 |
| `animationDuration` | `Duration` | `200ms` | アニメーション時間 |
| `animationCurve` | `Curve` | `easeInOut` | アニメーションカーブ |
| `controller` | `ExpanderController?` | `null` | 外部制御用コントローラー |
| `onExpandChanged` | `ValueChanged<bool>?` | `null` | 状態変更時のコールバック |
| `showLink` | `bool` | `true` | 内蔵テキストボタンの表示/非表示 |

## License

MIT License
