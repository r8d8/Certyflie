#!/bin/bash
# Quick build and flash script for CrazyFlie firmware

set -e

BUILD_TYPE="${1:-Debug}"
FLASH_METHOD="${2:-none}"

echo "=========================================="
echo "CrazyFlie Build & Flash Script"
echo "=========================================="
echo "Build Type: $BUILD_TYPE"
echo "Flash Method: $FLASH_METHOD"
echo ""

# Clean previous build
echo "Cleaning previous build..."
gprclean -P cf_ada_spark.gpr

# Build firmware
echo "Building firmware..."
gprbuild -P cf_ada_spark.gpr -p -XBUILD="$BUILD_TYPE" -XSENSOR_FUSION=Mahony

# Create binary file
echo "Creating binary file..."
if command -v arm-eabi-objcopy &> /dev/null; then
    arm-eabi-objcopy obj/cflie.elf -O binary obj/cflie.bin
elif command -v arm-none-eabi-objcopy &> /dev/null; then
    arm-none-eabi-objcopy obj/cflie.elf -O binary obj/cflie.bin
else
    echo "ERROR: No objcopy tool found!"
    exit 1
fi

echo "Build complete: obj/cflie.elf, obj/cflie.bin"
echo ""

# Flash if requested
case "$FLASH_METHOD" in
    dfu)
        echo "Flashing with DFU..."
        echo "Make sure device is in DFU mode!"
        sleep 2
        sudo dfu-util -d 0483:df11 -a 0 -s 0x08000000 -D obj/cflie.bin
        ;;
    stlink)
        echo "Flashing with ST-Link..."
        st-flash write obj/cflie.bin 0x8000000
        ;;
    openocd)
        echo "Flashing with OpenOCD..."
        openocd -f interface/stlink.cfg -f target/stm32f4x.cfg \
            -c "program obj/cflie.elf verify reset exit"
        ;;
    none)
        echo "Skipping flash. To flash, run:"
        echo "  ./build-and-flash.sh $BUILD_TYPE [dfu|stlink|openocd]"
        ;;
    *)
        echo "Unknown flash method: $FLASH_METHOD"
        echo "Usage: $0 [Debug|Production] [dfu|stlink|openocd|none]"
        exit 1
        ;;
esac

echo ""
echo "=========================================="
echo "Done!"
echo "=========================================="
