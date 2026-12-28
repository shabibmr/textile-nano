import '../domain/entities/contact.dart';

/// Matches for a contact search, plus a name to create when nothing is exact.
class ContactSearchHit {
  final List<Contact> matches;
  final String? createName;

  const ContactSearchHit({required this.matches, this.createName});
}

/// Ranks contacts whose name, phone, email, city, or tax ID matches [rawQuery].
///
/// Every word must match. A phone or tax ID still matches when the query has
/// spaces or dashes. [createName] is set when the query is non-empty and no
/// contact has that exact name.
ContactSearchHit searchContacts(List<Contact> contacts, String rawQuery) {
  final query = rawQuery.trim();
  final folded = query.toLowerCase();
  final terms = folded
      .split(RegExp(r'\s+'))
      .where((term) => term.isNotEmpty)
      .toList();

  final pool = terms.isEmpty
      ? [...contacts]
      : contacts.where((contact) => _matches(contact, terms)).toList();
  pool.sort((a, b) {
    final byRank = _rank(a, folded).compareTo(_rank(b, folded));
    if (byRank != 0) return byRank;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });

  final exact =
      folded.isNotEmpty &&
      contacts.any((contact) => contact.name.trim().toLowerCase() == folded);
  return ContactSearchHit(
    matches: pool.take(12).toList(),
    createName: folded.isEmpty || exact ? null : query,
  );
}

bool _matches(Contact contact, List<String> terms) {
  final blob = [
    contact.name,
    contact.phone,
    contact.email,
    contact.city,
    contact.taxId,
  ].whereType<String>().join('\n').toLowerCase();
  final phone = contact.phone?.replaceAll(RegExp(r'\D'), '') ?? '';
  final taxId = contact.taxId?.replaceAll(RegExp(r'\D'), '') ?? '';

  return terms.every((term) {
    if (blob.contains(term)) return true;
    final digits = term.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 3) return false;
    return phone.contains(digits) || taxId.contains(digits);
  });
}

int _rank(Contact contact, String query) {
  if (query.isEmpty) return 1;
  final name = contact.name.toLowerCase();
  if (name == query) return 0;
  if (name.startsWith(query)) return 1;
  if (name.contains(query)) return 2;
  return 3;
}
