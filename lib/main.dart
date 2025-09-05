import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Basic Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  final TextEditingController _num1Controller = TextEditingController();
  final TextEditingController _num2Controller = TextEditingController();

  String? _result; // Shown to the user
  String? _error;  // Validation / divide by zero messages

  @override
  void dispose() {
    _num1Controller.dispose();
    _num2Controller.dispose();
    super.dispose();
  }

  double? _toDouble(String text) {
    // Allow optional leading minus and a single decimal point
    final t = text.trim();
    if (t.isEmpty) return null;
    // Support both comma and dot decimals by converting comma to dot
    return double.tryParse(t.replaceAll(',', '.'));
  }

  String _format(double value) {
    // Avoid trailing .0 for integers
    if (value % 1 == 0) {
      return value.toStringAsFixed(0);
    }
    return value.toString();
  }

  void _calculate(String op, String pretty) {
    final a = _toDouble(_num1Controller.text);
    final b = _toDouble(_num2Controller.text);

    if (a == null || b == null) {
      setState(() {
        _result = null;
        _error = 'Please enter valid numbers in both fields.';
      });
      return;
    }

    double res;
    switch (op) {
      case '+':
        res = a + b;
        break;
      case '-':
        res = a - b;
        break;
      case '*':
        res = a * b;
        break;
      case '/':
        if (b == 0) {
          setState(() {
            _result = null;
            _error = 'Cannot divide by zero.';
          });
          return;
        }
        res = a / b;
        break;
      default:
        return;
    }

    setState(() {
      _error = null;
      _result = '${_format(a)} $pretty ${_format(b)} = ${_format(res)}';
    });
  }

  void _clear() {
    _num1Controller.clear();
    _num2Controller.clear();
    setState(() {
      _result = null;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Basic Calculator')),
      body: Container(
        // Vibrant gradient background
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple, Colors.blue, Colors.teal],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Simple Calculator',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 16),

                    // Row for the two input fields
                    Row(
                      children: [
                        Expanded(child: _buildNumberField(controller: _num1Controller, label: 'Number 1')),
                        const SizedBox(width: 12),
                        Expanded(child: _buildNumberField(controller: _num2Controller, label: 'Number 2')),
                      ],
                    ),

                    const SizedBox(height: 20),
                    const Divider(height: 1),
                    const SizedBox(height: 16),

                    // Grid of operation buttons using GridView
                    GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildOpButton(pretty: '+', op: '+'),
                        _buildOpButton(pretty: '−', op: '-'),
                        _buildOpButton(pretty: '×', op: '*'),
                        _buildOpButton(pretty: '÷', op: '/'),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Result / Error display
                    if (_error != null)
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red, fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    if (_result != null)
                      Text(
                        _result!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),

                    const SizedBox(height: 16),

                    // Clear button in a Row to demonstrate Row usage again
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _clear,
                          icon: const Icon(Icons.clear),
                          label: const Text('Clear'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
       ),
      ),
    );
  }

  Widget _buildNumberField({required TextEditingController controller, required String label}) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
      inputFormatters: [
        // Allow digits, one optional leading minus, and a single decimal separator (dot or comma)
        FilteringTextInputFormatter.allow(RegExp(r'[-0-9.,]')),
      ],
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        prefixIcon: const Icon(Icons.numbers),
      ),
    );
  }

  Widget _buildOpButton({required String pretty, required String op}) {
    return ElevatedButton(
      onPressed: () => _calculate(op, pretty),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      ),
      child: Text(pretty),
    );
  }
}
