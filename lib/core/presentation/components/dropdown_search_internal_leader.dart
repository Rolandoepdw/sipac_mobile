import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sipac_mobile_4/core/domain/internal_leader_cubit/internal_leader_cubit.dart';
import 'package:sipac_mobile_4/core/presentation/components/dynamic_dropdown_search.dart';


Widget buildSearchInternalLeader(
    BuildContext context, void Function(dynamic) callBack) {
  BlocProvider.of<InternalLeaderCubit>(context).loadInternalLeaders();
  return BlocBuilder<InternalLeaderCubit, InternalLeaderState>(
    builder: (context, state) {
      if (state is InternalLeaderInitial) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      } else if (state is InternalLeadersLoaded) {
        return DynamicDropDownSearch.name(null,
            state.internalLeaders, callBack, 'Lider interno');
      } else
        return Container();
    },
  );
}
