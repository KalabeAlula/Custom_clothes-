import 'package:flutter/material.dart';
import '../text/animated_text_widget.dart';

class HeroSection extends StatelessWidget {
  final List<String> animatedWords;

  const HeroSection({Key? key, required this.animatedWords}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          SizedBox(height: MediaQuery.of(context).size.height * 0.2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Wear Your ',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 239, 154, 154),
                  fontFamily: 'Mona Sans',
                ),
              ),
              AnimatedTextWidget(
                words: animatedWords,
                textStyle: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Mona Sans',
                  color: Color.fromARGB(255, 239, 154, 154),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            "Express Your Mind, Culture, Team.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              color: Colors.red[200],
              fontFamily: 'Mona Sans',
              height: 1.4,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            "Whatever is on your mind, we'll make sure you can wear it.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              color: Colors.red[200],
              fontFamily: 'Mona Sans',
              height: 1.4,
            ),
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }
}
