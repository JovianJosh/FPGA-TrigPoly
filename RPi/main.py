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
        ch = sys.stdin.read(1)
        return ch
    finally:
        termios.tcsetattr(fd, termios.TCSADRAIN, old_settings)

ser = serial.Serial(PORT, BAUDRATE, timeout=0.1)

def send_ascii(value):
    ser.reset_input_buffer()
    ser.write(bytes([value]))

    start_time = time.time()
    rx = ser.read(1)

    while not rx:
        if time.time() - start_time > TIMEOUT:
            print("Timeout")
            break
        rx = ser.read(1)
    
    if rx:
        recv = rx[0]
        print(f"Sent {value:08b} (0x{value:02X}) | Received {recv:08b} (0x{recv:02X})")
        print("✓ Match" if recv == value else "✗ Mismatch")

print("Press")
print("=" * 50)
print("NORMAL MODE")
print("0 until 9 for number,")
print("x for variable,")
print("backspace/delete for backspace,")
print("+/-/^ for operator, ")
print(". for comma,")
print("[space] to go back to main menu")
print("[enter] to select")
print("w/a/s/d to navigate up down")
print(">/< to change control to right/left")
print("q to quit")

print("GRAPHIC MODE")
print("(Left) i/j/k/l to zoom in zoom out graphic")
print("(Right) w/a/s/d to move around the graph")
print("(Right) [space] to reset to center")


try:
    while True:
        key = getch()
        print(ord(key))

        if key == 'q':
            print("Exit requested")
            break

        if key in ('\x08', '\x7f'):
            send_ascii(0x08)
        
        if ord(key) == 13:
            send_ascii(0x0D)

        if key.isdigit() or key in ('x', '+', '-', '^', ".", "w", "a", "s", "d", " ", "i", "j", "k", "l", '>', '<'):
            value = ord(key)
            send_ascii(value)

finally:
    ser.close()
    print("Serial port closed safely")
