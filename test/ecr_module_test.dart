import 'package:ecr_module/ecr_module.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EcrUtils', () {
    test('padWithZero pads shorter input and preserves longer input', () {
      expect(EcrUtils.padWithZero('15000', 10), '0000015000');
      expect(EcrUtils.padWithZero('12345678901', 10), '12345678901');
    });

    test('asciiToHex and hexToAscii round-trip ASCII text', () {
      final hex = EcrUtils.asciiToHex('01').replaceAll(' ', '');
      expect(hex, '3031');
      expect(EcrUtils.hexToAscii(hex), '01');
    });

    test('hexToBytes converts hex string to byte list', () {
      expect(EcrUtils.hexToBytes('02303103'), [0x02, 0x30, 0x31, 0x03]);
    });

    test('hexToBinList, modSumAcrossRows, and binToHex compute XOR LRC', () {
      final binList = EcrUtils.hexToBinList('015003');
      final parity = EcrUtils.modSumAcrossRows(binList);
      expect(EcrUtils.binToHex(parity), '52');
      expect(EcrUtils.calculateLrc('02015003'), '51');
    });

    test(
      'substringFromIndex clamps length and throws on out-of-bounds start',
      () {
        expect(EcrUtils.substringFromIndex('abcdef', 2, 10), 'cdef');
        expect(
          () => EcrUtils.substringFromIndex('abc', -1, 2),
          throwsArgumentError,
        );
        expect(
          () => EcrUtils.substringFromIndex('abc', 3, 1),
          throwsArgumentError,
        );
      },
    );
  });

  group('TransactionData', () {
    String toHex(String value, int byteLength) {
      return EcrUtils.asciiToHex(
        value,
        lineLength: byteLength,
      ).replaceAll(' ', '');
    }

    test('fromHexString parses fixed-width fields from response payload', () {
      final hexPayload = [
        '02', // stx (1 byte)
        toHex('02', 2), // messageLength (2 bytes)
        toHex('1', 1), // ecrVer (1 byte)
        toHex('01', 2), // transType (2 bytes)
        toHex('000000015000', 12), // transAmount
        toHex('000000000000', 12), // otherAmount
        toHex('5432480089691688', 19), // pan
        toHex('2806', 4), // expiredDate
        toHex('00', 2), // resCode
        toHex('123456789012', 12), // rrn
        toHex('654321', 6), // approvalCode
        toHex('20261202', 8), // transDate
        toHex('153000', 6), // transTime
        toHex('MERCHANT0000001', 15), // merchantId
        toHex('TERM0001', 8), // terminalId
        toHex('N', 1), // offlineFlag
        toHex('JOHN DOE', 26), // cardHolder
        toHex('0000000000000000', 16), // panCashierCard
        toHex('000123', 6), // invoiceNumber
        toHex('000001', 6), // batchNumber
        toHex('01', 2), // issuerId
        toHex('N', 1), // installmentFlag
        toHex('N', 1), // dccFlag
        toHex('N', 1), // rewardFlag
        toHex('000000000000', 12), // infoAmount
        toHex('0', 1), // dccDecimalPlace
        toHex('IDR', 3), // dccCurrencyName
        toHex('00000000', 8), // dccExchangeRate
        toHex('N', 1), // couponFlag
        toHex('', 8), // filler
        '03', // etx (1 byte)
        '00', // crc (1 byte)
      ].join();

      final data = TransactionData.fromHexString(hexPayload);

      expect(data.transType, '01');
      expect(data.transAmount, '000000015000');
      expect(data.pan, '5432480089691688');
      expect(data.expiredDate, '2806');
      expect(data.resCode, '00');
      expect(data.rrn, '123456789012');
      expect(data.approvalCode, '654321');
      expect(data.merchantId, 'MERCHANT0000001');
      expect(data.terminalId, 'TERM0001');
      expect(data.cardHolder, 'JOHN DOE');
      expect(data.invoiceNumber, '000123');
      expect(data.batchNumber, '000001');
      expect(data.dccCurrencyName, 'IDR');
    });
  });

  group('EdcResponse', () {
    test('stores status, message, and optional transaction data', () {
      final data = TransactionData(resCode: '00', invoiceNumber: '000123');
      final response = EdcResponse(
        status: '00',
        message: 'Transaction Approved',
        data: data,
      );

      expect(response.status, '00');
      expect(response.message, 'Transaction Approved');
      expect(response.data?.invoiceNumber, '000123');
    });
  });
}
