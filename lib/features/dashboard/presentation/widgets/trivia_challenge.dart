import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class TriviaQuestion {
  final String question;
  final List<String> options;
  final int correctOptionIndex;
  final String explanation;

  const TriviaQuestion({
    required this.question,
    required this.options,
    required this.correctOptionIndex,
    required this.explanation,
  });
}

class TriviaChallenge extends StatefulWidget {
  const TriviaChallenge({super.key});

  @override
  State<TriviaChallenge> createState() => _TriviaChallengeState();
}

class _TriviaChallengeState extends State<TriviaChallenge> {
  int _currentQuestionIndex = 0;
  int _selectedOptionIndex = -1;
  bool _hasAnswered = false;

  static const List<TriviaQuestion> _questions = [
    TriviaQuestion(
      question: '¿Cuál es la capital minera del Perú, ubicada a más de 4,300 metros sobre el nivel del mar?',
      options: ['Oroya', 'Cerro de Pasco', 'Huancavelica', 'Puno'],
      correctOptionIndex: 1,
      explanation: '¡Exacto! Cerro de Pasco es históricamente reconocida como la "Capital Minera del Perú" y es una de las ciudades más altas del mundo.',
    ),
    TriviaQuestion(
      question: '¿Qué danza tradicional de Pasco fue declarada Patrimonio Cultural de la Nación?',
      options: ['La Chonguinada Pasqueña', 'La Marinera Limeña', 'El Huaylas', 'La Diablada'],
      correctOptionIndex: 0,
      explanation: '¡Excelente! La Chonguinada Pasqueña es una festividad tradicional que satiriza los minués coloniales españoles, declarada Patrimonio Cultural.',
    ),
    TriviaQuestion(
      question: '¿De qué material mitológico está hecho el toro de la leyenda de la Laguna de Patarcocha?',
      options: ['Toro de Plata', 'Toro de Oro y Fuego', 'Toro de Bronce', 'Toro de Cristal'],
      correctOptionIndex: 1,
      explanation: '¡Así es! La mitología popular narra la existencia de un imponente toro negro con cuernos de oro y fuego que emerge de la laguna.',
    ),
    TriviaQuestion(
      question: '¿Cuál es el santuario nacional rocoso más famoso de Pasco?',
      options: ['Santuario de Ampay', 'Santuario de Huayllay', 'Santuario de Mangumarca', 'Santuario de Chacamarca'],
      correctOptionIndex: 1,
      explanation: '¡Correcto! El Bosque de Piedras de Huayllay, en Pasco, es una de las maravillas rocosas naturales más imponentes y turísticas del país.',
    ),
  ];

  void _onOptionSelected(int index) {
    if (_hasAnswered) return;
    setState(() {
      _selectedOptionIndex = index;
      _hasAnswered = true;
    });
  }

  void _nextQuestion() {
    setState(() {
      _currentQuestionIndex = (_currentQuestionIndex + 1) % _questions.length;
      _selectedOptionIndex = -1;
      _hasAnswered = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final trivia = _questions[_currentQuestionIndex];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).dividerColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x04000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.tealMedium.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.emoji_events_rounded,
                      color: AppColors.tealMedium,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'RETO CULTURAL PASCO',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.tealLight : AppColors.tealPrimary,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Desafía tus conocimientos',
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Pregunta ${_currentQuestionIndex + 1}/${_questions.length}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.white.withValues(alpha: 0.8) : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            trivia.question,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.titleLarge?.color,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          
          // Options list
          Column(
            children: List.generate(trivia.options.length, (index) {
              final optionText = trivia.options[index];
              final isCorrect = index == trivia.correctOptionIndex;
              final isSelected = index == _selectedOptionIndex;
              
              Color btnColor = isDark ? const Color(0xFF1E293B) : Colors.white;
              Color borderColor = Theme.of(context).dividerColor;
              Color textColor = Theme.of(context).textTheme.titleLarge?.color ?? AppColors.slateDark;
              Widget? trailingIcon;

              if (_hasAnswered) {
                if (isCorrect) {
                  btnColor = const Color(0xFF0F766E).withValues(alpha: 0.15);
                  borderColor = const Color(0xFF0F766E);
                  textColor = isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0F766E);
                  trailingIcon = const Icon(Icons.check_circle_rounded, color: Colors.green, size: 20);
                } else if (isSelected) {
                  btnColor = const Color(0xFF991B1B).withValues(alpha: 0.15);
                  borderColor = const Color(0xFF991B1B);
                  textColor = isDark ? const Color(0xFFF87171) : const Color(0xFF991B1B);
                  trailingIcon = const Icon(Icons.cancel_rounded, color: Colors.red, size: 20);
                } else {
                  btnColor = isDark ? const Color(0xFF1E293B).withValues(alpha: 0.5) : Colors.grey.shade50;
                  textColor = isDark ? Colors.white30 : Colors.grey.shade400;
                }
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: InkWell(
                  onTap: () => _onOptionSelected(index),
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(
                      color: btnColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor, width: 1.5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            optionText,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isSelected || (isCorrect && _hasAnswered) ? FontWeight.bold : FontWeight.w500,
                              color: textColor,
                            ),
                          ),
                        ),
                        trailingIcon ?? const SizedBox.shrink(),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
          
          // Explanation Area
          if (_hasAnswered) ...[
            const SizedBox(height: 16),
            AnimatedOpacity(
              opacity: _hasAnswered ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.tealMedium.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.tealMedium.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.info_outline_rounded, color: AppColors.tealMedium, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          '¿Sabías qué?',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.tealLight : AppColors.tealPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      trivia.explanation,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? AppColors.white.withValues(alpha: 0.8) : AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _nextQuestion,
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: const Text('Siguiente Pregunta'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
