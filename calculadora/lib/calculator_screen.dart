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