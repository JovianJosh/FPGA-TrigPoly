#!/usr/bin/env python3
import serial

# Open UART
ser = serial.Serial('/dev/ttyAMA0', 115200, timeout=0.5)

print("Type an alphanumeric character to send. Type 'q' to quit.\n")

while True:
    user_input = input("Enter a character to send: ")
    
    if user_input.lower() == 'q':
        break
    
    if len(user_input) == 0:
        print("Please enter at least one character.")
        continue
    
    # Take first character only
    char_to_send = user_input[0]
    byte_to_send = char_to_send.encode()
    
    # Send via UART
    ser.write(byte_to_send)
    
    # Print 8-bit binary
    binary_str = format(byte_to_send[0], '08b')
    print(f"Sent: '{char_to_send}' (0x{byte_to_send[0]:02X}) → Binary: {binary_str}\n")

ser.close()
print("Test finished.")
