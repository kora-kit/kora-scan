enum ExportPaper {
  fitImage('fit_image'),
  a4('a4'),
  letter('letter');

  new(this.code);

  final String code;

  static const _letterRegions = {
    'US',
    'CA',
    'MX',
    'PH',
    'CL',
    'CO',
    'VE',
    'PR',
    'GT',
    'DO',
    'CR',
    'PA',
    'SV',
    'NI',
    'HN',
    'BZ',
  };

  static ExportPaper defaultFor(String? region) =>
      _letterRegions.contains(region?.toUpperCase()) ? letter : a4;
}
