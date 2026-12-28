import 'package:algo_tailor/core/errors/failures.dart';
import 'package:algo_tailor/features/contacts/domain/entities/contact.dart';
import 'package:algo_tailor/features/contacts/domain/repositories/contact_repository.dart';
import 'package:algo_tailor/features/contacts/domain/usecases/contact_usecases.dart';
import 'package:algo_tailor/features/contacts/presentation/bloc/contact_bloc.dart';
import 'package:algo_tailor/features/contacts/presentation/contact_search.dart';
import 'package:algo_tailor/features/contacts/presentation/widgets/contact_search_field.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('searchContacts', () {
    final contacts = [
      _contact('1', 'Rahim Textiles', city: 'Dubai', phone: '0501234567'),
      _contact('2', 'Al Rahim'),
      _contact('3', 'Noor Fabrics', taxId: '100200300'),
    ];

    test(
      'ranks a name prefix ahead of a name that only contains the query',
      () {
        final hit = searchContacts(contacts, 'rah');

        expect(hit.matches.map((contact) => contact.name), [
          'Rahim Textiles',
          'Al Rahim',
        ]);
        expect(hit.createName, 'rah');
      },
    );

    test('matches a phone number typed with spaces', () {
      final hit = searchContacts(contacts, '050 123 4567');

      expect(hit.matches.single.name, 'Rahim Textiles');
    });

    test('matches a name and a city together', () {
      final hit = searchContacts(contacts, 'rahim dubai');

      expect(hit.matches.single.name, 'Rahim Textiles');
    });

    test('does not offer create when a contact has that exact name', () {
      final hit = searchContacts(contacts, 'rahim textiles');

      expect(hit.matches.single.name, 'Rahim Textiles');
      expect(hit.createName, isNull);
    });
  });

  group('ContactSearchField', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo([
        _contact('1', 'Rahim Textiles', phone: '0501234567', city: 'Dubai'),
        _contact('2', 'Noor Fabrics'),
        _contact('3', 'Rahim Supplies', type: ContactType.supplier),
      ]);
    });

    testWidgets('filters customers and reports the one that was chosen', (
      tester,
    ) async {
      Contact? selected;
      await _pumpField(tester, repo, (contact) => selected = contact);

      await tester.enterText(find.byType(TextFormField), 'rah');
      await tester.pump();

      expect(find.text('Rahim Textiles'), findsOneWidget);
      expect(find.text('0501234567 · Dubai'), findsOneWidget);
      expect(find.text('Noor Fabrics'), findsNothing);
      expect(find.text('Rahim Supplies'), findsNothing);

      await tester.tap(find.text('Rahim Textiles'));
      await tester.pump();

      expect(selected?.id, '1');
    });

    testWidgets('clears the choice when the query no longer matches it', (
      tester,
    ) async {
      Contact? selected;
      var changes = 0;
      await _pumpField(tester, repo, (contact) {
        selected = contact;
        changes += 1;
      });

      await tester.enterText(find.byType(TextFormField), 'Noor');
      await tester.pump();
      await tester.tap(find.text('Noor Fabrics'));
      await tester.pump();
      await tester.enterText(find.byType(TextFormField), 'Noor F');
      await tester.pump();

      expect(selected, isNull);
      expect(changes, 2);
    });

    testWidgets('creates a customer from the query and selects the saved one', (
      tester,
    ) async {
      Contact? selected;
      await _pumpField(tester, repo, (contact) => selected = contact);

      await tester.enterText(find.byType(TextFormField), 'New Shop');
      await tester.pump();
      await tester.tap(find.text('Create customer "New Shop"'));
      await tester.pumpAndSettle();

      expect(find.text('Add Contact'), findsOneWidget);
      expect(find.byType(SegmentedButton<ContactType>), findsNothing);
      expect(_nameField('New Shop'), findsOneWidget);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Add Contact'), findsNothing);
      expect(selected?.id, '99');
      expect(selected?.name, 'New Shop');
      expect(selected?.type, ContactType.customer);
    });

    testWidgets('selects the saved customer when another new one is listed', (
      tester,
    ) async {
      repo.addDecoy = true;
      Contact? selected;
      await _pumpField(tester, repo, (contact) => selected = contact);

      await tester.enterText(find.byType(TextFormField), 'New Shop');
      await tester.pump();
      await tester.tap(find.text('Create customer "New Shop"'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(selected?.id, '99');
    });

    testWidgets('a failed save leaves the customer unset', (tester) async {
      repo.createFailure = const ServerFailure('DioException [bad status]');
      Contact? selected;
      await _pumpField(tester, repo, (contact) => selected = contact);

      await tester.enterText(find.byType(TextFormField), 'New Shop');
      await tester.pump();
      await tester.tap(find.text('Create customer "New Shop"'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(selected, isNull);
      expect(find.text('Saving the new customer...'), findsNothing);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text("Couldn't save the customer"), findsOneWidget);
      expect(find.textContaining('DioException'), findsNothing);
    });
  });
}

Finder _nameField(String name) {
  return find.descendant(
    of: find.ancestor(
      of: find.text('Full Name'),
      matching: find.byType(TextFormField),
    ),
    matching: find.text(name),
  );
}

Future<void> _pumpField(
  WidgetTester tester,
  _Repo repo,
  ValueChanged<Contact?> onChanged,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: BlocProvider(
          create: (_) => ContactBloc(
            getContacts: GetContacts(repo),
            createContact: CreateContact(repo),
            updateContact: UpdateContact(repo),
            deleteContact: DeleteContact(repo),
          )..add(const LoadContactsEvent()),
          child: ContactSearchField(
            type: ContactType.customer,
            onChanged: onChanged,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

Contact _contact(
  String id,
  String name, {
  ContactType type = ContactType.customer,
  String? phone,
  String? city,
  String? taxId,
}) {
  return Contact(
    id: id,
    name: name,
    type: type,
    phone: phone,
    city: city,
    taxId: taxId,
  );
}

class _Repo implements ContactRepository {
  final List<Contact> items;
  Failure? createFailure;
  bool addDecoy = false;

  _Repo(this.items);

  @override
  Future<Either<Failure, List<Contact>>> getContacts() async {
    return Right(List<Contact>.from(items));
  }

  @override
  Future<Either<Failure, Contact>> createContact(Contact contact) async {
    final failure = createFailure;
    if (failure != null) return Left(failure);
    final saved = Contact(
      id: '99',
      name: contact.name,
      type: contact.type,
      email: contact.email,
      phone: contact.phone,
      address: contact.address,
      city: contact.city,
      taxId: contact.taxId,
    );
    items.add(saved);
    if (addDecoy) {
      items.add(Contact(id: '100', name: contact.name, type: contact.type));
    }
    return Right(saved);
  }

  @override
  Future<Either<Failure, Contact>> getContact(String id) {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, Contact>> updateContact(Contact contact) {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, void>> deleteContact(String id) {
    throw UnimplementedError();
  }
}
