import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../core/widgets/popup_editor.dart';
import '../../../../core/widgets/shell_links.dart';
import '../../../../core/services/tenant_provider.dart';
import '../../../tailoring/data/api_tailoring_repository.dart';
import '../../../tailoring/domain/measurements.dart';
import '../../../tailoring/presentation/kandoora_measurements_page.dart';
import '../../domain/entities/contact.dart';
import '../../domain/repositories/contact_repository.dart';
import '../../domain/usecases/contact_usecases.dart';
import '../bloc/contact_bloc.dart';
import 'add_edit_contact_page.dart';

/// Contacts tab content for the home shell
class ContactsPage extends StatelessWidget {
  const ContactsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<TailoringRepository>(
      create: (context) => ApiTailoringRepository(context.read<Dio>()),
      child: BlocProvider(
      create: (context) {
        final repo = context.read<ContactRepository>();
        return ContactBloc(
          getContacts: GetContacts(repo),
          createContact: CreateContact(repo),
          updateContact: UpdateContact(repo),
          deleteContact: DeleteContact(repo),
        )..add(const LoadContactsEvent());
      },
      child: DefaultTabController(
        length: 3,
        child: Builder(
          builder: (context) {
            return ShellActionRegistration(
              attach: (links, action) => links.addContact = action,
              action: () {
                DefaultTabController.of(context).animateTo(0);
                _onAdd(context);
              },
              child: Column(
                children: [
                  Container(
                    color: Theme.of(context).colorScheme.surface,
                    child: const TabBar(
                      tabs: [
                        Tab(text: 'Customers', icon: Icon(Icons.person)),
                        Tab(text: 'Suppliers', icon: Icon(Icons.business)),
                        Tab(text: 'Leads', icon: Icon(Icons.person_search)),
                      ],
                    ),
                  ),
                  const Expanded(
                    child: TabBarView(
                      children: [
                        ContactListView(ContactType.customer),
                        ContactListView(ContactType.supplier),
                        ContactListView(ContactType.lead),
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
                          label: const Text('Add Contact'),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ),
    );
  }

  void _onAdd(BuildContext context) {
    final tabIndex = DefaultTabController.of(context).index;
    ContactType initialType = ContactType.customer;
    if (tabIndex == 1) initialType = ContactType.supplier;
    if (tabIndex == 2) initialType = ContactType.lead;

    final contactKey = GlobalKey<AddEditContactPageState>();
    PopupEditor.show(
      context: context,
      title: 'Add Contact',
      onSave: () => contactKey.currentState?.save(),
      child: BlocProvider.value(
        value: context.read<ContactBloc>(),
        child: AddEditContactPage(key: contactKey, initialType: initialType),
      ),
    );
  }
}

class ContactListView extends StatelessWidget {
  final ContactType type;
  const ContactListView(this.type, {super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ContactBloc, ContactState>(
      builder: (context, state) {
        if (state is ContactLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is ContactError) {
          return Center(child: Text(state.message));
        } else if (state is ContactLoaded) {
          final contacts = state.contacts.where((c) => c.type == type).toList();
          if (contacts.isEmpty) {
            return Center(child: Text('No ${type.displayName}s found.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: contacts.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final contact = contacts[index];
              return ContactListItem(
                contact: contact,
                onEdit: () {
                  final contactKey = GlobalKey<AddEditContactPageState>();
                  PopupEditor.show(
                    context: context,
                    title: 'Edit Contact',
                    onSave: () => contactKey.currentState?.save(),
                    child: BlocProvider.value(
                      value: context.read<ContactBloc>(),
                      child: AddEditContactPage(
                        key: contactKey,
                        contact: contact,
                      ),
                    ),
                  );
                },
                onDelete: () => _confirmDelete(context, contact),
                onMeasurements: contact.type == ContactType.customer
                    ? () => _openMeasurements(context, contact)
                    : null,
              );
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  void _openMeasurements(BuildContext context, Contact contact) {
    final tenant = context.read<TenantProvider>().currentTenantId;
    if (tenant == null || tenant.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select an organization before opening measurements.')),
      );
      return;
    }
    final repository = context.read<TailoringRepository>();
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => KandooraMeasurementsPage(
        repository: repository,
        tenantId: tenant,
        customerId: contact.id,
        customerName: contact.name,
      ),
    ));
  }

  void _confirmDelete(BuildContext context, Contact contact) {
    showDialog(
      context: context,
      builder: (diagContext) => AlertDialog(
        title: const Text('Delete Contact'),
        content: Text('Are you sure you want to delete ${contact.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(diagContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<ContactBloc>().add(DeleteContactEvent(contact.id));
              Navigator.pop(diagContext);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class ContactListItem extends StatelessWidget {
  final Contact contact;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onMeasurements;

  const ContactListItem({
    super.key,
    required this.contact,
    required this.onEdit,
    required this.onDelete,
    this.onMeasurements,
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
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(
            contact.type == ContactType.supplier
                ? Icons.business
                : Icons.person,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(
          contact.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(contact.phone ?? contact.email ?? 'No contact info'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (contact.outstandingBalance != 0)
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Text(
                  Helpers.formatCurrency(contact.outstandingBalance),
                  style: TextStyle(
                    color: contact.outstandingBalance > 0
                        ? Colors.red
                        : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            if (onMeasurements != null)
              TextButton.icon(
                onPressed: onMeasurements,
                icon: const Icon(Icons.straighten),
                label: const Text('Measurements'),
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
      ),
    );
  }
}

