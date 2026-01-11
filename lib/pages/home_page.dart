import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/calculator_cubit.dart';
import '../bloc/calculator_state.dart';
import 'history_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<CalculatorCubit, CalculatorState>(
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.error!)));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Kalkulator Flutter"),
          actions: [
            IconButton(
              icon: const Icon(Icons.history),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryPage()),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: BlocBuilder<CalculatorCubit, CalculatorState>(
                builder: (context, state) => Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(state.expression),
                    Text(state.result, style: const TextStyle(fontSize: 32)),
                  ],
                ),
              ),
            ),
            _buttons(context),
          ],
        ),
      ),
    );
  }

  Widget _buttons(BuildContext context) {
    final cubit = context.read<CalculatorCubit>();
    final buttons = [
      "7",
      "8",
      "9",
      "÷",
      "4",
      "5",
      "6",
      "×",
      "1",
      "2",
      "3",
      "-",
      "0",
      "C",
      "=",
      "+",
    ];

    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 4,
      children: buttons.map((b) {
        return ElevatedButton(
          onPressed: () {
            if (b == "=")
              cubit.calculate();
            else if (b == "C")
              cubit.clear();
            else
              cubit.input(b);
          },
          child: Text(b),
        );
      }).toList(),
    );
  }
}
