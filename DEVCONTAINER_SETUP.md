# DevContainer Setup Complete! 🎉

Your CrazyFlie Ada/SPARK development environment is ready!

## What Was Created

### DevContainer Configuration
- `.devcontainer/devcontainer.json` - VS Code devcontainer settings
- `.devcontainer/Dockerfile` - Container image definition
- `.devcontainer/README.md` - Comprehensive setup guide
- `.devcontainer/.dockerignore` - Docker ignore rules
- `.devcontainer/install-gnat.sh` - GNAT toolchain installer
- `.devcontainer/build-and-flash.sh` - Build & flash helper script

### VS Code Configuration
- `.vscode/launch.json` - Debugging configurations (OpenOCD/GDB)
- `.vscode/tasks.json` - Build and flash tasks
- `.vscode/extensions.json` - Recommended extensions

### Documentation
- `QUICKSTART.md` - Quick start guide

## Next Steps

### 1. Open in DevContainer
```
Press F1 → "Dev Containers: Reopen in Container"
```
**OR** Click the notification that appears in VS Code

### 2. After Container Starts
The container will automatically:
- Install basic tools (gcc-arm-none-eabi, openocd, dfu-util, gdb-multiarch)
- Initialize git submodules
- Set up the development environment

### 3. Install GNAT Ada Compiler (Required for Ada/SPARK)
Inside the container:
```bash
cd .devcontainer
# Download GNAT Community 2021 ARM ELF first from adacore.com
./install-gnat.sh
```

### 4. Build & Test
```bash
# Build with VS Code: Press Ctrl+Shift+B
# Or from terminal:
gprbuild -P cf_ada_spark.gpr -p
```

## Container Features

✅ **Development Tools**
- GCC ARM toolchain (fallback for C/C++)
- GNAT Ada compiler (after installation)
- OpenOCD for debugging
- GDB multiarch
- DFU-util for flashing
- ST-Link tools

✅ **VS Code Integration**
- Ada language support
- Cortex-Debug for ARM debugging
- Build tasks (Ctrl+Shift+B)
- Flash tasks
- Debug configurations (F5)

✅ **Hardware Support**
- STM32F4 (CrazyFlie 2.0)
- STM32H7 (Matek H743) - ready to port
- ST-Link debugger
- DFU bootloader
- OpenOCD compatible

## Useful Commands

| Command | Description |
|---------|-------------|
| `Ctrl+Shift+B` | Build project |
| `F5` | Start debugging |
| `F1 → Tasks: Run Task` | Show all tasks |
| `gprbuild -P cf_ada_spark.gpr -p` | Build from terminal |
| `./build-and-flash.sh Debug dfu` | Build & flash via DFU |

## Documentation

- 📖 [Quick Start Guide](QUICKSTART.md)
- 📚 [DevContainer Details](.devcontainer/README.md)
- 🔧 [Hardware Driver Locations](hardware-drivers.md) *(see earlier analysis)*

## Hardware Connection

### For Flashing (DFU Mode):
1. Disconnect battery from CrazyFlie
2. Hold power button
3. Connect USB cable while holding
4. Keep holding for ~5 seconds until LED blinks faster
5. Run: `./build-and-flash.sh Debug dfu`

### For Debugging (ST-Link):
1. Connect ST-Link to CrazyFlie SWD pins
2. Connect ST-Link to computer
3. Press `F5` in VS Code

## Porting to Matek H743

The project is ready to be ported! Key areas:

1. **Board Package** (`Ada_Drivers_Library/boards/matek_h743/`)
   - Pin definitions
   - Clock configuration
   - Peripheral mapping

2. **Hardware Config** (`crazyflie_support/src/crazyflie_config.ads`)
   - STM32H7 specific settings
   - Interrupt priorities
   - Sensor configuration

3. **Drivers**
   - Motor PWM
   - IMU (ICM-42688-P)
   - LEDs
   - UARTs

## Support

If you encounter issues:
1. Check [.devcontainer/README.md](.devcontainer/README.md) for troubleshooting
2. Verify Docker Desktop is running
3. Ensure submodules are initialized: `git submodule update --init --recursive`
4. Check GNAT installation: `arm-eabi-gcc --version`

---

**Ready to fly!** 🚁 Open in DevContainer and start developing!
