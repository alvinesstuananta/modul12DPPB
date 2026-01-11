import 'package:flutter_bloc/flutter_bloc.dart';
import 'calculator_state.dart';

class CalculatorCubit extends Cubit<CalculatorState> {
  CalculatorCubit() : super(CalculatorState());

  void input(String value) {
    if (isOperator(value) && state.expression.isNotEmpty) {
      if (isOperator(state.expression[state.expression.length - 1])) {
        emit(state.copyWith(error: "Operator tidak boleh berurutan"));
        return;
      }
    }
    emit(state.copyWith(expression: state.expression + value, error: null));
  }

  bool isOperator(String v) {
    return v == "+" || v == "-" || v == "×" || v == "÷";
  }

  void backspace() {
    if (state.expression.isNotEmpty) {
      emit(
        state.copyWith(
          expression: state.expression.substring(
            0,
            state.expression.length - 1,
          ),
        ),
      );
    }
  }

  void clear() {
    emit(CalculatorState());
  }

  void calculate() {
    if (state.expression.isEmpty) {
      emit(state.copyWith(error: "Ekspresi kosong"));
      return;
    }

    if (isOperator(state.expression[state.expression.length - 1])) {
      emit(state.copyWith(error: "Ekspresi tidak lengkap"));
      return;
    }

    String converted = state.expression
        .replaceAll("×", "*")
        .replaceAll("÷", "/");

    try {
      double result = _evaluate(converted);
      String hasil = _formatResult(result);

      final historyBaru = List<String>.from(state.history)
        ..add("${state.expression} = $hasil");

      emit(
        state.copyWith(
          expression: "",
          result: hasil,
          history: historyBaru,
          error: null,
        ),
      );
    } catch (_) {
      emit(state.copyWith(error: "Kesalahan perhitungan"));
    }
  }

  double _evaluate(String exp) {
    if (exp.contains('/0')) throw Exception();
    return _parseExpression(exp);
  }

  double _parseExpression(String exp) {
    for (int i = exp.length - 1; i >= 0; i--) {
      if (exp[i] == '+' && i > 0) {
        return _parseExpression(exp.substring(0, i)) +
            _parseExpression(exp.substring(i + 1));
      }
      if (exp[i] == '-' && i > 0) {
        return _parseExpression(exp.substring(0, i)) -
            _parseExpression(exp.substring(i + 1));
      }
    }

    for (int i = exp.length - 1; i >= 0; i--) {
      if (exp[i] == '*' && i > 0) {
        return _parseExpression(exp.substring(0, i)) *
            _parseExpression(exp.substring(i + 1));
      }
      if (exp[i] == '/' && i > 0) {
        return _parseExpression(exp.substring(0, i)) /
            _parseExpression(exp.substring(i + 1));
      }
    }

    if (exp.startsWith('-')) {
      return -_parseExpression(exp.substring(1));
    }

    return double.parse(exp);
  }

  String _formatResult(double value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(6).replaceFirst(RegExp(r'\.?0*$'), '');
  }

  void clearHistory() {
    emit(state.copyWith(history: []));
  }
}
