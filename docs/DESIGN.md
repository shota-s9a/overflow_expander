# OverflowExpander 設計仕様書

## 概要
テキストが指定行数を超えた場合に「もっとみる」ボタンを表示し、タップで全文を展開/折りたたみできるFlutterウィジェット。

## 要件

### 基本機能
- テキストが指定行数（デフォルト：3行）を超えた場合、「もっとみる」ボタンを表示
- ボタンをタップすると全文が表示される
- 展開後は「閉じる」ボタンを表示し、タップで元の状態に戻る

### カスタマイズ性
以下の要素をカスタマイズ可能にする：
- 折りたたみ時の最大行数
- ボタンのテキスト（「もっとみる」「閉じる」）
- ボタンのスタイル（色、フォント、サイズなど）
- アニメーション（展開・折りたたみ時）
- テキストスタイル（フォント、色、サイズなど）

### ボタン配置
2つの配置モードをサポート：
- **インライン**: テキストの最後の行に続けて表示
- **別行**: テキストの下に独立した行として表示

### 高度な機能
- **初期状態の指定**: 最初から展開状態で表示するか、折りたたみ状態で表示するかを指定可能
- **外部制御**: コントローラーを使用して、プログラムから展開・折りたたみを制御可能
- **コールバック**: 展開・折りたたみ時に任意の処理を実行可能

## API設計

### ウィジェット: OverflowExpander

```dart
OverflowExpander({
  Key? key,

  // 必須パラメータ
  required String text,

  // 基本設定
  int maxLines = 3,
  bool initiallyExpanded = false,

  // テキストスタイル
  TextStyle? textStyle,
  TextAlign? textAlign,

  // ボタン設定
  String expandText = 'もっとみる',
  String collapseText = '閉じる',
  TextStyle? linkStyle,
  LinkPosition linkPosition = LinkPosition.inline,
  String linkPrefix = '... ',

  // アニメーション
  bool animation = true,
  Duration animationDuration = const Duration(milliseconds: 200),
  Curve animationCurve = Curves.easeInOut,

  // 高度な機能
  ExpanderController? controller,
  ValueChanged<bool>? onExpandChanged,
})
```

### パラメータ詳細

#### 必須パラメータ
| パラメータ | 型 | 説明 |
|----------|-----|------|
| `text` | `String` | 表示するテキスト |

#### 基本設定
| パラメータ | 型 | デフォルト | 説明 |
|----------|-----|-----------|------|
| `maxLines` | `int` | `3` | 折りたたみ時の最大行数 |
| `initiallyExpanded` | `bool` | `false` | 初期状態（true: 展開, false: 折りたたみ） |

#### テキストスタイル
| パラメータ | 型 | デフォルト | 説明 |
|----------|-----|-----------|------|
| `textStyle` | `TextStyle?` | `null` | テキストのスタイル（null時はデフォルトスタイル） |
| `textAlign` | `TextAlign?` | `null` | テキストの配置（null時はstart） |

#### ボタン設定
| パラメータ | 型 | デフォルト | 説明 |
|----------|-----|-----------|------|
| `expandText` | `String` | `'もっとみる'` | 展開ボタンのテキスト |
| `collapseText` | `String` | `'閉じる'` | 折りたたみボタンのテキスト |
| `linkStyle` | `TextStyle?` | `null` | ボタンのスタイル（null時は青色でunderline） |
| `linkPosition` | `LinkPosition` | `LinkPosition.inline` | ボタンの配置位置 |
| `linkPrefix` | `String` | `'... '` | ボタンの前に表示する文字（inline時のみ） |

#### アニメーション
| パラメータ | 型 | デフォルト | 説明 |
|----------|-----|-----------|------|
| `animation` | `bool` | `true` | アニメーション有効化 |
| `animationDuration` | `Duration` | `200ms` | アニメーション時間 |
| `animationCurve` | `Curve` | `Curves.easeInOut` | アニメーションカーブ |

#### 高度な機能
| パラメータ | 型 | デフォルト | 説明 |
|----------|-----|-----------|------|
| `controller` | `ExpanderController?` | `null` | 外部制御用コントローラー |
| `onExpandChanged` | `ValueChanged<bool>?` | `null` | 状態変更時のコールバック（引数: 展開状態） |

### Enum: LinkPosition

ボタンの配置位置を指定する列挙型。

```dart
enum LinkPosition {
  /// テキストの最後の行に続けて表示
  inline,

  /// テキストの下に別行で表示
  separate,
}
```

### クラス: ExpanderController

ウィジェットの展開・折りたたみを外部から制御するためのコントローラー。

```dart
class ExpanderController extends ChangeNotifier {
  bool _isExpanded;

  /// 現在の展開状態
  bool get isExpanded => _isExpanded;

  /// 展開する
  void expand();

  /// 折りたたむ
  void collapse();

  /// 展開・折りたたみを切り替える
  void toggle();
}
```

## 使用例

### 基本的な使用
```dart
OverflowExpander(
  text: 'ここに長いテキストが入ります。' * 10,
  maxLines: 3,
)
```

### カスタマイズ例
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
      // アナリティクス送信など
    }
  },
)
```

## 実装の考慮点

### テキストの行数計算
- `TextPainter`を使用してテキストの実際の行数を計算
- `maxLines`を超える場合のみ「もっとみる」ボタンを表示

### アニメーション
- `AnimatedSize`または`AnimatedCrossFade`を使用して滑らかな展開・折りたたみを実装
- `animation`パラメータが`false`の場合は即座に切り替え

### インライン表示の実装
- `TextSpan`を使用して、テキストとボタンを同じ行に配置
- `linkPrefix`（デフォルト: `'... '`）を使用して視覚的な区切りを提供

### 状態管理
- `StatefulWidget`として実装
- コントローラーが提供された場合は、コントローラーの状態と同期

## 将来的な拡張案

以下の機能は将来のバージョンで検討：
- HTMLテキストのサポート
- リッチテキスト（`TextSpan`）のサポート
- 展開・折りたたみボタンのカスタムウィジェット対応
- グラデーションフェードアウト効果
- 最小行数の指定（短いテキストでも指定行数分の高さを確保）

## バージョン履歴

### v0.0.1（計画中）
- 初期リリース
- 基本的な展開・折りたたみ機能
- カスタマイズオプション
- コントローラーとコールバックのサポート
