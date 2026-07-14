/// Mirrors SLABS + billEnergy() from the original HTML/JS 1:1.
class SlabDef {
  final double upTo; // use double.infinity for the last slab
  final double rate;
  const SlabDef(this.upTo, this.rate);
}

class TariffCategory {
  final double duty;
  final List<SlabDef> def;
  const TariffCategory(this.duty, this.def);
}

class BillLine {
  final double units;
  final double rate;
  final double amt;
  BillLine({required this.units, required this.rate, required this.amt});
}

class BillResult {
  final double total;
  final List<BillLine> lines;
  BillResult({required this.total, required this.lines});
}

class BillService {
  static const Map<String, TariffCategory> slabs = {
    'Domestic': TariffCategory(0.06, [
      SlabDef(30, 1.90),
      SlabDef(75, 3.00),
      SlabDef(125, 4.50),
      SlabDef(225, 6.00),
      SlabDef(400, 8.75),
      SlabDef(double.infinity, 9.75),
    ]),
    'Commercial': TariffCategory(0.06, [
      SlabDef(50, 6.90),
      SlabDef(100, 7.65),
      SlabDef(300, 9.05),
      SlabDef(500, 9.60),
      SlabDef(double.infinity, 10.15),
    ]),
  };

  /// Mirrors billEnergy(cat, prior, ev) from JS exactly.
  static BillResult billEnergy(String cat, double prior, double ev) {
    final def = slabs[cat]!.def;
    double rem = ev;
    double pos = prior;
    double total = 0;
    final List<BillLine> lines = [];
    for (final s in def) {
      if (rem <= 0.00001) break;
      if (pos >= s.upTo) continue;
      final room = s.upTo - pos;
      final take = rem < room ? rem : room;
      if (take > 0) {
        lines.add(BillLine(units: take, rate: s.rate, amt: take * s.rate));
        total += take * s.rate;
        rem -= take;
        pos += take;
      }
    }
    return BillResult(total: total, lines: lines);
  }
}
