class Watchlist {
  final String id;
  final String name;
  final List<String> symbols;

  const Watchlist({
    required this.id,
    required this.name,
    required this.symbols,
  });

  Watchlist copyWith({
    String? id,
    String? name,
    List<String>? symbols,
  }) {
    return Watchlist(
      id: id ?? this.id,
      name: name ?? this.name,
      symbols: symbols ?? List.from(this.symbols),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'symbols': symbols,
      };

  factory Watchlist.fromJson(Map<String, dynamic> json) {
    return Watchlist(
      id: json['id'] as String,
      name: json['name'] as String,
      symbols: List<String>.from(json['symbols'] as List),
    );
  }

  static List<Watchlist> get defaultWatchlists {
    return const [
      Watchlist(
        id: 'default_1',
        name: 'Main Watchlist',
        symbols: ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK', 'ICICIBANK'],
      ),
      Watchlist(
        id: 'default_2',
        name: 'Banking & Core',
        symbols: ['HDFCBANK', 'ICICIBANK', 'SBIN', 'AXISBANK', 'ITC', 'LT'],
      ),
    ];
  }
}
