import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../core/widgets/popup_editor.dart';
import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';
import '../../domain/usecases/account_usecases.dart';
import '../bloc/account_bloc.dart';
import 'add_edit_account_page.dart';

/// Accounts tab content for the home shell
class AccountsPage extends StatelessWidget {
  const AccountsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final repo = context.read<AccountRepository>();
        return AccountBloc(
          getAccounts: GetAccounts(repo),
          createAccount: CreateAccount(repo),
          updateAccount: UpdateAccount(repo),
          deleteAccount: DeleteAccount(repo),
        )..add(const LoadAccountsEvent());
      },
      child: DefaultTabController(
        length: 5,
        child: Column(
          children: [
            Container(
              color: Theme.of(context).colorScheme.surface,
              child: const TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: 'Assets'),
                  Tab(text: 'Liabilities'),
                  Tab(text: 'Equity'),
                  Tab(text: 'Income'),
                  Tab(text: 'Expenses'),
                ],
              ),
            ),
            const Expanded(
              child: TabBarView(
                children: [
                  AccountListView(AccountType.asset),
                  AccountListView(AccountType.liability),
                  AccountListView(AccountType.equity),
                  AccountListView(AccountType.income),
                  AccountListView(AccountType.expense),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Align(
                alignment: Alignment.bottomRight,
                child: Builder(
                  builder: (context) => FloatingActionButton.extended(
                    onPressed: () => _onAdd(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Account'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onAdd(BuildContext context) {
    final tabIndex = DefaultTabController.of(context).index;
    final initialType = AccountType.values[tabIndex];

    final accountKey = GlobalKey<AddEditAccountPageState>();
    PopupEditor.show(
      context: context,
      title: 'Add Account',
      onSave: () => accountKey.currentState?.save(),
      child: BlocProvider.value(
        value: context.read<AccountBloc>(),
        child: AddEditAccountPage(key: accountKey, initialType: initialType),
      ),
    );
  }
}

class AccountListView extends StatelessWidget {
  final AccountType type;
  const AccountListView(this.type, {super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AccountBloc, AccountState>(
      builder: (context, state) {
        if (state is AccountLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is AccountError) {
          return Center(child: Text(state.message));
        } else if (state is AccountLoaded) {
          final accounts = state.accounts.where((a) => a.type == type).toList();
          if (accounts.isEmpty) {
            return Center(
              child: Text('No ${type.displayName} accounts found.'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: accounts.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final account = accounts[index];
              return AccountListItem(
                account: account,
                onEdit: () {
                  final accountKey = GlobalKey<AddEditAccountPageState>();
                  PopupEditor.show(
                    context: context,
                    title: 'Edit Account',
                    onSave: () => accountKey.currentState?.save(),
                    child: BlocProvider.value(
                      value: context.read<AccountBloc>(),
                      child: AddEditAccountPage(key: accountKey, account: account),
                    ),
                  );
                },
                onDelete: () => _confirmDelete(context, account),
              );
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  void _confirmDelete(BuildContext context, Account account) {
    showDialog(
      context: context,
      builder: (diagContext) => AlertDialog(
        title: const Text('Delete Account'),
        content: Text(
          'Are you sure you want to delete account ${account.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(diagContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<AccountBloc>().add(DeleteAccountEvent(account.id));
              Navigator.pop(diagContext);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class AccountListItem extends StatelessWidget {
  final Account account;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AccountListItem({
    super.key,
    required this.account,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.secondaryContainer,
          child: Text(
            account.code,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSecondaryContainer,
            ),
          ),
        ),
        title: Text(
          account.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(account.description ?? 'No description'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Text(
                Helpers.formatCurrency(account.currentBalance),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ],
        ),
        onTap: onEdit,
      ),
    );
  }
}
