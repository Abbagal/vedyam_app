import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../chat/chat_view.dart';

/// Explore — a free-form, curiosity-driven discovery space. Voice-first input
/// can be added later (speech_to_text); for now it's a child-safe chat that
/// proactively suggests learning paths via the chatbot's suggestions.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🔭  '),
            Text('Explore', style: AppText.title),
          ],
        ),
      ),
      body: const ChatView(
        greeting:
            "Hi! I'm Sastra 🙏 Curious about gods, heroes, or stories? Ask me "
            "anything and I'll guide you!",
        starters: [
          'Who is Hanuman?',
          'Tell me about Krishna',
          'What is dharma?',
          'A brave story please',
        ],
        context: {'mode': 'explore'},
      ),
    );
  }
}
