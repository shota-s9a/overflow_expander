import 'package:flutter/material.dart';
import 'package:overflow_expander/overflow_expander.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OverflowExpander Example - Phase 1',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const ExamplePage(),
    );
  }
}

class ExamplePage extends StatelessWidget {
  const ExamplePage({super.key});

  // 短いテキスト（オーバーフローしない）
  static const String shortText = 'これは短いテキストです。';

  // 長いテキスト（オーバーフローする）
  static const String longText = '''
Flutterは、Googleが開発したオープンソースのUIツールキットで、単一のコードベースからモバイル、Web、デスクトップ向けのネイティブにコンパイルされた美しいアプリケーションを構築することができます。Flutterは、高速な開発、表現力豊かで柔軟なUI、ネイティブパフォーマンスを特徴としています。Dartプログラミング言語を使用し、豊富なウィジェットとツールを提供することで、開発者は素晴らしいユーザー体験を簡単に作成できます。
  ''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('OverflowExpander - Phase 1'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // 短いテキストのサンプル
          const Text(
            '【サンプル1】短いテキスト',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: OverflowExpander(
                text: shortText,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // 長いテキストのサンプル
          const Text(
            '【サンプル2】長いテキスト（オーバーフロー）',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: OverflowExpander(
                text: longText,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // 説明
          Card(
            // color: Colors.blue.shade50,
            child: const Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'フェーズ1の実装内容',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text('✓ 固定3行で折りたたみ'),
                  Text('✓ 「もっとみる」「閉じる」ボタン（固定テキスト）'),
                  Text('✓ クリックで展開・折りたたみ'),
                  Text('✓ アニメーションなし'),
                  Text('✓ インライン配置のみ'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
