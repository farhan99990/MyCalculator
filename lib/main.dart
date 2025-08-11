import 'package:flutter/material.dart';

void main() => runApp(const MyCalculator());

class MyCalculator extends StatelessWidget {
  const MyCalculator({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.deepPurple,
        scaffoldBackgroundColor: const Color(0xFF0B0B0F),
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({Key? key}) : super(key: key);
  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _expression = '';
  String _result = '';

  bool _isOperator(String ch) => ch == '+' || ch == '-' || ch == '*' || ch == '/';

  void _buttonPressed(String buttonText) {
    setState(() {
      if (buttonText == 'C') {
        _expression = '';
        _result = '';
        return;
      }
      if (buttonText == '=') {
        _calculateResult();
        return;
      }

      if ('0123456789.'.contains(buttonText)) {
        if (buttonText == '.') {
          int lastOp = _lastOperatorIndex(_expression);
          final lastNumber = lastOp == -1 ? _expression : _expression.substring(lastOp + 1);
          if (lastNumber.contains('.')) return;
          if (lastNumber.isEmpty) _expression += '0';
        }
        _expression += buttonText;
        return;
      }

      if (_isOperator(buttonText)) {
        if (_expression.isEmpty) {
          if (buttonText == '-') {
            _expression = '-';
          }
          return;
        }
        final lastChar = _expression[_expression.length - 1];
        if (_isOperator(lastChar)) {
          _expression = _expression.substring(0, _expression.length - 1) + buttonText;
        } else {
          _expression += buttonText;
        }
      }
    });
  }

  int _lastOperatorIndex(String s) {
    for (int i = s.length - 1; i >= 0; i--) {
      if (_isOperator(s[i])) return i;
    }
    return -1;
  }

  void _calculateResult() {
    final res = _evaluate(_expression);
    setState(() => _result = res);
  }

  String _evaluate(String expr) {
    try {
      if (expr.isEmpty) return '';
      List<String> tokens = [];
      String number = '';
      for (int i = 0; i < expr.length; i++) {
        final ch = expr[i];
        if ('0123456789.'.contains(ch)) {
          number += ch;
        } else if ('+-*/'.contains(ch)) {
          if (number.isEmpty && ch == '-' && (tokens.isEmpty || _isOperator(tokens.last))) {
            number = '-';
            continue;
          }
          if (number.isEmpty) return 'Error';
          tokens.add(number);
          tokens.add(ch);
          number = '';
        } else {
          return 'Error';
        }
      }
      if (number.isNotEmpty) tokens.add(number);
      if (tokens.isEmpty) return '';

      for (int i = 0; i < tokens.length; i++) {
        if (tokens[i] == '*' || tokens[i] == '/') {
          final left = double.parse(tokens[i - 1]);
          final right = double.parse(tokens[i + 1]);
          double res = tokens[i] == '*' ? left * right : (right == 0 ? double.nan : left / right);
          if (res.isNaN || res.isInfinite) return 'Error';
          tokens.removeAt(i + 1);
          tokens.removeAt(i);
          tokens[i - 1] = res.toString();
          i -= 1;
        }
      }

      double result = double.parse(tokens[0]);
      for (int i = 1; i < tokens.length; i += 2) {
        final op = tokens[i];
        final nextNum = double.parse(tokens[i + 1]);
        if (op == '+') result += nextNum;
        if (op == '-') result -= nextNum;
      }

      return result.toStringAsFixed(6).replaceFirst(RegExp(r'\.?0+$'), '');
    } catch (_) {
      return 'Error';
    }
  }

  Widget _key(String label,
      {Color? bgColor, Color fg = Colors.white, int flex = 1, double textSize = 22}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: AnimatedButton(
          label: label,
          background: bgColor ?? const Color(0xFF1F1B2E),
          foreground: fg,
          textSize: textSize,
          onTap: () => _buttonPressed(label),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final display = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color.fromRGBO(255, 255, 255, 0.02), Color.fromRGBO(255, 255, 255, 0.01)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white),
        boxShadow: [
          BoxShadow(color: Colors.black, blurRadius: 12, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: Text(
              _expression,
              style: const TextStyle(color: Colors.white70, fontSize: 26),
            ),
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
            child: Text(
              _result.isEmpty ? '0' : _result,
              key: ValueKey<String>(_result),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 44,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ],
      ),
    );

    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFF06060A),
        appBar: AppBar(
          title: const Text('My Calculator'),
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            children: [
              display,
              const SizedBox(height: 22),
              Flexible(
                child: Column(
                  children: [
                    Row(children: [
                      _key('7'),
                      _key('8'),
                      _key('9'),
                      _key('/', bgColor: Colors.deepPurple.shade700),
                    ]),
                    Row(children: [
                      _key('4'),
                      _key('5'),
                      _key('6'),
                      _key('*', bgColor: Colors.deepPurple.shade700),
                    ]),
                    Row(children: [
                      _key('1'),
                      _key('2'),
                      _key('3'),
                      _key('-', bgColor: Colors.deepPurple.shade700),
                    ]),
                    Row(children: [
                      _key('0'),
                      _key('.'),
                      _key('C', bgColor: Colors.redAccent, textSize: 20),
                      _key('+', bgColor: Colors.deepPurple.shade700),
                    ]),

                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6.0),
                          child: AnimatedButton(
                            label: '=',
                            background: Colors.greenAccent.shade700,
                            foreground: Colors.black,
                            textSize: 26,
                            onTap: () => _buttonPressed('='),
                            height: 68,
                            radius: 14,
                          ),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 6),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AnimatedButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final Color background;
  final Color foreground;
  final double textSize;
  final double? height;
  final double radius;
  const AnimatedButton({
    Key? key,
    required this.label,
    required this.onTap,
    required this.background,
    required this.foreground,
    required this.textSize,
    this.height,
    this.radius = 12,
  }) : super(key: key);

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<AnimatedButton> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) {
    final h = widget.height ?? 64.0;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: h,
        decoration: BoxDecoration(
          color: widget.background,
          borderRadius: BorderRadius.circular(widget.radius),
          boxShadow: _pressed
              ? [
            BoxShadow(color: Colors.black, blurRadius: 6, offset: const Offset(0, 3)),
          ]
              : [
            BoxShadow(color: Colors.black, blurRadius: 12, offset: const Offset(0, 8)),
          ],
          border: Border.all(color: Colors.black12),
        ),
        child: Center(
          child: Text(
            widget.label,
            style: TextStyle(
              color: widget.foreground,
              fontSize: widget.textSize,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
