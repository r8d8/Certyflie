# CrazyFlie Ada/SPARK Development Container

This devcontainer provides a complete development environment for the CrazyFlie Ada/SPARK firmware targeting ARM STM32 microcontrollers.

## Prerequisites

1. **Docker Desktop** installed and running
2. **VS Code** with "Dev Containers" extension
3. **GNAT Community 2021 ARM ELF Toolchain** (see installation instructions below)

## Quick Start

1. Open this workspace in VS Code
2. When prompted, click "Reopen in Container" (or use Command Palette: "Dev Containers: Reopen in Container")
3. Wait for the container to build and start
4. Install GNAT toolchain (see below)

## GNAT Toolchain Installation

The container includes `gcc-arm-none-eabi` as a fallback, but for full Ada/SPARK support, you need GNAT Community.

### Option 1: Download and Install Inside Container (Recommended)

1. Download GNAT Community 2021 ARM ELF from [AdaCore](https://www.adacore.com/download)
2. Inside the container, extract and install to `/opt/GNAT/2021`
   ```bash
   sudo mkdir -p /opt/GNAT/2021
   sudo tar -xzf gnat-*-arm-elf-linux64.tar.gz -C /opt/GNAT/2021 --strip-components=1
   ```

### Option 2: Mount from Host System

Modify `.devcontainer/devcontainer.json` to add a mount:
```json
"mounts": [
  "source=/path/to/your/gnat/2021,target=/opt/GNAT/2021,type=bind,consistency=cached"
]
```

### Option 3: Use a Persistent Volume

```bash
docker volume create gnat-arm-elf
# Install GNAT to this volume once, reuse across containers
```

## Building the Firmware

```bash
# Build the project
gprbuild -P cf_ada_spark.gpr -p

# Build with specific options
gprbuild -P cf_ada_spark.gpr -p -XBUILD=Production -XSENSOR_FUSION=Mahony

# Clean
gprclean -P cf_ada_spark.gpr
```

## Flashing to Hardware

### Using DFU (STM32 Bootloader)

1. Put CrazyFlie in DFU mode:
   - Disconnect battery
   - Hold power button while connecting USB
   - Hold for ~5 seconds until LED blinks faster

2. Flash firmware:
   ```bash
   arm-eabi-objcopy obj/cflie.elf -O binary obj/cflie.bin
   sudo dfu-util -d 0483:df11 -a 0 -s 0x08000000 -D obj/cflie.bin
   ```

### Using ST-Link

```bash
st-flash write obj/cflie.bin 0x8000000
```

### Using OpenOCD

```bash
openocd -f interface/stlink.cfg -f target/stm32f4x.cfg \
  -c "program obj/cflie.elf verify reset exit"
```

## USB Device Access

To access USB devices (for flashing) from the container:

### Linux Host
```bash
# Run container with --privileged or add device access
docker run --device=/dev/ttyUSB0 ...
```

### Windows/Mac Host
USB passthrough may require additional configuration. Consider:
- Docker Desktop USB forwarding features
- WSL2 USB/IP for Windows
- Running flash commands on host

## Project Structure

```
.
├── Ada_Drivers_Library/     # Board support package (submodule)
├── crazyflie_support/       # Hardware drivers
│   └── src/                 # Motor, IMU, UART, LED drivers
├── src/                     # Application code
│   ├── main.adb             # Entry point
│   ├── crazyflie_system.*   # System initialization
│   ├── stabilizer.*         # Flight controller
│   └── ...
├── cf_ada_spark.gpr         # Main project file
└── .devcontainer/           # This directory
```

## Porting to Matek H743

To port this firmware to Matek H743:

1. Create new board package in `Ada_Drivers_Library/boards/matek_h743/`
2. Update hardware definitions:
   - GPIO pins for motors, LEDs, UARTs
   - Timer channels for PWM
   - I2C/SPI for sensors
   - DMA streams
3. Modify `crazyflie_support.gpr` to reference new board
4. Update sensor drivers for H743's IMU (ICM-42688-P)
5. Adjust clock configuration for STM32H7 (480 MHz vs 168 MHz)

## Debugging

The container includes GDB multiarch and OpenOCD for debugging.

### Using GDB + OpenOCD
```bash
# Terminal 1: Start OpenOCD
openocd -f interface/stlink.cfg -f target/stm32f4x.cfg

# Terminal 2: Start GDB
gdb-multiarch obj/cflie.elf
(gdb) target extended-remote localhost:3333
(gdb) monitor reset halt
(gdb) load
(gdb) continue
```

### Using VS Code Cortex-Debug Extension

Install the "Cortex-Debug" extension and add launch configuration to `.vscode/launch.json`.

## Troubleshooting

### "gprbuild: command not found"
- Ensure GNAT Community is properly installed to `/opt/GNAT/2021`
- Check that PATH includes `/opt/GNAT/2021/bin`

### USB Device Permission Denied
- On Linux: Add your user to `dialout` group
- Use `sudo` for dfu-util/st-flash commands
- Or configure udev rules

### Submodules Not Initialized
```bash
git submodule update --init --recursive
```

## Additional Resources

- [CrazyFlie Documentation](https://www.bitcraze.io/documentation/repository/crazyflie-firmware/master/)
- [Ada Programming Language](https://www.adacore.com/about-ada)
- [SPARK Proof Language](https://www.adacore.com/about-spark)
- [STM32H743 Reference Manual](https://www.st.com/resource/en/reference_manual/dm00176879.pdf)
- [Matek H743 Slim](http://www.mateksys.com/?portfolio=h743-slim)
