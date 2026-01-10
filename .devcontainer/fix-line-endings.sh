#!/bin/bash
# Fix Windows line endings (CRLF) to Unix line endings (LF) for Ada source files

echo "Converting line endings for Ada source files..."

# Find and convert all .ads, .adb, and .gpr files
find /workspace -type f \( -name '*.ads' -o -name '*.adb' -o -name '*.gpr' \) -exec dos2unix {} \; 2>/dev/null

echo "✅ Line endings fixed!"
echo ""
echo "You can now build without style warnings:"
echo "  gprbuild -P cf_ada_spark.gpr -p -XBUILD=Debug -XSENSOR_FUSION=Mahony"
