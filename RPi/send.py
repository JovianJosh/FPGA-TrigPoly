import serial
import time

# Setup hardware UART
ser = serial.Serial(
    port='/dev/serial0',  # or '/dev/ttyAMA0' for older Pi
    baudrate=115200,
    parity=serial.PARITY_NONE,
    stopbits=serial.STOPBITS_ONE,
    bytesize=serial.EIGHTBITS,
    timeout=1
)

# Send data via hardware UART
print("Sending 'A' to UART")
ser.write(b'A')  # Send byte 'A'

# Optional: Read response
# response = ser.read()
# print(f"Received: {response}")

# Cleanup
ser.close()
print("Done")