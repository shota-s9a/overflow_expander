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
      title: 'OverflowExpander Example - Phase 6',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const ExamplePage(),
    );
  }
}

class ExamplePage extends StatefulWidget {
  const ExamplePage({super.key});

  @override
  State<ExamplePage> createState() => _ExamplePageState();
}

class _ExamplePageState extends State<ExamplePage> {
  // コントローラーを作成
  final ExpanderController _controller = ExpanderController();

  // コールバックで受け取った状態変更のログ
  final List<String> _callbackLogs = [];

  // 長いテキスト（オーバーフローする）
  static const String longText = '''
Flutterは、Googleが開発したオープンソースのUIツールキットで、単一のコードベースからモバイル、Web、デスクトップ向けのネイティブにコンパイルされた美しいアプリケーションを構築することができます。Flutterは、高速な開発、表現力豊かで柔軟なUI、ネイティブパフォーマンスを特徴としています。Dartプログラミング言語を使用し、豊富なウィジェットとツールを提供することで、開発者は素晴らしいユーザー体験を簡単に作成できます。
  ''';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onExpandChanged(bool isExpanded) {
    final now = DateTime.now();
    final timeStr = '${now.hour}:${now.minute}:${now.second}';
    setState(() {
      _callbackLogs.insert(0, '[$timeStr] ${isExpanded ? "展開" : "折りたたみ"}');
      // 最大5件のログを保持
      if (_callbackLogs.length > 5) {
        _callbackLogs.removeLast();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('OverflowExpander - Phase 6'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // サンプル1: コールバック使用
          _buildSection(
            title: '【サンプル1】コールバックで状態変更を検知',
            description: 'onExpandChangedで状態変更をログに記録',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OverflowExpander(
                  text: longText,
                  onExpandChanged: _onExpandChanged,
                ),
                const SizedBox(height: 16),
                // ログ表示
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'コールバックログ:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      if (_callbackLogs.isEmpty)
                        Text(
                          '(テキストをタップして状態を変更してください)',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontStyle: FontStyle.italic,
                          ),
                        )
                      else
                        ..._callbackLogs.map((log) => Text(log)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // サンプル2: コントローラー + コールバック
          _buildSection(
            title: '【サンプル2】コントローラー + コールバック',
            description: '両方を組み合わせて使用',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OverflowExpander(
                  text: longText,
                  controller: _controller,
                  showLink: false,  // 内蔵テキストボタンを非表示にして外部ボタンのみ使用
                  onExpandChanged: (isExpanded) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isExpanded ? 'テキストが展開されました' : 'テキストが折りたたまれました',
                        ),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                // 状態に応じて1つのボタンを表示
                ListenableBuilder(
                  listenable: _controller,
                  builder: (context, child) {
                    return ElevatedButton(
                      onPressed: () => _controller.toggle(),
                      child: Text(_controller.isExpanded ? '折りたたみ' : '展開'),
                    );
                  },
                ),
              ],
            ),
          ),

          // 説明
          const SizedBox(height: 16),
          Card(
            color: Colors.blue.shade50,
            child: const Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'フェーズ6の実装内容',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text('✓ onExpandChangedコールバック（ValueChanged<bool>?）'),
                  Text('✓ 状態変更時に任意の処理を実行可能'),
                  Text('✓ アナリティクス送信などのユースケース'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required String description,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          description,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: child,
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
