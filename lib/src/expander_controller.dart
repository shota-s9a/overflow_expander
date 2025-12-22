import 'package:flutter/foundation.dart';

/// ウィジェットの展開・折りたたみを外部から制御するためのコントローラー。
///
/// [ChangeNotifier]を継承しており、状態変更時にリスナーに通知される。
///
/// 使用例:
/// ```dart
/// final controller = ExpanderController();
///
/// OverflowExpander(
///   text: '長いテキスト...',
///   controller: controller,
/// )
///
/// // 外部から展開
/// controller.expand();
///
/// // 外部から折りたたみ
/// controller.collapse();
///
/// // 状態をトグル
/// controller.toggle();
/// ```
class ExpanderController extends ChangeNotifier {
  bool _isExpanded;

  /// コントローラーを作成する。
  ///
  /// [initiallyExpanded]で初期状態を指定できる（デフォルト: false）。
  ExpanderController({bool initiallyExpanded = false})
      : _isExpanded = initiallyExpanded;

  /// 現在の展開状態を取得する。
  bool get isExpanded => _isExpanded;

  /// 展開状態を設定する。
  ///
  /// 状態が変更された場合のみリスナーに通知される。
  set isExpanded(bool value) {
    if (_isExpanded != value) {
      _isExpanded = value;
      notifyListeners();
    }
  }

  /// テキストを展開する。
  void expand() {
    isExpanded = true;
  }

  /// テキストを折りたたむ。
  void collapse() {
    isExpanded = false;
  }

  /// 展開・折りたたみ状態をトグルする。
  void toggle() {
    isExpanded = !_isExpanded;
  }
}
