import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:math_expressions/math_expressions.dart';
import 'dart:math' as math;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(const IOSCalculatorApp());
}

class IOSCalculatorApp extends StatelessWidget {
  const IOSCalculatorApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.black,
        fontFamily: 'San Francisco', // در صورت عدم وجود، فلاتر از فونت پیش‌فرض سیستمی استفاده می‌کند
      ),
      home: const IOSCalculator(),
    );
  }
}

class IOSCalculator extends StatefulWidget {
  const IOSCalculator({Key? key}) : super(key: key);

  @override
  State<IOSCalculator> createState() => _IOSCalculatorState();
}

class _IOSCalculatorState extends State<IOSCalculator> {
  String _display = '0';

  final Color darkGray = const Color(0xFF333333);
  final Color sciGray = const Color(0xFF212121);
  final Color lightGray = const Color(0xFFA5A5A5);
  final Color orange = const Color(0xFFFF9F0A);

  void _onButtonPressed(String buttonText) {
    setState(() {
      if (buttonText == 'AC') {
        _display = '0';
        return;
      }

      if (_display == 'Error') {
        _display = '0';
      }

      if (buttonText == '=') {
        _calculateResult();
        return;
      }

      if (buttonText == '+/-') {
        if (_display != '0') {
          if (_display.startsWith('-')) {
            _display = _display.substring(1);
          } else {
            _display = '-$_display';
          }
        }
        return;
      }

      String appendText = buttonText;
      List<String> functionsWithParen = [
        'sin', 'cos', 'tan', 'sinh', 'cosh', 'tanh', 'ln', 'log'
      ];

      if (functionsWithParen.contains(buttonText)) {
        appendText = '$buttonText(';
      } else if (buttonText == '²√x') {
        appendText = '√(';
      } else if (buttonText == 'x²') {
        appendText = '^2';
      } else if (buttonText == 'x³') {
        appendText = '^3';
      } else if (buttonText == 'xʸ') {
        appendText = '^';
      } else if (buttonText == 'eˣ') {
        appendText = 'e^';
      } else if (buttonText == '10ˣ') {
        appendText = '10^';
      } else if (buttonText == '¹/x') {
        appendText = '1/';
      } else if (buttonText == 'x!') {
        appendText = '!';
      } else if (buttonText == 'EE') {
        appendText = 'E';
      }

      if (_display == '0' && appendText != '.' && !appendText.startsWith('^') && appendText != '!') {
        _display = appendText;
      } else {
        _display += appendText;
      }
    });
  }

