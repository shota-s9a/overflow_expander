import 'package:flutter/material.dart';

/// フェーズ1: 最小限の動くバージョン（MVP）
///
/// - 固定3行で折りたたみ
/// - 「もっとみる」「閉じる」ボタン（固定テキスト）
/// - クリックで展開・折りたたみ
/// - アニメーションなし
/// - インライン配置のみ
class OverflowExpander extends StatefulWidget {
  /// 表示するテキスト
  final String text;

  const OverflowExpander({
    super.key,
    required this.text,
  });

  @override
  State<OverflowExpander> createState() => _OverflowExpanderState();
}

class _OverflowExpanderState extends State<OverflowExpander> {
  /// 展開状態を管理するフラグ
  bool _isExpanded = false;

  /// 折りたたみ時の最大行数（フェーズ1では固定）
  static const int _maxLines = 3;

  /// 「もっとみる」のテキスト
  static const String _expandText = 'もっとみる';

  /// 「閉じる」のテキスト
  static const String _collapseText = '閉じる';

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // テキストが_maxLinesを超えるかどうかをチェック
        final textSpan = TextSpan(
          text: widget.text,
          style: DefaultTextStyle.of(context).style,
        );

        final textPainter = TextPainter(
          text: textSpan,
          maxLines: _maxLines,
          textDirection: TextDirection.ltr,
        );

        textPainter.layout(maxWidth: constraints.maxWidth);

        // テキストが切り捨てられているかチェック
        final isOverflowing = textPainter.didExceedMaxLines;

        // オーバーフローしていない場合は、通常のTextウィジェットを返す
        if (!isOverflowing) {
          return Text(widget.text);
        }

        // オーバーフローしている場合は、展開/折りたたみ機能を提供
        return RichText(
          text: TextSpan(
            style: DefaultTextStyle.of(context).style,
            children: [
              if (_isExpanded)
                // 展開時：全テキスト + 閉じるボタン
                ...[
                  TextSpan(text: widget.text),
                  const TextSpan(text: ' '),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: GestureDetector(
                      onTap: _toggleExpanded,
                      child: Text(
                        _collapseText,
                        style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ]
              else
                // 折りたたみ時：切り詰めたテキスト + もっとみるボタン
                ..._buildCollapsedTextSpans(
                  context,
                  constraints.maxWidth,
                ),
            ],
          ),
        );
      },
    );
  }

  /// 折りたたみ時のTextSpanリストを構築
  List<InlineSpan> _buildCollapsedTextSpans(
    BuildContext context,
    double maxWidth,
  ) {
    final linkText = '... $_expandText';

    // リンクボタンのTextSpan
    final linkTextSpan = WidgetSpan(
      alignment: PlaceholderAlignment.baseline,
      baseline: TextBaseline.alphabetic,
      child: GestureDetector(
        onTap: _toggleExpanded,
        child: Text(
          linkText,
          style: TextStyle(
            color: Colors.blue,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );

    // リンクボタンの幅を計算
    final linkPainter = TextPainter(
      text: TextSpan(
        text: linkText,
        style: DefaultTextStyle.of(context).style.copyWith(
          color: Colors.blue,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    linkPainter.layout();
    final linkWidth = linkPainter.width;

    // テキストを切り詰める位置を計算
    final textStyle = DefaultTextStyle.of(context).style;
    final textSpan = TextSpan(
      text: widget.text,
      style: textStyle,
    );

    final textPainter = TextPainter(
      text: textSpan,
      maxLines: _maxLines,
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
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }
}
