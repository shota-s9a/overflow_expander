import 'package:flutter/material.dart';

import 'expander_controller.dart';
import 'link_position.dart';

/// テキストが指定行数を超えた場合に「もっとみる」ボタンを表示し、
/// タップで全文を展開/折りたたみできるウィジェット。
///
/// フェーズ6: コールバックの追加
/// - onExpandChangedコールバック
class OverflowExpander extends StatefulWidget {
  /// 表示するテキスト
  final String text;

  /// 折りたたみ時の最大行数（デフォルト: 3）
  final int maxLines;

  /// 展開ボタンのテキスト（デフォルト: 'もっとみる'）
  final String expandText;

  /// 折りたたみボタンのテキスト（デフォルト: '閉じる'）
  final String collapseText;

  /// テキストのスタイル（nullの場合はデフォルトスタイル）
  final TextStyle? textStyle;

  /// ボタンのスタイル（nullの場合は青色+太字）
  final TextStyle? linkStyle;

  /// ボタンの前に表示する文字列（デフォルト: '... '）
  /// インラインモードでのみ使用される
  final String linkPrefix;

  /// 初期状態（true: 展開, false: 折りたたみ）
  final bool initiallyExpanded;

  /// アニメーションを有効にするか（デフォルト: true）
  final bool animation;

  /// アニメーションの時間（デフォルト: 200ms）
  final Duration animationDuration;

  /// アニメーションのカーブ（デフォルト: Curves.easeInOut）
  final Curve animationCurve;

  /// ボタンの配置位置（デフォルト: inline）
  final LinkPosition linkPosition;

  /// 外部制御用コントローラー
  final ExpanderController? controller;

  /// 展開・折りたたみ状態が変更されたときに呼ばれるコールバック
  ///
  /// 引数には新しい状態（true: 展開, false: 折りたたみ）が渡される
  final ValueChanged<bool>? onExpandChanged;

  /// 展開/折りたたみボタンを表示するかどうか（デフォルト: true）
  ///
  /// falseにすると、コントローラーのみで展開/折りたたみを制御できる
  final bool showLink;

  const OverflowExpander({
    super.key,
    required this.text,
    this.maxLines = 3,
    this.expandText = 'もっとみる',
    this.collapseText = '閉じる',
    this.textStyle,
    this.linkStyle,
    this.linkPrefix = '... ',
    this.initiallyExpanded = false,
    this.animation = true,
    this.animationDuration = const Duration(milliseconds: 200),
    this.animationCurve = Curves.easeInOut,
    this.linkPosition = LinkPosition.inline,
    this.controller,
    this.onExpandChanged,
    this.showLink = true,
  });

  @override
  State<OverflowExpander> createState() => _OverflowExpanderState();
}

