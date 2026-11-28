import 'package:flutter/material.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({Key? key}) : super(key: key);

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String display = '0';
  double primerNumero = 0;
  String operador = '';
  bool reiniciarPantalla = false;

  void pulsarNumero(String numero) {
    setState(() {
      if (display == '0' || display == 'Error' || reiniciarPantalla) {
        display = numero;
        reiniciarPantalla = false;
      } else {
        display = display + numero;
      }
    });
  }

  void pulsarComa() {
    setState(() {
      if (reiniciarPantalla || display == 'Error') {
        display = '0,';
        reiniciarPantalla = false; 
      } else if (!display.contains(',')) {
        display = display + ',';
      }
    });
  }

  void pulsarOperador(String op) {
    setState(() {
      primerNumero = double.tryParse(display.replaceAll(',', '.')) ?? 0;
      operador = op;
      reiniciarPantalla = true;  
    });
  }

  void pulsarIgual() {
    if (operador == '') return;

    setState(() {
      double segundoNumero = double.tryParse(display.replaceAll(',', '.')) ?? 0;
      double resultado = 0;

      if (operador == '+') {
        resultado = primerNumero + segundoNumero;
      } else if (operador == '−') {
        resultado = primerNumero - segundoNumero;
      } else if (operador == '×') {
        resultado = primerNumero * segundoNumero;
      } else if (operador == '÷') {
        if (segundoNumero == 0) {
          display = 'Error';
          operador = '';
          reiniciarPantalla = true;
          return;
        }
        resultado = primerNumero / segundoNumero;
      }

      display = formatearNumero(resultado);
      operador = '';
      reiniciarPantalla = true;
    
    });
  }