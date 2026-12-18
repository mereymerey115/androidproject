import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/flora_store.dart';
import '../widgets/common.dart';

class GreetingCardScreen extends StatelessWidget {
  const GreetingCardScreen({super.key});

  static const cards = [
    'With Love',
    'Happy Birthday',
    'Thank You',
    'Just Because',
    'None',
  ];

  String decoration(String card) {
    switch (card) {
      case 'With Love':
        return '❀  ♡  ❀';
      case 'Happy Birthday':
        return '✧  🌷  ✧';
      case 'Thank You':
        return '♡  🌼  ♡';
      default:
        return '🦋  ❀  🦋';
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FloraStore>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your greeting card'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 550,
            ),

            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.stretch,

              children: [
                const Text(
                  'A little note, a lot of love',

                  style: TextStyle(
                    fontSize: 28,
                    fontFamily: 'serif',
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 18),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,

                  children: cards.map((card) {
                    return ChoiceChip(
                      label: Text(card),

                      selected: store.card == card,

                      onSelected: (_) {
                        store.customize(newCard: card);
                      },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 20),

                if (store.card != 'None') ...[
                  AnimatedContainer(
                    duration: const Duration(
                      milliseconds: 300,
                    ),

                    padding: const EdgeInsets.all(30),

                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: store.card ==
                            'Happy Birthday'
                            ? const [
                          Color(0xFFFFF1B8),
                          Color(0xFFF8D9E5),
                        ]
                            : store.card == 'Thank You'
                            ? const [
                          Color(0xFFE4EED4),
                          Color(0xFFFFF9F3),
                        ]
                            : const [
                          Color(0xFFF7E0E9),
                          Color(0xFFFFF5F8),
                        ],
                      ),

                      borderRadius:
                      BorderRadius.circular(24),

                      border: Border.all(
                        color: const Color(0xFFD6A5B9),
                      ),
                    ),

                    child: Column(
                      children: [
                        Text(
                          decoration(store.card),

                          style: const TextStyle(
                            color: Color(0xFFAB6D89),
                            fontSize: 28,
                          ),
                        ),

                        const SizedBox(height: 14),

                        Text(
                          store.card,

                          style: const TextStyle(
                            fontSize: 29,
                            fontFamily: 'serif',
                            fontStyle: FontStyle.italic,
                            color: Color(0xFF8E506F),
                          ),

                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 18),

                        Text(
                          store.message.isEmpty
                              ? 'Your personal message goes here'
                              : store.message,

                          textAlign: TextAlign.center,

                          style: const TextStyle(
                            color: Color(0xFF815D6E),
                            fontSize: 17,
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 20),

                        const SizedBox(
                          height: 100,
                          child: FloraArt(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  TextFormField(
                    initialValue: store.message,

                    maxLines: 4,
                    maxLength: 180,

                    onChanged: (value) {
                      store.customize(
                        newMessage: value,
                      );
                    },

                    decoration: const InputDecoration(
                      labelText: 'Your message',
                      hintText:
                      'You make my world bloom...',
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Save greeting card'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}