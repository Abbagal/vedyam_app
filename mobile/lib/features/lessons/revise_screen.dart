import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../chat/chat_view.dart';

/// Revise phase — an interactive chatbot that summarises the section and
/// answers the child's "why / how / what" questions before the quiz.
class ReviseScreen extends StatelessWidget {
  const ReviseScreen(
      {super.key, required this.courseId, required this.courseTitle});
  final int courseId;
  final String courseTitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Revise · $courseTitle', style: AppText.title)),
      body: ChatView(
        greeting:
            "Let's revise $courseTitle together! 🌟 Ask me 'why', 'how', or "
            "'what' about anything you learned.",
        starters: const [
          'Summarise this for me',
          'Why is this important?',
          'Give me an example',
        ],
        context: {'topic': courseTitle, 'mode': 'revise'},
      ),
    );
  }
}
