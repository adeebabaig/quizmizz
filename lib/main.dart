import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const QuizMizzApp());
}

class QuizMizzApp extends StatefulWidget {
  const QuizMizzApp({super.key});

  @override
  State<QuizMizzApp> createState() => _QuizMizzAppState();
}

class _QuizMizzAppState extends State<QuizMizzApp> {
  bool _isDarkMode = true; 

  void toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuizMizz',
      debugShowCheckedModeBanner: false,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF4F46E5),
          secondary: Color(0xFF10B981),
          surface: Colors.white,
        ),
        fontFamily: 'Segoe UI',
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A), 
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF6366F1),
          secondary: Color(0xFF10B981),
          surface: Color(0xFF1E293B),
        ),
        fontFamily: 'Segoe UI',
        useMaterial3: true,
      ),
      home: SplashScreen(toggleTheme: toggleTheme, isDarkMode: _isDarkMode),
    );
  }
}

// --- DATA MODELS ---
class Flashcard {
  String question;
  String answer;

  Flashcard({required this.question, required this.answer});

  Map<String, dynamic> toJson() => {'question': question, 'answer': answer};
  factory Flashcard.fromJson(Map<String, dynamic> json) =>
      Flashcard(question: json['question'], answer: json['answer']);
}

class Deck {
  String id;
  String title;
  IconData icon;
  List<Flashcard> cards;

  Deck({required this.id, required this.title, required this.icon, required this.cards});

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'iconCode': icon.codePoint,
        'cards': cards.map((c) => c.toJson()).toList(),
      };

  factory Deck.fromJson(Map<String, dynamic> json) {
    var cardList = json['cards'] as List;
    return Deck(
      id: json['id'],
      title: json['title'],
      icon: IconData(json['iconCode'], fontFamily: 'MaterialIcons'),
      cards: cardList.map((c) => Flashcard.fromJson(c)).toList(),
    );
  }
}

// --- NEW DECENT SPLASH SCREEN ---
class SplashScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDarkMode;
  const SplashScreen({super.key, required this.toggleTheme, required this.isDarkMode});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_animationController);
    
    _animationController.forward();

    Timer(const Duration(milliseconds: 2200), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => DashboardScreen(
            toggleTheme: widget.toggleTheme,
            isDarkMode: widget.isDarkMode,
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4F46E5), // Premium Indigo Base
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.quiz_rounded, 
                  size: 80, 
                  color: Colors.white
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'QuizMizz',
                style: TextStyle(
                  fontSize: 36, 
                  fontWeight: FontWeight.bold, 
                  color: Colors.white,
                  letterSpacing: 1.5
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Learn & Remember Instantly',
                style: TextStyle(
                  fontSize: 16, 
                  color: Colors.white.withOpacity(0.7), 
                  letterSpacing: 0.5
                ),
              ),
              const SizedBox(height: 48),
              const SizedBox(
                width: 120,
                child: LinearProgressIndicator(
                  color: Colors.white, 
                  backgroundColor: Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- STUDY DASHBOARD SCREEN ---
class DashboardScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDarkMode;
  const DashboardScreen({super.key, required this.toggleTheme, required this.isDarkMode});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Deck> _decks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDecksData();
  }

  Future<void> _loadDecksData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? cachedData = prefs.getString('flashcard_decks');

    if (cachedData != null) {
      final List<dynamic> decoded = jsonDecode(cachedData);
      setState(() {
        _decks = decoded.map((d) => Deck.fromJson(d)).toList();
        _isLoading = false;
      });
    } else {
      setState(() {
        _decks = [
          Deck(id: '1', title: 'General Trivia', icon: Icons.lightbulb_outline, cards: [
            Flashcard(question: 'What is the capital of France?', answer: 'Paris'),
            Flashcard(question: 'Which planet is known as the Red Planet?', answer: 'Mars'),
            Flashcard(question: 'How many continents are there on Earth?', answer: '7'),
          ]),
          Deck(id: '2', title: 'Computer Science Basics', icon: Icons.computer, cards: [
            Flashcard(question: 'What does HTTP stand for?', answer: 'HyperText Transfer Protocol'),
            Flashcard(question: 'What is recursion?', answer: 'A process where a function calls itself to solve a smaller problem.'),
          ]),
        ];
        _isLoading = false;
      });
      _saveDecksToStorage();
    }
  }

  Future<void> _saveDecksToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(_decks.map((d) => d.toJson()).toList());
    await prefs.setString('flashcard_decks', encoded);
  }

  void _createNewDeckDialog() {
    final titleController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Create New Deck', style: TextStyle(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: titleController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Deck Title',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.trim().isEmpty) return;
              setState(() {
                _decks.add(Deck(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleController.text.trim(),
                  icon: Icons.style_outlined,
                  cards: [],
                ));
              });
              _saveDecksToStorage();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary, 
              foregroundColor: Colors.white
            ),
            child: const Text('Create'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('QuizMizz Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            onPressed: widget.toggleTheme,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primary))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your Quiz Decks',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _decks.isEmpty
                    ? const Center(child: Text('No decks created yet. Tap below to make one!'))
                    : ListView.builder(
                        itemCount: _decks.length,
                        itemBuilder: (context, index) {
                          final deck = _decks[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E293B) : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isDark ? const Color(0xFF334155) : Colors.grey.shade200,
                              ),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              leading: CircleAvatar(
                                backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                child: Icon(deck.icon, color: Theme.of(context).colorScheme.primary),
                              ),
                              title: Text(
                                deck.title,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              subtitle: Text('${deck.cards.length} Cards'),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => FlashcardQuizScreen(deck: deck)),
                                );
                                _saveDecksToStorage();
                                setState(() {});
                              },
                            ),
                          );
                        },
                      ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createNewDeckDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Deck', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}

