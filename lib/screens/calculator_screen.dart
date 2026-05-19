import 'package:flutter/material.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _display = '';
  String _expression = '';
  bool _justEvaluated = false;

  static const List<Map<String, dynamic>> _buttons = [
    {'label': 'C', 'type': 'action'},
    {'label': '%', 'type': 'operator'},
    {'label': '/', 'type': 'operator'},
    {'label': '<-', 'type': 'action'},
    {'label': '7', 'type': 'number'},
    {'label': '8', 'type': 'number'},
    {'label': '9', 'type': 'number'},
    {'label': '*', 'type': 'operator'},
    {'label': '4', 'type': 'number'},
    {'label': '5', 'type': 'number'},
    {'label': '6', 'type': 'number'},
    {'label': '-', 'type': 'operator'},
    {'label': '1', 'type': 'number'},
    {'label': '2', 'type': 'number'},
    {'label': '3', 'type': 'number'},
    {'label': '+', 'type': 'operator'},
    {'label': '+/-', 'type': 'action'},
    {'label': '0', 'type': 'number'},
    {'label': '.', 'type': 'number'},
    {'label': '=', 'type': 'equals'},
  ];

  void _onButtonPressed(String label) {
    setState(() {
      if (label == 'C') {
        _display = '';
        _expression = '';
        _justEvaluated = false;
      } else if (label == '<-') {
        if (_display.isNotEmpty) {
          _display = _display.substring(0, _display.length - 1);
          if (_expression.isNotEmpty) {
            _expression = _expression.substring(0, _expression.length - 1);
          }
        }
        _justEvaluated = false;
      } else if (label == '+/-') {
        if (_display.isNotEmpty && _display != '0') {
          if (_display.startsWith('-')) {
            _display = _display.substring(1);
          } else {
            _display = '-$_display';
          }
          _expression = _display;
        }
      } else if (label == '=') {
        if (_expression.isNotEmpty) {
          try {
            final result = _evaluate(_expression);
            _display = _formatResult(result);
            _expression = _display;
            _justEvaluated = true;
          } catch (_) {
            _display = 'Error';
            _expression = '';
            _justEvaluated = false;
          }
        }
      } else if ('+-*/'.contains(label) || label == '%') {
        if (_justEvaluated) {
          _expression = _display + label;
          _display = _display + label;
          _justEvaluated = false;
        } else if (_expression.isNotEmpty) {
          final lastChar = _expression[_expression.length - 1];
          if ('+-*/%'.contains(lastChar)) {
            _expression = _expression.substring(0, _expression.length - 1) + label;
            _display = _display.substring(0, _display.length - 1) + label;
          } else {
            _expression += label;
            _display += label;
          }
        }
      } else {
        if (_justEvaluated) {
          _display = label;
          _expression = label;
          _justEvaluated = false;
        } else {
          if (label == '.') {
            final parts = _expression.split(RegExp(r'[\+\-\*\/\%]'));
            final currentNumber = parts.last;
            if (currentNumber.contains('.')) return;
          }
          _display += label;
          _expression += label;
        }
      }
    });
  }

  double _evaluate(String expr) {
    String processed = expr.replaceAllMapped(
      RegExp(r'(\d+\.?\d*)%'),
      (m) => '(${m.group(1)}/100)',
    );
    return _parseExpression(processed);
  }

  double _parseExpression(String expr) {
    expr = expr.trim();
    if (expr.isEmpty) throw Exception('Empty expression');

    int depth = 0;
    int lastAddSub = -1;
    for (int i = expr.length - 1; i >= 0; i--) {
      final ch = expr[i];
      if (ch == ')') depth++;
      if (ch == '(') depth--;
      if (depth == 0 && (ch == '+' || ch == '-') && i > 0) {
        lastAddSub = i;
        break;
      }
    }

    if (lastAddSub > 0) {
      final left = _parseExpression(expr.substring(0, lastAddSub));
      final op = expr[lastAddSub];
      final right = _parseExpression(expr.substring(lastAddSub + 1));
      return op == '+' ? left + right : left - right;
    }

    depth = 0;
    int lastMulDiv = -1;
    for (int i = expr.length - 1; i >= 0; i--) {
      final ch = expr[i];
      if (ch == ')') depth++;
      if (ch == '(') depth--;
      if (depth == 0 && (ch == '*' || ch == '/') && i > 0) {
        lastMulDiv = i;
        break;
      }
    }

    if (lastMulDiv > 0) {
      final left = _parseExpression(expr.substring(0, lastMulDiv));
      final op = expr[lastMulDiv];
      final right = _parseExpression(expr.substring(lastMulDiv + 1));
      if (op == '/' && right == 0) throw Exception('Division by zero');
      return op == '*' ? left * right : left / right;
    }

    if (expr.startsWith('(') && expr.endsWith(')')) {
      return _parseExpression(expr.substring(1, expr.length - 1));
    }

    if (expr.startsWith('-')) {
      return -_parseExpression(expr.substring(1));
    }

    return double.parse(expr);
  }

  String _formatResult(double value) {
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    String result = value.toStringAsFixed(10);
    result = result.replaceAll(RegExp(r'0+$'), '');
    result = result.replaceAll(RegExp(r'\.$'), '');
    return result;
  }

  Color _buttonColor(String type) {
    switch (type) {
      case 'equals':
        return const Color(0xFF2196F3);
      case 'operator':
        return const Color(0xFFE3F2FD);
      case 'action':
        return const Color(0xFFFFF3E0);
      default:
        return Colors.white;
    }
  }

  Color _buttonTextColor(String type) {
    switch (type) {
      case 'equals':
        return Colors.white;
      case 'operator':
        return const Color(0xFF1565C0);
      case 'action':
        return const Color(0xFFE65100);
      default:
        return const Color(0xFF212121);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Calculator'),
        centerTitle: true,
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Display Card
                Card(
                  color: const Color(0xFF1A237E),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 24,
                    ),
                    alignment: Alignment.centerRight,
                    child: Text(
                      _display.isEmpty ? '0' : _display,
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w300,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Buttons Grid
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 4,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.1,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      for (final btn in _buttons)
                        _CalcButton(
                          label: btn['label'] as String,
                          bgColor: _buttonColor(btn['type'] as String),
                          textColor: _buttonTextColor(btn['type'] as String),
                          onTap: () => _onButtonPressed(btn['label'] as String),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CalcButton extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color textColor;
  final VoidCallback onTap;

  const _CalcButton({
    required this.label,
    required this.bgColor,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}