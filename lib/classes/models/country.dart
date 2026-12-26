class Country {
  final String code;
  final String name;

  const Country(this.code, this.name);

  String get flag => String.fromCharCodes(
    code.toUpperCase().codeUnits.map((c) => 0x1F1E6 + c - 0x41),
  );

  static Country? fromCode(String? code) {
    if (code == null) return null;
    for (final country in all) {
      if (country.code == code) return country;
    }
    return null;
  }

  static const all = [
    Country('AL', 'Albania'),
    Country('AD', 'Andorra'),
    Country('AT', 'Austria'),
    Country('BY', 'Belarus'),
    Country('BE', 'Belgium'),
    Country('BA', 'Bosnia and Herzegovina'),
    Country('BG', 'Bulgaria'),
    Country('HR', 'Croatia'),
    Country('CY', 'Cyprus'),
    Country('CZ', 'Czechia'),
    Country('DK', 'Denmark'),
    Country('EE', 'Estonia'),
    Country('FI', 'Finland'),
    Country('FR', 'France'),
    Country('DE', 'Germany'),
    Country('GR', 'Greece'),
    Country('HU', 'Hungary'),
    Country('IS', 'Iceland'),
    Country('IE', 'Ireland'),
    Country('IT', 'Italy'),
    Country('LV', 'Latvia'),
    Country('LI', 'Liechtenstein'),
    Country('LT', 'Lithuania'),
    Country('LU', 'Luxembourg'),
    Country('MT', 'Malta'),
    Country('MD', 'Moldova'),
    Country('MC', 'Monaco'),
    Country('ME', 'Montenegro'),
    Country('NL', 'Netherlands'),
    Country('MK', 'North Macedonia'),
    Country('NO', 'Norway'),
    Country('PL', 'Poland'),
    Country('PT', 'Portugal'),
    Country('RO', 'Romania'),
    Country('RU', 'Russia'),
    Country('SM', 'San Marino'),
    Country('RS', 'Serbia'),
    Country('SK', 'Slovakia'),
    Country('SI', 'Slovenia'),
    Country('ES', 'Spain'),
    Country('SE', 'Sweden'),
    Country('CH', 'Switzerland'),
    Country('TR', 'Turkey'),
    Country('UA', 'Ukraine'),
    Country('GB', 'United Kingdom'),
  ];
}
