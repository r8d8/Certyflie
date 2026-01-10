# 🚀 Quick Start Guide - CrazyFlie Ada/SPARK Development

## Step 1: Open in DevContainer

1. Make sure Docker Desktop is running
2. Open this folder in VS Code
3. Click "Reopen in Container" when prompted (or press F1 → "Dev Containers: Reopen in Container")
4. Wait for container to build (first time takes ~5-10 minutes)

## Step 2: Install GNAT Toolchain

### Option A: Automated Installation (Recommended)

```bash
# Inside the container terminal:
cd /workspace/.devcontainer

# Download GNAT Community 2021 ARM ELF from:
# https://www.adacore.com/download
# Place the .tar.gz file in .devcontainer/

# Run the installation script
chmod +x install-gnat.sh
./install-gnat.sh
```

### Option B: Manual Installation

```bash
sudo mkdir -p /opt/GNAT/2021
sudo tar -xzf gnat-*-arm-elf-linux64.tar.gz -C /opt/GNAT/2021 --strip-components=1
```

### Option C: Use Fallback Compiler

The container includes `gcc-arm-none-eabi` which works for basic C/C++ but has limited Ada support.

## Step 3: Initialize Submodules

```bash
git submodule update --init --recursive
```

## Step 4: Build the Firmware

### Using VS Code Tasks (Easy Way)
- Press `Ctrl+Shift+B` to build
- Or press `F1` → "Tasks: Run Task" → "Build (Debug)"

### Using Command Line
```bash
# Debug build
gprbuild -P cf_ada_spark.gpr -p -XBUILD=Debug

# Production build
gprbuild -P cf_ada_spark.gpr -p -XBUILD=Production

# Using the helper script
cd /workspace/.devcontainer
chmod +x build-and-flash.sh
./build-and-flash.sh Debug
```

## Step 5: Flash to Hardware (Optional)

### Method 1: DFU (USB Bootloader)
```bash
# Put device in DFU mode first!
./build-and-flash.sh Debug dfu
```

### Method 2: ST-Link
```bash
./build-and-flash.sh Debug stlink
```

### Method 3: OpenOCD
```bash
./build-and-flash.sh Debug openocd
```

## Common Commands

```bash
# Build
gprbuild -P cf_ada_spark.gpr -p

# Clean
gprclean -P cf_ada_spark.gpr

# Create binary file
arm-eabi-objcopy obj/cflie.elf -O binary obj/cflie.bin

# Flash with DFU
sudo dfu-util -d 0483:df11 -a 0 -s 0x08000000 -D obj/cflie.bin

# Check GNAT version
arm-eabi-gcc --version

# List USB devices
lsusb
```

## Project Structure

```
Certyflie/
├── Ada_Drivers_Library/          # Hardware abstraction (submodule)
│   └── boards/crazyflie/         # CrazyFlie 2.0 board definition
├── crazyflie_support/            # Hardware drivers
│   ├── src/                      # Driver implementations
│   │   ├── motors.*              # Motor control (PWM)
│   │   ├── imu.*                 # IMU (MPU9250)
│   │   ├── leds.*                # LED control
│   │   ├── uart_syslink.*        # UART to NRF radio
│   │   └── ...
│   └── crazyflie_support.gpr     # Support library project
├── src/                          # Application code
│   ├── main.adb                  # Entry point
│   ├── crazyflie_system.*        # System initialization
│   ├── stabilizer.*              # Flight controller
│   ├── commander.*               # Command handling
│   └── ...
├── cf_ada_spark.gpr              # Main project file
└── .devcontainer/                # Docker development environment
```

## Debugging

### Start OpenOCD Server
```bash
openocd -f interface/stlink.cfg -f target/stm32f4x.cfg
```

### Connect with GDB
```bash
gdb-multiarch obj/cflie.elf
(gdb) target extended-remote localhost:3333
(gdb) monitor reset halt
(gdb) load
(gdb) continue
```

### Or use VS Code Debugging
- Press `F5` to start debugging
- Make sure OpenOCD is configured correctly

## Porting to Matek H743

To port this firmware to Matek H743 Slim:

1. **Create board package**: `Ada_Drivers_Library/boards/matek_h743/`
   - Define GPIO pins
   - Define timers and DMA
   - Define I2C/SPI peripherals

2. **Update project file**: `crazyflie_support/crazyflie_support.gpr`
   ```gpr
   with "../Ada_Drivers_Library/boards/matek_h743/matek_h743_full";
   ```

3. **Update hardware config**: `crazyflie_support/src/crazyflie_config.ads`
   - Clock speeds (480 MHz for H7 vs 168 MHz for F4)
   - Peripheral addresses
   - Interrupt priorities

4. **Port sensor drivers**:
   - IMU: MPU9250 → ICM-42688-P or BMI270
   - Baro: LPS25H → DPS310 or BMP388
   - Remove NRF radio code (not used on Matek)

5. **Update pin assignments** in drivers:
   - Motors (PWM channels)
   - LEDs
   - UARTs
   - I2C/SPI

## Troubleshooting

### "gprbuild: command not found"
- GNAT not installed. Run `./install-gnat.sh`
- Or ensure `/opt/GNAT/2021/bin` is in PATH

### "Permission denied" for USB devices
```bash
# Add user to dialout group
sudo usermod -a -G dialout $USER
# Or use sudo for flash commands
```

### Submodules not initialized
```bash
git submodule update --init --recursive
```

### Container build fails
- Check Docker Desktop is running
- Ensure sufficient disk space
- Try: `docker system prune -a`

## Resources

- 📚 [Full DevContainer README](.devcontainer/README.md)
- 🌐 [CrazyFlie Firmware Docs](https://www.bitcraze.io/documentation/repository/crazyflie-firmware/master/)
- 🔧 [Ada Programming Guide](https://www.adacore.com/documentation)
- 🎯 [SPARK Proof Guide](https://docs.adacore.com/spark2014-docs/html/ug/)
- 📖 [STM32H743 Datasheet](https://www.st.com/resource/en/datasheet/stm32h743vi.pdf)
- 🛠️ [Matek H743 Slim](http://www.mateksys.com/?portfolio=h743-slim)

## Next Steps

1. ✅ Build the firmware
2. ✅ Flash to CrazyFlie 2.0 to test
3. 📝 Study the hardware abstraction in `Ada_Drivers_Library/boards/crazyflie/`
4. 🔨 Create new board package for Matek H743
5. 🔄 Port drivers one by one
6. 🧪 Test each subsystem

Happy coding! 🚁✨
