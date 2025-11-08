import 'package:flutter/material.dart';

void main() {
  runApp(const MyFlashcardsApp());
}

class MyFlashcardsApp extends StatelessWidget {
  const MyFlashcardsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flashcards Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      home: const FlashcardsPage(),
    );
  }
}

class Flashcard {
  String question;
  String answer;
  bool learned;

  Flashcard(this.question, this.answer, {this.learned = false});
}

class FlashcardsPage extends StatefulWidget {
  const FlashcardsPage({super.key});

  @override
  State<FlashcardsPage> createState() => _FlashcardsPageState();
}

class _FlashcardsPageState extends State<FlashcardsPage> {
  final listKey = GlobalKey<AnimatedListState>();
  List<Flashcard> cards = [];

  @override
  void initState() {
    super.initState();
    _loadInitialCards();
  }

  void _loadInitialCards() {
    cards = [
      Flashcard('What is Flutter?', 'A UI toolkit made by Google.'),
      Flashcard('What language does Flutter use?', 'Dart.'),
      Flashcard('What widget is immutable?', 'StatelessWidget.'),
      Flashcard('Which widget can change state?', 'StatefulWidget.'),
      Flashcard('What manages widget state?', 'The State object.')
    ];
  }

  Future<void> _refresh() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _loadInitialCards();
    });
  }

  void _addNewCard() {
    final newCard = Flashcard('New question?', 'New answer!');
    cards.insert(0, newCard);
    listKey.currentState?.insertItem(0);
  }

  void _removeCard(int index) {
    final removedCard = cards.removeAt(index);
    listKey.currentState?.removeItem(
      index,
      (context, anim) => _buildCard(removedCard, index, anim),
      duration: const Duration(milliseconds: 300),
    );
  }

  int get learnedCount => cards.where((c) => c.learned).length;

  Widget _buildCard(Flashcard card, int index, Animation<double> animation) {
    return SizeTransition(
      sizeFactor: animation,
      child: Dismissible(
        key: ValueKey(card.question),
        direction: DismissDirection.endToStart,
        onDismissed: (_) {
          setState(() {
            card.learned = true;
          });
          _removeCard(index);
        },
        background: Container(
          color: Colors.green,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          child: const Icon(Icons.check, color: Colors.white),
        ),
        child: FlashcardTile(card: card),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewCard,
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              pinned: true,
              expandedHeight: 130,
              flexibleSpace: FlexibleSpaceBar(
                title: Text('Learned: $learnedCount / ${cards.length}'),
                background: Container(color: Colors.teal.shade200),
              ),
            ),
            SliverAnimatedList(
              key: listKey,
              initialItemCount: cards.length,
              itemBuilder: (context, i, anim) => _buildCard(cards[i], i, anim),
            ),
          ],
        ),
      ),
    );
  }
}

class FlashcardTile extends StatefulWidget {
  final Flashcard card;
  const FlashcardTile({super.key, required this.card});

  @override
  State<FlashcardTile> createState() => _FlashcardTileState();
}

class _FlashcardTileState extends State<FlashcardTile> {
  bool showAnswer = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      child: ListTile(
        title: Text(
          showAnswer ? widget.card.answer : widget.card.question,
          style: TextStyle(
            fontSize: 18,
            fontWeight: showAnswer ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        trailing: Icon(showAnswer ? Icons.visibility_off : Icons.visibility),
        onTap: () {
          setState(() => showAnswer = !showAnswer);
        },
      ),
    );
  }
}
