import 'package:flutter/material.dart';

void main() {
  runApp(const MainApp());
}

class AppColors {
  static const Color roxo = Color.fromARGB(255, 198, 160, 250);
  static const Color roxoClaro = Color.fromARGB(255, 235, 222, 255);
  static const Color roxoEscuro = Color.fromRGBO(203, 114, 247, 1);
  static const Color rosa = Color.fromARGB(255, 255, 174, 246);
  static const Color roxoBorda = Color.fromARGB(255, 160, 109, 181);
  static const Color branco = Color(0xFFF5F5F5);
  static const Color cinza = Colors.grey;
  static const Color brancoSuave = Colors.white70;
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'To Do MinimaList',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.roxoClaro,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          backgroundColor: AppColors.roxo,
          foregroundColor: Colors.white,
          titleTextStyle: TextStyle(
            fontFamily: 'Helvetica',
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        ),
      ),
      home: const TarefaScreen(),
    );
  }
}

class Tarefa {
  final String id;
  String titulo;
  bool concluida;

  Tarefa({
    required this.id,
    required this.titulo,
    this.concluida = false,
  });
}

class TarefaScreen extends StatefulWidget {
  const TarefaScreen({super.key});

  @override
  State<TarefaScreen> createState() => _TarefaScreen();
}

class _TarefaScreen extends State<TarefaScreen> {
  final List<Tarefa> _tarefas = [
    Tarefa(id: '1', titulo: 'Comprar pão, leite, ovo'),
    Tarefa(id: '2', titulo: 'Responder email dos trabalhos', concluida: true),
    Tarefa(id: '3', titulo: 'Academia ás 18hrs'),
  ];

  final TextEditingController _controller = TextEditingController();

  void _abrirBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: AppColors.cinza,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Text(
                'Nova tarefa',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Oque precisa ser feito?',
                  filled: true,
                  fillColor: AppColors.branco,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: AppColors.roxoBorda,
                      width: 2,
                    ),
                  ),
                ),
                onSubmitted: (_) => _adicionarTarefa(),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _adicionarTarefa,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.rosa,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Adicionar',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _adicionarTarefa() {
    final texto = _controller.text.trim();
    if (texto.isEmpty) return;

    setState(() {
      _tarefas.add(
        Tarefa(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          titulo: texto,
        ),
      );
    });

    _controller.clear();
    Navigator.pop(context);
  }

  void _alternaStatus(String id) {
    setState(() {
      final tarefa = _tarefas.firstWhere((t) => t.id == id);
      tarefa.concluida = !tarefa.concluida;
    });
  }

  void _deletarTarefa(String id) {
    setState(() {
      _tarefas.removeWhere((t) => t.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.roxoClaro,
      appBar: AppBar(
        title: const Text('2D0 MinimaList'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_tarefas.where((t) => !t.concluida).length} pendentes',
                style: const TextStyle(
                  color: AppColors.brancoSuave,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.only(top: 12, bottom: 80),
        itemCount: _tarefas.length,
        itemBuilder: (context, index) {
          final tarefa = _tarefas[index];

          return Dismissible(
            key: UniqueKey(),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => _deletarTarefa(tarefa.id),
            child: Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: Checkbox(
                  value: tarefa.concluida,
                  activeColor: AppColors.rosa,
                  onChanged: (_) => _alternaStatus(tarefa.id),
                ),
                title: Text(
                  tarefa.titulo,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    decoration: tarefa.concluida
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    color: Colors.black87,
                  ),
                ),
                subtitle: Text(
                  tarefa.concluida ? 'Concluida' : 'Pendente',
                  style: TextStyle(
                    fontSize: 12,
                    color: tarefa.concluida
                        ? AppColors.roxoEscuro
                        : AppColors.cinza,
                  ),
                ),
                onTap: () => _alternaStatus(tarefa.id),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirBottomSheet,
        backgroundColor: AppColors.roxoEscuro,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nova Tarefa'),
      ),
    );
  }
}