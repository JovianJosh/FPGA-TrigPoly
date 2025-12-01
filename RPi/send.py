import lgpio
import time

gpio = lgpio.gpiochip_open(0)

TX = 23
RX = 24
baud = 115200
bit_time = 1.0 / baud
rst_pin = 25

lgpio.gpio_claim_output(gpio, TX)
lgpio.gpio_claim_input(gpio, RX)
lgpio.gpio_claim_output(gpio, rst_pin)

def uart_write_byte(b):
    # Start bit
    lgpio.gpio_write(gpio, TX, 0)
    time.sleep(bit_time)

    # Data bits (LSB first)
    for i in range(8):
        bit = (b >> i) & 1
        lgpio.gpio_write(gpio, TX, bit)
        time.sleep(bit_time)

    # Stop bit
    lgpio.gpio_write(gpio, TX, 1)
    time.sleep(bit_time)

print("Set RST pin")
lgpio.gpio_write(gpio, rst_pin, 1)
time.sleep(2)
print("Clear RST pin")
lgpio.gpio_write(gpio, rst_pin, 0)
print("Write A to UART")
uart_write_byte(ord('A'))

print("Close")
lgpio.gpiochip_close(gpio)