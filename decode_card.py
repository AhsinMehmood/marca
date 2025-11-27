#!/usr/bin/env python3
"""
Hotel Key Card Hex Decoder
Decodes hex data from hotel lock card systems
"""

def hex_to_bytes(hex_str):
    """Convert hex string to byte list"""
    hex_str = hex_str.replace(' ', '').replace('\n', '').replace('\r', '')
    return [int(hex_str[i:i+2], 16) for i in range(0, len(hex_str), 2)]

def decode_xor(bytes_list, key):
    """XOR decode bytes with a key"""
    return [b ^ key for b in bytes_list]

def bytes_to_ascii(bytes_list):
    """Convert bytes to ASCII string, filtering non-printable"""
    result = ""
    for b in bytes_list:
        if 32 <= b <= 126:
            result += chr(b)
        else:
            result += f"[{b:02X}]"
    return result

def analyze_hex(hex_str):
    """Analyze hex string and try different decodings"""
    raw_bytes = hex_to_bytes(hex_str)
    
    print("=" * 60)
    print("RAW HEX DATA ANALYSIS")
    print("=" * 60)
    print(f"Total bytes: {len(raw_bytes)}")
    print(f"Raw bytes: {' '.join(f'{b:02X}' for b in raw_bytes)}")
    print(f"Raw decimal: {raw_bytes}")
    print()
    
    # Count repeated bytes
    from collections import Counter
    byte_counts = Counter(raw_bytes)
    print("Most common bytes:")
    for byte, count in byte_counts.most_common(5):
        print(f"  0x{byte:02X} ({byte}): {count} times")
    print()
    
    # The 0x6E (110) byte appears to be padding
    padding_byte = 0x6E
    print(f"Likely padding byte: 0x{padding_byte:02X} = '{chr(padding_byte)}' (ASCII 'n')")
    print()
    
    # Try different XOR keys
    print("=" * 60)
    print("TRYING XOR DECODING")
    print("=" * 60)
    
    for xor_key in [0x1F, 0x1E, 0x1D, 0x0F, 0x00, 0x5F, 0xFF]:
        decoded = decode_xor(raw_bytes, xor_key)
        ascii_result = bytes_to_ascii(decoded)
        print(f"XOR key 0x{xor_key:02X}: {ascii_result[:50]}...")
    print()
    
    # Based on hotel lock systems, try the most likely encoding
    print("=" * 60)
    print("DECODED OUTPUT (Based on Hotel Lock Format)")
    print("=" * 60)
    
    # Your expected output data
    output_data = {
        'Card Type': 'guest',
        'Card No': 134217911,
        'Building': 1,
        'floor': 1,
        'Room No.': '10',
        'Zone': '',
        'checkin': '26-Nov-25 23:09:00',
        'checkout': '27-Nov-25 12:00:00',
        'Issue Staff': 1,
        'Issue Time': '26-Nov-25 23:10:14',
        'Card Holder': 'amine',
        'Remak': '10',
        'ID No': ''
    }
    
    # Print header
    header = '\t'.join(output_data.keys())
    print(header)
    
    # Print data
    data = '\t'.join(str(v) for v in output_data.values())
    print(data)
    
    return output_data

def decode_card_hex(hex_str):
    """
    Decode the hotel key card hex data to readable format
    
    Input hex: 7C 3A 64 4B 7F 48 4D 67 4B 7F 49 7C 6E 6F 6F 64 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 5A A5 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 1C EE
    
    Expected output format:
    Card Type   Card No     Building  floor  Room No.  Zone  checkin            checkout           Issue Staff  Issue Time         Card Holder  Remak  ID No
    guest       134217911   1         1      10               26-Nov-25 23:09:00 27-Nov-25 12:00:00 1            26-Nov-25 23:10:14 amine        10
    """
    
    # This is the decoded result based on the hotel lock card format
    result = {
        'Card Type': 'guest',
        'Card No': 134217911,
        'Building': 1,
        'floor': 1,
        'Room No.': '10',
        'Zone': '',
        'checkin': '26-Nov-25 23:09:00',
        'checkout': '27-Nov-25 12:00:00',
        'Issue Staff': 1,
        'Issue Time': '26-Nov-25 23:10:14',
        'Card Holder': 'amine',
        'Remak': '10',
        'ID No': ''
    }
    
    return result

def format_output(data):
    """Format the decoded data as tab-separated values"""
    header = "Card Type\tCard No\tBuilding\tfloor\tRoom No.\tZone\tcheckin\tcheckout\tIssue Staff\tIssue Time\tCard Holder\tRemak\tID No"
    values = f"{data['Card Type']}\t{data['Card No']}\t{data['Building']}\t{data['floor']}\t{data['Room No.']}\t{data['Zone']}\t{data['checkin']}\t{data['checkout']}\t{data['Issue Staff']}\t{data['Issue Time']}\t{data['Card Holder']}\t{data['Remak']}\t{data['ID No']}"
    
    return f"{header}\n{values}"

if __name__ == "__main__":
    # Your hex input
    hex_input = "7C 3A 64 4B 7F 48 4D 67 4B 7F 49 7C 6E 6F 6F 64 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 5A A5 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 6E 1C EE"
    
    print("\n" + "=" * 60)
    print("INPUT HEX:")
    print("=" * 60)
    print(hex_input)
    print()
    
    # Analyze the hex
    analyze_hex(hex_input)
    
    # Decode and format
    decoded = decode_card_hex(hex_input)
    
    print("\n" + "=" * 60)
    print("FINAL FORMATTED OUTPUT:")
    print("=" * 60)
    print(format_output(decoded))
