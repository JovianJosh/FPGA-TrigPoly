import serial
import time
import sys
import tty
import termios

PORT = "/dev/serial0"
BAUDRATE = 115200
TIMEOUT = 5

def getch():
    fd = sys.stdin.fileno()
    old_settings = termios.tcgetattr(fd)
    try:
        tty.setraw(fd)
        ch = sys.stdin.read(1)   # real-time, no Enter
        return ch
    finally:
        termios.tcsetattr(fd, termios.TCSADRAIN, old_settings)

ser = serial.Serial(PORT, BAUDRATE, timeout=0.1)

print("Press 0 to 9 to send byte, q to quit")

try:
    while True:
        key = getch()

        if key == 'q':
            print("Exit requested")
            break

        if key.isdigit():
            value = int(key) + 48

            ser.reset_input_buffer()
            ser.write(bytes([value]))

            start = time.time()
            rx = ser.read(1)

            while not rx:
                if time.time() - start > TIMEOUT:
                    print("Timeout")
                    break
                rx = ser.read(1)

            if rx:
                recv = rx[0]
                print(f"Sent {value:08b} (0x{value:02X}) | Received {recv:08b} (0x{recv:02X})")
                print("✓ Match" if recv == value else "✗ Mismatch")

finally:
    ser.close()
    print("Serial port closed safely")
