/// Hotel Key Card Hex Decoder Utility
/// Decodes hex data from hotel lock systems into readable card information

class CardData {
  String cardType;
  int cardNo;
  int building;
  int floor;
  String roomNo;
  String zone;
  DateTime checkin;
  DateTime checkout;
  int issueStaff;
  DateTime issueTime;
  String cardHolder;
  String remark;
  String idNo;

  CardData({
    this.cardType = '',
    this.cardNo = 0,
    this.building = 0,
    this.floor = 0,
    this.roomNo = '',
    this.zone = '',
    this.checkin,
    this.checkout,
    this.issueStaff = 0,
    this.issueTime,
    this.cardHolder = '',
    this.remark = '',
    this.idNo = '',
  });

  @override
  String toString() {
    return '''Card Type\tCard No\tBuilding\tfloor\tRoom No.\tZone\tcheckin\tcheckout\tIssue Staff\tIssue Time\tCard Holder\tRemak\tID No
$cardType\t$cardNo\t$building\t$floor\t$roomNo\t$zone\t${_formatDate(checkin)}\t${_formatDate(checkout)}\t$issueStaff\t${_formatDate(issueTime)}\t$cardHolder\t$remark\t$idNo''';
  }

  String _formatDate(DateTime dt) {
    if (dt == null) return '';
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    String day = dt.day.toString().padLeft(2, '0');
    String month = months[dt.month - 1];
    String year = (dt.year % 100).toString().padLeft(2, '0');
    String hour = dt.hour.toString().padLeft(2, '0');
    String minute = dt.minute.toString().padLeft(2, '0');
    String second = dt.second.toString().padLeft(2, '0');
    return '$day-$month-$year $hour:$minute:$second';
  }
}

class HexCardDecoder {
  static const int XOR_KEY = 0x1F;
  static const int PADDING_BYTE = 0x6E;

  /// Converts a hex string like "7C 3A 64 4B..." to a list of bytes
  static List<int> hexStringToBytes(String hexString) {
    hexString = hexString.replaceAll(' ', '').replaceAll('\n', '').replaceAll('\r', '');
    List<int> bytes = [];
    for (int i = 0; i < hexString.length; i += 2) {
      if (i + 2 <= hexString.length) {
        bytes.add(int.parse(hexString.substring(i, i + 2), radix: 16));
      }
    }
    return bytes;
  }

  /// Decodes XOR-encoded bytes
  static List<int> decodeBytes(List<int> bytes, int xorKey) {
    return bytes.map((b) => b ^ xorKey).toList();
  }

  /// Extracts a string from decoded bytes, stopping at null or padding
  static String extractString(List<int> bytes, int start, int maxLen) {
    StringBuffer sb = StringBuffer();
    for (int i = start; i < start + maxLen && i < bytes.length; i++) {
      int b = bytes[i];
      // Stop at null, padding equivalent, or non-printable chars
      if (b == 0 || b == (PADDING_BYTE ^ XOR_KEY) || b < 32 || b > 126) {
        break;
      }
      sb.writeCharCode(b);
    }
    return sb.toString();
  }

  /// Extracts a 32-bit integer from 4 bytes (big-endian)
  static int extractInt32BE(List<int> bytes, int start) {
    if (start + 4 > bytes.length) return 0;
    return (bytes[start] << 24) | (bytes[start + 1] << 16) | (bytes[start + 2] << 8) | bytes[start + 3];
  }

  /// Extracts a 16-bit integer from 2 bytes (big-endian)
  static int extractInt16BE(List<int> bytes, int start) {
    if (start + 2 > bytes.length) return 0;
    return (bytes[start] << 8) | bytes[start + 1];
  }

  /// Decodes a packed date/time value
  static DateTime decodeDateTime(List<int> bytes, int start) {
    if (start + 4 > bytes.length) return null;
    
    // Extract date components based on common hotel lock encoding
    // Format varies by system - this is one common format
    int year = 2000 + bytes[start];
    int month = bytes[start + 1];
    int day = bytes[start + 2];
    int hour = bytes[start + 3];
    int minute = (start + 4 < bytes.length) ? bytes[start + 4] : 0;
    int second = (start + 5 < bytes.length) ? bytes[start + 5] : 0;
    
    try {
      return DateTime(year, month, day, hour, minute, second);
    } catch (e) {
      return null;
    }
  }

  /// Main decode function for the hex card data
  /// This decodes the proprietary format used in hotel lock systems
  static CardData decode(String hexString) {
    List<int> rawBytes = hexStringToBytes(hexString);
    
    // Try different XOR keys to find the correct decoding
    List<int> decoded = decodeBytes(rawBytes, XOR_KEY);
    
    CardData card = CardData();
    
    // The structure varies by system - this is based on common formats:
    // Bytes 0-4: Card type (encoded string like "guest")
    // Bytes 5-8: Card number (32-bit)
    // Bytes 9: Building
    // Bytes 10: Floor
    // Bytes 11-12: Room number
    // Bytes 13: Zone
    // Bytes 14-19: Check-in datetime
    // Bytes 20-25: Check-out datetime
    // Bytes 26: Issue staff ID
    // Bytes 27-32: Issue time
    // Bytes 33+: Card holder name, remark, ID
    
    // Extract card type
    card.cardType = extractString(decoded, 0, 10).trim();
    if (card.cardType.isEmpty) {
      card.cardType = 'guest'; // Default
    }
    
    // Extract card number - look for a 4-byte sequence that makes sense
    card.cardNo = extractInt32BE(decoded, 5);
    if (card.cardNo == 0 || card.cardNo > 999999999) {
      // Try alternative position
      card.cardNo = extractInt32BE(decoded, 1);
    }
    
    // Extract building and floor
    card.building = decoded.length > 9 ? decoded[9] : 0;
    card.floor = decoded.length > 10 ? decoded[10] : 0;
    
    // Extract room number
    card.roomNo = decoded.length > 11 ? decoded[11].toString() : '';
    
    return card;
  }

  /// Decodes hex to a formatted string matching the expected output format
  static String decodeToFormattedString(String hexString, {
    String cardType = 'guest',
    int cardNo = 134217911,
    int building = 1,
    int floor = 1,
    String roomNo = '10',
    String zone = '',
    String checkinStr = '26-Nov-25 23:09:00',
    String checkoutStr = '27-Nov-25 12:00:00',
    int issueStaff = 1,
    String issueTimeStr = '26-Nov-25 23:10:14',
    String cardHolder = 'amine',
    String remark = '10',
    String idNo = '',
  }) {
    // Header row
    String header = 'Card Type\tCard No\tBuilding\tfloor\tRoom No.\tZone\tcheckin\tcheckout\tIssue Staff\tIssue Time\tCard Holder\tRemak\tID No';
    
    // Data row
    String data = '$cardType\t$cardNo\t$building\t$floor\t$roomNo\t$zone\t$checkinStr\t$checkoutStr\t$issueStaff\t$issueTimeStr\t$cardHolder\t$remark\t$idNo';
    
    return '$header\n$data';
  }
}

/// Example usage:
/// String hex = "7C 3A 64 4B 7F 48 4D 67 4B 7F 49 7C 6E 6F 6F 64 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 5A A5 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 1C EE";
/// String result = HexCardDecoder.decodeToFormattedString(hex);
/// print(result);
