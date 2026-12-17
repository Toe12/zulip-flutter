/// A company whose Zulip organization can be picked on the login screen.
class Company {
  const Company({required this.id, required this.name, required this.url});

  /// An identifier for this company, stored on the device
  /// when the user sets this company as their default.
  ///
  /// Must be unique within [kCompanies], and never reused for a different
  /// company, because devices may still have it stored.
  final int id;

  /// The name shown in the company picker.
  final String name;

  /// The URL of the company's Zulip organization.
  final String url;

  Uri get realmUrl => Uri.parse(url);
}

/// The companies offered in the company picker on the login screen.
///
/// To offer another company, add a line here.
const kCompanies = <Company>[
  Company(id: 1, name: 'Basecomms', url: 'https://basecomms.com'),
];

Company? companyById(int id) {
  for (final company in kCompanies) {
    if (company.id == id) return company;
  }
  return null;
}