class _OverflowExpanderState extends State<OverflowExpander>
    with TickerProviderStateMixin {
  /// 展開状態を管理するフラグ
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    // コントローラーがある場合はその状態を使用、なければinitiallyExpandedを使用
    _isExpanded = widget.controller?.isExpanded ?? widget.initiallyExpanded;
    // コントローラーのリスナーを登録
    widget.controller?.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(OverflowExpander oldWidget) {
    super.didUpdateWidget(oldWidget);
    // コントローラーが変更された場合、リスナーを再登録
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onControllerChanged);
      widget.controller?.addListener(_onControllerChanged);
      // 新しいコントローラーの状態を同期
      if (widget.controller != null) {
        _isExpanded = widget.controller!.isExpanded;
      }
    }
  }

  @override
  void dispose() {
    // コントローラーのリスナーを解除
    widget.controller?.removeListener(_onControllerChanged);
    super.dispose();
  }

  /// コントローラーの状態が変更されたときに呼ばれる
  void _onControllerChanged() {
    if (widget.controller != null && _isExpanded != widget.controller!.isExpanded) {
      setState(() {
        _isExpanded = widget.controller!.isExpanded;
      });
    }
  }

  /// テキストに適用するスタイル（widget.textStyle ?? デフォルト）
  TextStyle _getTextStyle(BuildContext context) {
    return widget.textStyle ?? DefaultTextStyle.of(context).style;
  }

  /// リンクに適用するスタイル（widget.linkStyle ?? デフォルト青色+太字）
  TextStyle _getLinkStyle(BuildContext context) {
    return widget.linkStyle ??
        TextStyle(
          color: Colors.blue,
          fontWeight: FontWeight.bold,
        );
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = _getTextStyle(context);
    final linkStyle = _getLinkStyle(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        // テキストがmaxLinesを超えるかどうかをチェック
        final textSpan = TextSpan(
          text: widget.text,
          style: textStyle,
        );

        final textPainter = TextPainter(
          text: textSpan,
          maxLines: widget.maxLines,
          textDirection: TextDirection.ltr,
        );

        textPainter.layout(maxWidth: constraints.maxWidth);

        // テキストが切り捨てられているかチェック
        final isOverflowing = textPainter.didExceedMaxLines;

        // オーバーフローしていない場合は、通常のTextウィジェットを返す
        if (!isOverflowing) {
          return Text(widget.text, style: textStyle);
        }

        // オーバーフローしている場合は、展開/折りたたみ機能を提供
        final Widget content;

        // showLinkがfalseの場合、内蔵ボタンを非表示にしてテキストのみ表示
        if (!widget.showLink) {
          content = Text(
            widget.text,
            style: textStyle,
            maxLines: _isExpanded ? null : widget.maxLines,
            overflow: _isExpanded ? null : TextOverflow.ellipsis,
          );
        } else if (widget.linkPosition == LinkPosition.inline) {
          // インラインモード：テキストとボタンを同じ行に配置
          if (_isExpanded) {
            // 展開時：全テキスト + 閉じるボタン（別行で左揃え）
            content = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.text, style: textStyle),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: _toggleExpanded,
                  child: Text(
                    widget.collapseText,
                    style: linkStyle,
                  ),
                ),
              ],
            );
          } else {
            // 折りたたみ時：切り詰めたテキスト + もっとみるボタン（インライン）
            content = RichText(
              text: TextSpan(
                style: textStyle,
                children: _buildCollapsedTextSpans(
                  context,
                  constraints.maxWidth,
                  textStyle,
                  linkStyle,
                ),
              ),
            );
          }
        } else {
          // 別行モード：テキストとボタンを別々の行に配置
          content = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // テキスト部分
              Text(
                widget.text,
                style: textStyle,
                maxLines: _isExpanded ? null : widget.maxLines,
                overflow: _isExpanded ? null : TextOverflow.ellipsis,
              ),
              // ボタン部分
              const SizedBox(height: 4),
              GestureDetector(
                onTap: _toggleExpanded,
                child: Text(
                  _isExpanded ? widget.collapseText : widget.expandText,
                  style: linkStyle,
                ),
              ),
            ],
          );
        }

        // アニメーションが有効な場合はAnimatedSizeでラップ
        if (widget.animation) {
          return AnimatedSize(
            duration: widget.animationDuration,
            curve: widget.animationCurve,
            alignment: Alignment.topLeft,
            child: content,
          );
        }

        return content;
      },
    );
  }

  /// 折りたたみ時のTextSpanリストを構築
  List<InlineSpan> _buildCollapsedTextSpans(
    BuildContext context,
    double maxWidth,
    TextStyle textStyle,
    TextStyle linkStyle,
  ) {
    // linkPrefix + expandText でリンク部分のテキストを構成
    final linkText = '${widget.linkPrefix}${widget.expandText}';

    // リンクボタンのTextSpan
    final linkTextSpan = WidgetSpan(
      alignment: PlaceholderAlignment.baseline,
      baseline: TextBaseline.alphabetic,
      child: GestureDetector(
        onTap: _toggleExpanded,
        child: Text(
          linkText,
          style: linkStyle,
        ),
      ),
    );

    // リンクボタンの幅を計算
    final linkPainter = TextPainter(
      text: TextSpan(
        text: linkText,
        style: linkStyle,
      ),
      textDirection: TextDirection.ltr,
    );
    linkPainter.layout();
    final linkWidth = linkPainter.width;

    // テキストを切り詰める位置を計算
    final textSpan = TextSpan(
      text: widget.text,
      style: textStyle,
    );

    final textPainter = TextPainter(
      text: textSpan,
      maxLines: widget.maxLines,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout(maxWidth: maxWidth - linkWidth);

    // 切り詰められたテキストを取得
    final endOffset = textPainter.getPositionForOffset(
      Offset(maxWidth - linkWidth, textPainter.height),
    ).offset;

    // テキストを切り詰める（末尾の空白を削除）
    String truncatedText = widget.text.substring(0, endOffset).trimRight();

    // さらに余裕を持たせるため、最後の単語を削除
    final words = truncatedText.split(' ');
    if (words.length > 1) {
      truncatedText = words.sublist(0, words.length - 1).join(' ');
    }

    return [
      TextSpan(text: truncatedText),
      linkTextSpan,
    ];
  }

  /// 展開/折りたたみ状態をトグル
  void _toggleExpanded() {
    final newValue = !_isExpanded;
    setState(() {
      _isExpanded = newValue;
    });
    // コントローラーがある場合は同期
    if (widget.controller != null && widget.controller!.isExpanded != newValue) {
      widget.controller!.isExpanded = newValue;
    }
    // コールバックを呼び出す
    widget.onExpandChanged?.call(newValue);
  }
}