// --- QUIZ ENGINE SCREEN ---
class FlashcardQuizScreen extends StatefulWidget {
  final Deck deck;
  const FlashcardQuizScreen({super.key, required this.deck});

  @override
  State<FlashcardQuizScreen> createState() => _FlashcardQuizScreenState();
}

class _FlashcardQuizScreenState extends State<FlashcardQuizScreen> {
  int currentIndex = 0;
  bool isShowingAnswer = false;

  void _showAddEditDialog({Flashcard? cardToEdit}) {
    final bool isEditing = cardToEdit != null;
    final qController = TextEditingController(text: isEditing ? cardToEdit.question : '');
    final aController = TextEditingController(text: isEditing ? cardToEdit.answer : '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(isEditing ? 'Edit Flashcard' : 'Add Flashcard'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qController, 
              decoration: const InputDecoration(labelText: 'Question', border: OutlineInputBorder()), 
              maxLines: 2
            ),
            const SizedBox(height: 14),
            TextField(
              controller: aController, 
              decoration: const InputDecoration(labelText: 'Answer', border: OutlineInputBorder()), 
              maxLines: 2
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (qController.text.trim().isEmpty || aController.text.trim().isEmpty) return;
              setState(() {
                if (isEditing) {
                  cardToEdit.question = qController.text.trim();
                  cardToEdit.answer = aController.text.trim();
                } else {
                  widget.deck.cards.add(Flashcard(question: qController.text.trim(), answer: aController.text.trim()));
                  currentIndex = widget.deck.cards.length - 1;
                }
                isShowingAnswer = false;
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary, 
              foregroundColor: Colors.white
            ),
            child: const Text('Save'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cards = widget.deck.cards;
    final hasCards = cards.isNotEmpty;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deck.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          if (hasCards)
            IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _showAddEditDialog(cardToEdit: cards[currentIndex])),
          if (hasCards)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () {
                setState(() {
                  cards.removeAt(currentIndex);
                  if (currentIndex >= cards.length && cards.isNotEmpty) {
                    currentIndex = cards.length - 1;
                  }
                  isShowingAnswer = false;
                });
              },
            ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: hasCards
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Card ${currentIndex + 1} of ${cards.length}',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () => setState(() => isShowingAnswer = !isShowingAnswer),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Container(
                          key: ValueKey<bool>(isShowingAnswer),
                          width: double.infinity,
                          height: 300,
                          decoration: BoxDecoration(
                            color: isShowingAnswer 
                                ? (isDark ? const Color(0xFF1E3A8A) : const Color(0xFFE0E7FF))
                                : (isDark ? const Color(0xFF1E293B) : Colors.white),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isShowingAnswer ? Theme.of(context).colorScheme.primary : (isDark ? const Color(0xFF334155) : Colors.grey.shade300),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
                            ]
                          ),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.all(24),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  isShowingAnswer ? 'ANSWER' : 'QUESTION',
                                  style: TextStyle(
                                    fontSize: 12, 
                                    fontWeight: FontWeight.bold, 
                                    letterSpacing: 1.0,
                                    color: isShowingAnswer ? Theme.of(context).colorScheme.primary : Colors.grey
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  isShowingAnswer ? cards[currentIndex].answer : cards[currentIndex].question,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton.icon(
                      onPressed: () => setState(() => isShowingAnswer = !isShowingAnswer),
                      icon: Icon(Icons.flip, color: Theme.of(context).colorScheme.primary),
                      label: Text(isShowingAnswer ? 'Show Question' : 'Tap to Flip / Reveal Answer', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setState(() {
                              isShowingAnswer = false;
                              currentIndex = currentIndex > 0 ? currentIndex - 1 : cards.length - 1;
                            }),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Previous'),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => setState(() {
                              isShowingAnswer = false;
                              currentIndex = currentIndex < cards.length - 1 ? currentIndex + 1 : 0;
                            }),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Next'),
                          ),
                        ),
                      ],
                    )
                  ],
                )
              : const Text('No cards loaded. Tap + to add a card.', style: TextStyle(fontSize: 16, color: Colors.grey)),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}