  void _calculateResult() {
    String expStr = _display;

    int openCount = expStr.split('(').length - 1;
    int closeCount = expStr.split(')').length - 1;

    while (openCount > closeCount) {
      expStr += ')';
      closeCount++;
    }

    _display = expStr;

    String parsedExp = expStr
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('π', math.pi.toString())
        .replaceAll('e', math.e.toString())
        .replaceAll('√', 'sqrt')
        .replaceAll('log(', '(1/${math.ln10})*ln(')
        .replaceAll('E', '*10^');

    try {
      Parser p = Parser();
      Expression exp = p.parse(parsedExp);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);

      eval = (eval * 1e12).round() / 1e12;

      setState(() {
        _display = eval.toString();
        if (_display.endsWith('.0')) {
          _display = _display.substring(0, _display.length - 2);
        }
      });
    } catch (e) {
      setState(() {
        _display = 'Error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: OrientationBuilder(
          builder: (context, orientation) {
            bool isPortrait = orientation == Orientation.portrait;
            return Column(
              children: [
                Expanded(
                  flex: isPortrait ? 3 : 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    alignment: Alignment.bottomRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        _display,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isPortrait ? 90 : 60,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: isPortrait ? 7 : 8,
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: isPortrait ? 32 : 16,
                      left: isPortrait ? 16 : 32,
                      right: isPortrait ? 16 : 32,
                    ),
                    child: isPortrait ? _buildPortraitLayout() : _buildLandscapeLayout(),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPortraitLayout() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _buildPortraitRow(['AC', '+/-', '%', '÷'], [lightGray, lightGray, lightGray, orange], [Colors.black, Colors.black, Colors.black, Colors.white]),
        const SizedBox(height: 12),
        _buildPortraitRow(['7', '8', '9', '×'], [darkGray, darkGray, darkGray, orange]),
        const SizedBox(height: 12),
        _buildPortraitRow(['4', '5', '6', '-'], [darkGray, darkGray, darkGray, orange]),
        const SizedBox(height: 12),
        _buildPortraitRow(['1', '2', '3', '+'], [darkGray, darkGray, darkGray, orange]),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: _buildZeroButton(),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 1,
              child: _buildCircleButton('.', darkGray, Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 1,
              child: _buildCircleButton('=', orange, Colors.white),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPortraitRow(List<String> texts, List<Color> bgs, [List<Color>? tcs]) {
    tcs ??= List.filled(4, Colors.white);
    return Row(
      children: [
        Expanded(child: _buildCircleButton(texts[0], bgs[0], tcs[0])),
        const SizedBox(width: 12),
        Expanded(child: _buildCircleButton(texts[1], bgs[1], tcs[1])),
        const SizedBox(width: 12),
        Expanded(child: _buildCircleButton(texts[2], bgs[2], tcs[2])),
        const SizedBox(width: 12),
        Expanded(child: _buildCircleButton(texts[3], bgs[3], tcs[3])),
      ],
    );
  }

  Widget _buildCircleButton(String text, Color bgColor, Color textColor) {
    return AspectRatio(
      aspectRatio: 1,
      child: InkWell(
        onTap: () => _onButtonPressed(text),
        borderRadius: BorderRadius.circular(100),
        splashColor: Colors.transparent,
        highlightColor: Colors.white.withOpacity(0.1),
        child: Ink(
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: textColor,
                fontSize: (text == 'AC' || text == '+/-') ? 28 : 36,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildZeroButton() {
    return AspectRatio(
      aspectRatio: 2.2,
      child: InkWell(
        onTap: () => _onButtonPressed('0'),
        borderRadius: BorderRadius.circular(100),
        splashColor: Colors.transparent,
        highlightColor: Colors.white.withOpacity(0.1),
        child: Ink(
          decoration: BoxDecoration(
            color: darkGray,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.only(left: 32),
            child: const Text(
              '0',
              style: TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLandscapeLayout() {
    return Column(
      children: [
        _buildLandRow(['(', ')', 'mc', 'm+', 'm-', 'mr', 'AC', '+/-', '%', '÷'],
            [sciGray, sciGray, sciGray, sciGray, sciGray, sciGray, lightGray, lightGray, lightGray, orange],
            [Colors.white, Colors.white, Colors.white, Colors.white, Colors.white, Colors.white, Colors.black, Colors.black, Colors.black, Colors.white]),
        _buildLandRow(['2nd', 'x²', 'x³', 'xʸ', 'eˣ', '10ˣ', '7', '8', '9', '×'],
            [sciGray, sciGray, sciGray, sciGray, sciGray, sciGray, darkGray, darkGray, darkGray, orange]),
        _buildLandRow(['¹/x', '²√x', '³√x', 'ʸ√x', 'ln', 'log', '4', '5', '6', '-'],
            [sciGray, sciGray, sciGray, sciGray, sciGray, sciGray, darkGray, darkGray, darkGray, orange]),
        _buildLandRow(['x!', 'sin', 'cos', 'tan', 'e', 'EE', '1', '2', '3', '+'],
            [sciGray, sciGray, sciGray, sciGray, sciGray, sciGray, darkGray, darkGray, darkGray, orange]),
        Expanded(
          child: Row(
            children: [
              _buildPillButton('Rad', sciGray, Colors.white),
              _buildPillButton('sinh', sciGray, Colors.white),
              _buildPillButton('cosh', sciGray, Colors.white),
              _buildPillButton('tanh', sciGray, Colors.white),
              _buildPillButton('π', sciGray, Colors.white),
              _buildPillButton('Rand', sciGray, Colors.white),
              _buildPillButton('0', darkGray, Colors.white, flex: 2, isZero: true),
              _buildPillButton('.', darkGray, Colors.white),
              _buildPillButton('=', orange, Colors.white),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLandRow(List<String> texts, List<Color> bgs, [List<Color>? tcs]) {
    tcs ??= List.filled(10, Colors.white);
    return Expanded(
      child: Row(
        children: List.generate(10, (index) {
          return _buildPillButton(texts[index], bgs[index], tcs![index]);
        }),
      ),
    );
  }

  Widget _buildPillButton(String text, Color bgColor, Color textColor, {int flex = 1, bool isZero = false}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: InkWell(
          onTap: () => _onButtonPressed(text),
          borderRadius: BorderRadius.circular(100),
          splashColor: Colors.transparent,
          highlightColor: Colors.white.withOpacity(0.1),
          child: Ink(
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Container(
              alignment: isZero ? Alignment.centerLeft : Alignment.center,
              padding: isZero ? const EdgeInsets.only(left: 24) : null,
              child: Text(
                text,
                style: TextStyle(
                  color: textColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
