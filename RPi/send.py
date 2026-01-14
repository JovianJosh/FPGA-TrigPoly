#!/usr/bin/env python3
import serial
import time

ser = serial.Serial('/dev/ttyAMA0', 115200, timeout=0.5)

print("Testing edge cases...")
print("=" * 50)

test_cases = [
    (0x00, "0x00 (00000000)"),
    (0xFF, "0xFF (11111111)"),
    (0x01, "0x01 (00000001)"),
    (0x80, "0x80 (10000000)"),
    (0x55, "0x55 (01010101)"),
    (0xAA, "0xAA (10101010)"),
    (0x0F, "0x0F (00001111)"),
    (0xF0, "0xF0 (11110000)"),
    (0x7F, "0x7F (01111111)"),
    (0xFE, "0xFE (11111110)"),
    (0x35, "0x35 (00110101)"),
    (0x36, "0x36 (00110110)"),
    (0x37, "0x37 (00110111)"),
    (0x38, "0x38 (00111000)")
]

for byte_val, desc in test_cases:
    # Clear buffer
    ser.reset_input_buffer()
    
    # Send byte
    ser.write(bytes([byte_val]))
    
    # Wait
    time.sleep(0.01)
    
    # Receive
    received = ser.read(1)
    
    if received:
        recv_byte = received[0]
        print(f"{desc}")
        print(f"  Sent:    {byte_val:08b} (0x{byte_val:02X})")
        print(f"  Received: {recv_byte:08b} (0x{recv_byte:02X})")
        
        # Analyze transformation
        if byte_val == recv_byte:
            print(f"  ✓ Perfect match")
        elif byte_val == 0:
            print(f"  Zero test: 0x00 → 0x{recv_byte:02X}")
        elif byte_val == 0xFF:
            print(f"  All-ones test: 0xFF → 0x{recv_byte:02X}")
        else:
            # Check for simple shift
            for shift in range(1, 8):
                if (byte_val >> shift) == recv_byte:
                    print(f"  >>{shift} shift")
                    break
                elif ((byte_val << shift) & 0xFF) == recv_byte:
                    print(f"  <<{shift} shift")
                    break
            else:
                print(f"  Complex transformation")
    else:
        print(f"{desc} → Timeout")
    
    print()

ser.close()
print("Test finished.")