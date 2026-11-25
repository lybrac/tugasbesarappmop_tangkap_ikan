/// GFW memakai kode negara 3 huruf (IDN), sedangkan flagcdn.com memakai
/// 2 huruf (id). Tabel ini berisi negara yang kapalnya sering muncul di
/// perairan Indonesia dan sekitarnya.
const Map<String, String> _iso3ToIso2 = {
  'IDN': 'id',
  'MYS': 'my',
  'SGP': 'sg',
  'PHL': 'ph',
  'THA': 'th',
  'VNM': 'vn',
  'TLS': 'tl',
  'PNG': 'pg',
  'AUS': 'au',
  'CHN': 'cn',
  'TWN': 'tw',
  'JPN': 'jp',
  'KOR': 'kr',
  'IND': 'in',
  'LKA': 'lk',
  'USA': 'us',
  'ESP': 'es',
  'PRT': 'pt',
  'FRA': 'fr',
  'DEU': 'de',
  'NOR': 'no',
  'RUS': 'ru',
  'PAN': 'pa',
  'LBR': 'lr',
  'MHL': 'mh',
  'VUT': 'vu',
  'FJI': 'fj',
  'NZL': 'nz',
};

/// Mengubah kode 3 huruf menjadi 2 huruf kecil, atau null jika tidak dikenal.
String? iso3ToIso2(String? iso3) {
  if (iso3 == null) return null;
  return _iso3ToIso2[iso3.toUpperCase()];
}
