import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sipac_mobile_4/core/data/entities/strategy.dart';
import 'package:sipac_mobile_4/core/domain/strategy_cubit/strategy_cubit.dart';
import 'package:sipac_mobile_4/core/presentation/components/dynamic_dropdown_search.dart';

Widget buildSearchStrategy(
    BuildContext context, int? strategyId, void Function(Strategy?) callBack) {
  BlocProvider.of<StrategyCubit>(context).loadStrategies();
  return BlocBuilder<StrategyCubit, StrategyState>(
    builder: (context, state) {
      if (state is StrategyInitial) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      } else if (state is StrategiesLoaded) {
        Strategy? selectedStrategy;
        if(strategyId != null){
          selectedStrategy =
              state.strategies.firstWhere((strategy) => strategy.strategyId == strategyId);
          callBack(selectedStrategy);
        }
        return DynamicDropDownSearch.name(selectedStrategy,
            state.strategies, callBack, 'Estrategia');
      } else {
        return Container();
      }
    },
  );
}
