import 'package:flutter_test/flutter_test.dart';
import 'package:tea_maniac/models/tea_bag.dart';
import 'package:tea_maniac/models/trade_proposal.dart';

void main() {
  group('TeaType', () {
    test('fromString maps all known values', () {
      expect(TeaType.fromString('black'), TeaType.black);
      expect(TeaType.fromString('green'), TeaType.green);
      expect(TeaType.fromString('white'), TeaType.white);
      expect(TeaType.fromString('oolong'), TeaType.oolong);
      expect(TeaType.fromString('pu_erh'), TeaType.puErh);
      expect(TeaType.fromString('herbal'), TeaType.herbal);
      expect(TeaType.fromString('fruit'), TeaType.fruit);
      expect(TeaType.fromString('rooibos'), TeaType.rooibos);
      expect(TeaType.fromString('unknown'), TeaType.other);
    });

    test('toJson uses pu_erh for puErh', () {
      expect(TeaType.puErh.toJson(), 'pu_erh');
      expect(TeaType.black.toJson(), 'black');
      expect(TeaType.other.toJson(), 'other');
    });

    test('fromString/toJson round-trips', () {
      for (final t in TeaType.values) {
        expect(TeaType.fromString(t.toJson()), t);
      }
    });
  });

  group('TeaBagAcquisition', () {
    test('defaults are null', () {
      const acq = TeaBagAcquisition();
      expect(acq.source, isNull);
      expect(acq.date, isNull);
    });

    test('copyWith preserves unchanged fields', () {
      final acq = TeaBagAcquisition(source: 'gift', date: DateTime(2024, 3, 1));
      final updated = acq.copyWith(source: 'shop');
      expect(updated.source, 'shop');
      expect(updated.date, acq.date);
    });
  });

  group('TeaBagRatings', () {
    test('defaults: no ratings, not tasted', () {
      const r = TeaBagRatings();
      expect(r.packaging, isNull);
      expect(r.taste, isNull);
      expect(r.tasted, isFalse);
    });

    test('copyWith updates individual fields', () {
      const r = TeaBagRatings(packaging: 3, taste: 4, tasted: true);
      final r2 = r.copyWith(taste: 5);
      expect(r2.packaging, 3);
      expect(r2.taste, 5);
      expect(r2.tasted, isTrue);
    });
  });

  group('TeaBag', () {
    TeaBag makeBag() => TeaBag(
          id: 'bag-001',
          name: 'Earl Grey',
          brand: 'Twinings',
          teaType: TeaType.black,
          quantity: 20,
          tags: const ['bergamot', 'classic'],
          searchTokens: const ['earl', 'grey', 'twinings'],
          acquisition: const TeaBagAcquisition(source: 'gift'),
          ratings: const TeaBagRatings(taste: 4, tasted: true),
          createdAt: DateTime(2024, 1, 1),
          updatedAt: DateTime(2024, 1, 2),
          createdBy: 'uid-admin',
        );

    test('constructor stores all fields', () {
      final bag = makeBag();
      expect(bag.name, 'Earl Grey');
      expect(bag.brand, 'Twinings');
      expect(bag.teaType, TeaType.black);
      expect(bag.quantity, 20);
      expect(bag.tags, ['bergamot', 'classic']);
      expect(bag.searchTokens, ['earl', 'grey', 'twinings']);
      expect(bag.acquisition.source, 'gift');
      expect(bag.ratings.taste, 4);
      expect(bag.createdBy, 'uid-admin');
    });

    test('copyWith only updates specified fields', () {
      final bag = makeBag();
      final updated = bag.copyWith(name: 'Darjeeling', quantity: 10);
      expect(updated.name, 'Darjeeling');
      expect(updated.quantity, 10);
      expect(updated.brand, bag.brand);
      expect(updated.teaType, bag.teaType);
      expect(updated.id, bag.id);
    });
  });

  group('TradeProposal', () {
    test('constructor stores all fields', () {
      final p = TradeProposal(
        id: 'prop-001',
        fromUserId: 'uid-viewer',
        fromUserName: 'Alice',
        targetTeaBagId: 'bag-001',
        targetTeaBagName: 'Earl Grey',
        message: 'Want to trade?',
        status: TradeProposalStatus.pending,
        readByAdmin: false,
        createdAt: DateTime(2024, 6, 1),
      );
      expect(p.fromUserId, 'uid-viewer');
      expect(p.targetTeaBagName, 'Earl Grey');
      expect(p.status, TradeProposalStatus.pending);
    });
  });
}
