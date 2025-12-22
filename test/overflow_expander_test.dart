import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:overflow_expander/overflow_expander.dart';

void main() {
  group('OverflowExpander Widget Tests', () {
    // 短いテキスト（オーバーフローしない）
    const shortText = 'これは短いテキストです。';

    // 長いテキスト（オーバーフローする）
    const longText =
        'Flutterは、Googleが開発したオープンソースのUIツールキットで、単一のコードベースからモバイル、Web、デスクトップ向けのネイティブにコンパイルされた美しいアプリケーションを構築することができます。'
        'Flutterは、高速な開発、表現力豊かで柔軟なUI、ネイティブパフォーマンスを特徴としています。'
        'Dartプログラミング言語を使用し、豊富なウィジェットとツールを提供することで、開発者は素晴らしいユーザー体験を簡単に作成できます。';

    testWidgets('短いテキストでは「もっとみる」ボタンが表示されない',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16.0),
              child: OverflowExpander(text: shortText),
            ),
          ),
        ),
      );

      // 短いテキストが表示されている
      expect(find.text(shortText), findsOneWidget);

      // 「もっとみる」ボタンが表示されていない
      expect(find.text('もっとみる'), findsNothing);
    });

    testWidgets('長いテキストでは「もっとみる」ボタンが表示される',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              child: OverflowExpander(text: longText),
            ),
          ),
        ),
      );

      // 「もっとみる」ボタンが表示されている
      expect(find.text('... もっとみる'), findsOneWidget);
    });

    testWidgets('タップで展開・折りたたみが動作する', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              child: OverflowExpander(
                text: longText,
                animation: false, // テストではアニメーションを無効化
              ),
            ),
          ),
        ),
      );

      // 初期状態：折りたたみ
      expect(find.text('... もっとみる'), findsOneWidget);
      expect(find.text('閉じる'), findsNothing);

      // 「もっとみる」をタップ
      await tester.tap(find.text('... もっとみる'));
      await tester.pump();

      // 展開後：「閉じる」が表示
      expect(find.text('閉じる'), findsOneWidget);

      // 「閉じる」をタップ
      await tester.tap(find.text('閉じる'));
      await tester.pump();

      // 折りたたみ後：「もっとみる」が再表示
      expect(find.text('... もっとみる'), findsOneWidget);
    });

    testWidgets('カスタムボタンテキストが正しく表示される', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              child: OverflowExpander(
                text: longText,
                expandText: '続きを読む',
                collapseText: '折りたたむ',
                linkPrefix: '>> ',
                animation: false,
              ),
            ),
          ),
        ),
      );

      // カスタムテキストが表示されている
      expect(find.text('>> 続きを読む'), findsOneWidget);

      // タップして展開
      await tester.tap(find.text('>> 続きを読む'));
      await tester.pump();

      // カスタム折りたたみテキストが表示
      expect(find.text('折りたたむ'), findsOneWidget);
    });

    testWidgets('initiallyExpanded: trueで初期状態が展開', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              child: OverflowExpander(
                text: longText,
                initiallyExpanded: true,
                animation: false,
              ),
            ),
          ),
        ),
      );

      // 初期状態で「閉じる」が表示されている
      expect(find.text('閉じる'), findsOneWidget);
      expect(find.text('... もっとみる'), findsNothing);
    });

    testWidgets('separateモードでボタンが別行に表示される', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              child: OverflowExpander(
                text: longText,
                linkPosition: LinkPosition.separate,
                animation: false,
              ),
            ),
          ),
        ),
      );

      // separateモードでは「もっとみる」が単独で表示
      expect(find.text('もっとみる'), findsOneWidget);
    });

    testWidgets('onExpandChangedコールバックが呼ばれる', (WidgetTester tester) async {
      bool? callbackValue;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              child: OverflowExpander(
                text: longText,
                animation: false,
                onExpandChanged: (isExpanded) {
                  callbackValue = isExpanded;
                },
              ),
            ),
          ),
        ),
      );

      // 初期状態ではコールバックは呼ばれていない
      expect(callbackValue, isNull);

      // 展開
      await tester.tap(find.text('... もっとみる'));
      await tester.pump();
      expect(callbackValue, isTrue);

      // 折りたたみ
      await tester.tap(find.text('閉じる'));
      await tester.pump();
      expect(callbackValue, isFalse);
    });

    testWidgets('コントローラーで外部から制御できる', (WidgetTester tester) async {
      final controller = ExpanderController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              child: OverflowExpander(
                text: longText,
                controller: controller,
                animation: false,
              ),
            ),
          ),
        ),
      );

      // 初期状態：折りたたみ
      expect(find.text('... もっとみる'), findsOneWidget);

      // コントローラーで展開
      controller.expand();
      await tester.pump();
      expect(find.text('閉じる'), findsOneWidget);

      // コントローラーで折りたたみ
      controller.collapse();
      await tester.pump();
      expect(find.text('... もっとみる'), findsOneWidget);

      // コントローラーでトグル
      controller.toggle();
      await tester.pump();
      expect(find.text('閉じる'), findsOneWidget);

      controller.dispose();
    });
  });

  group('ExpanderController Unit Tests', () {
    test('初期状態がfalse', () {
      final controller = ExpanderController();
      expect(controller.isExpanded, isFalse);
      controller.dispose();
    });

    test('initiallyExpanded: trueで初期状態がtrue', () {
      final controller = ExpanderController(initiallyExpanded: true);
      expect(controller.isExpanded, isTrue);
      controller.dispose();
    });

    test('expand()で状態がtrueになる', () {
      final controller = ExpanderController();
      controller.expand();
      expect(controller.isExpanded, isTrue);
      controller.dispose();
    });

    test('collapse()で状態がfalseになる', () {
      final controller = ExpanderController(initiallyExpanded: true);
      controller.collapse();
      expect(controller.isExpanded, isFalse);
      controller.dispose();
    });

    test('toggle()で状態が反転する', () {
      final controller = ExpanderController();
      expect(controller.isExpanded, isFalse);

      controller.toggle();
      expect(controller.isExpanded, isTrue);

      controller.toggle();
      expect(controller.isExpanded, isFalse);

      controller.dispose();
    });

    test('リスナーが正しく通知される', () {
      final controller = ExpanderController();
      int notifyCount = 0;

      controller.addListener(() {
        notifyCount++;
      });

      controller.expand();
      expect(notifyCount, 1);

      controller.collapse();
      expect(notifyCount, 2);

      controller.toggle();
      expect(notifyCount, 3);

      // 同じ状態に設定しても通知されない
      controller.isExpanded = true;
      expect(notifyCount, 3);

      controller.dispose();
    });
  });
}
