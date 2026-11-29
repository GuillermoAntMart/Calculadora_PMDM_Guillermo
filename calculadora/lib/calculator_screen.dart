import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({Key? key}) : super(key: key);

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String display = '0';
  bool reiniciarPantalla = false;

  void pulsarTecla(String valor) {
    setState(() {
      if (display == '0' || display == 'Error' || reiniciarPantalla) {
        if (valor == '+' || valor == '−' || valor == '×' || valor == '÷') {
          display = '0$valor';
        } else {
          display = valor;
        }
        reiniciarPantalla = false;
      } else {
        display = display + valor;
      }
    });
  }

  void pulsarComa() {
    setState(() {
      if (reiniciarPantalla || display == 'Error') {
        display = '0,';
        reiniciarPantalla = false;
      } else {
        display = display + ',';
      }
    });
  }

  void pulsarIgual() {
    setState(() {
      try {
        String expresion = display
            .replaceAll('×', '*')
            .replaceAll('÷', '/')
            .replaceAll('−', '-')
            .replaceAll(',', '.');

        GrammarParser p = GrammarParser();
        Expression exp = p.parse(expresion);
        ContextModel cm = ContextModel();
        double resultado = exp.evaluate(EvaluationType.REAL, cm);

        if (resultado.isInfinite || resultado.isNaN) {
          display = 'Error';
        } else {
          display = formatearNumero(resultado);
        }
      } catch (e) {
        display = 'Error';
      }
      reiniciarPantalla = true;
    });
  }

  void operacionEspecial(String tipo) {
    setState(() {
      if (tipo == 'C' || tipo == 'CE') {
        display = '0';
        reiniciarPantalla = false;
        return;
      }

      if (tipo == 'DEL') {
        if (display == 'Error' || display.length <= 1) {
          display = '0';
        } else {
          display = display.substring(0, display.length - 1);
        }
        return;
      }

      double actual = double.tryParse(display.replaceAll(',', '.')) ?? 0;
      double resultado = actual;

      if (tipo == '+/-') {
        resultado = -actual;
      } else if (tipo == '%') {
        resultado = actual / 100;
      } else if (tipo == '1/x') {
        if (actual == 0) {
          display = 'Error';
          reiniciarPantalla = true;
          return;
        }
        resultado = 1 / actual;
      } else if (tipo == 'x²') {
        resultado = actual * actual;
      } else if (tipo == '√') {
        if (actual < 0) {
          display = 'Error';
          reiniciarPantalla = true;
          return;
        }
        GrammarParser p = GrammarParser();
        Expression exp = p.parse('sqrt($actual)');
        resultado = exp.evaluate(EvaluationType.REAL, ContextModel());
      }

      display = formatearNumero(resultado);
      reiniciarPantalla = true;
    });
  }

  String formatearNumero(double num) {
    String texto = num.toString();
    if (texto.endsWith('.0')) {
      texto = texto.substring(0, texto.length - 2);
    }
    return texto.replaceAll('.', ',');
  }

  Widget crearBoton(
    String texto,
    VoidCallback accion, {
    Color colorFondo = const Color(0xFF323232),
    Color colorTexto = Colors.white,
    IconData? icono,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(left: 2, right: 2, top: 2, bottom: 2),
        child: Container(
          height: double.infinity,
          decoration: BoxDecoration(
            color: colorFondo,
            borderRadius: BorderRadius.circular(6),
          ),
          child: TextButton(
            onPressed: accion,
            child: icono != null
                ? Icon(icono, color: colorTexto, size: 22)
                : Text(
                    texto,
                    style: TextStyle(
                      color: colorTexto,
                      fontSize: 22,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color colorOperacion = Color(0xFF323232);
    const Color colorNumero = Color(0xFF3B3B3B);
    const Color colorIgual = Color(0xFF76B9ED);

    return Scaffold(
      backgroundColor: const Color(0xFF202020),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Container(
              alignment: AlignmentDirectional.bottomEnd,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Text(
                display,
                maxLines: 1,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 56,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.only(left: 4, right: 4, bottom: 4),
              child: Column(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        crearBoton('%', () => operacionEspecial('%'), colorFondo: colorOperacion),
                        crearBoton('CE', () => operacionEspecial('CE'), colorFondo: colorOperacion),
                        crearBoton('C', () => operacionEspecial('C'), colorFondo: colorOperacion),
                        crearBoton('', () => operacionEspecial('DEL'), colorFondo: colorOperacion, icono: Icons.backspace_outlined),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        crearBoton('1/x', () => operacionEspecial('1/x'), colorFondo: colorOperacion),
                        crearBoton('x²', () => operacionEspecial('x²'), colorFondo: colorOperacion),
                        crearBoton('√x', () => operacionEspecial('√'), colorFondo: colorOperacion),
                        crearBoton('÷', () => pulsarTecla('÷'), colorFondo: colorOperacion),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        crearBoton('7', () => pulsarTecla('7'), colorFondo: colorNumero),
                        crearBoton('8', () => pulsarTecla('8'), colorFondo: colorNumero),
                        crearBoton('9', () => pulsarTecla('9'), colorFondo: colorNumero),
                        crearBoton('×', () => pulsarTecla('×'), colorFondo: colorOperacion),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        crearBoton('4', () => pulsarTecla('4'), colorFondo: colorNumero),
                        crearBoton('5', () => pulsarTecla('5'), colorFondo: colorNumero),
                        crearBoton('6', () => pulsarTecla('6'), colorFondo: colorNumero),
                        crearBoton('−', () => pulsarTecla('−'), colorFondo: colorOperacion),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        crearBoton('1', () => pulsarTecla('1'), colorFondo: colorNumero),
                        crearBoton('2', () => pulsarTecla('2'), colorFondo: colorNumero),
                        crearBoton('3', () => pulsarTecla('3'), colorFondo: colorNumero),
                        crearBoton('+', () => pulsarTecla('+'), colorFondo: colorOperacion),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        crearBoton('+/-', () => operacionEspecial('+/-'), colorFondo: colorNumero),
                        crearBoton('0', () => pulsarTecla('0'), colorFondo: colorNumero),
                        crearBoton(',', () => pulsarComa(), colorFondo: colorNumero),
                        crearBoton('=', () => pulsarIgual(), colorFondo: colorIgual, colorTexto: Colors.black),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}