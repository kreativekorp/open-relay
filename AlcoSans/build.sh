#!/usr/bin/env bash

# Find FontForge
if command -v fontforge >/dev/null 2>&1; then
	FONTFORGE="fontforge"
elif test -f /Applications/FontForge.app/Contents/Resources/opt/local/bin/fontforge; then
	FONTFORGE="/Applications/FontForge.app/Contents/Resources/opt/local/bin/fontforge"
else
	echo "Could not find FontForge."
	exit 1
fi

# Find fonttools
if command -v fonttools >/dev/null 2>&1; then
	FONTTOOLS="fonttools"
else
	echo "Could not find fonttools."
	exit 1
fi

SFDPATCH="python ../openrelay-tools/tools/sfdpatch.py"
BLOCKS="python ../openrelay-tools/tools/blocks.py"
UNIDATA="python ../openrelay-tools/tools/unicodedata.py"
PUAABOOK="python ../openrelay-tools/tools/puaabook.py"
PYPUAA="python ../openrelay-tools/tools/pypuaa.py"

# Clean
rm -f AlcoSans.sfd-* AlcoSans.ttf AlcoSans.woff2 AlcoSans.zip AlcoSansTmp.*
rm -rf alcosans

# Make timestamped version
$SFDPATCH AlcoSans.sfd patches/timestamp.txt > AlcoSansTmp.sfd

# Generate ttf
$FONTFORGE -lang=ff -c 'i = 1; while (i < $argc); Open($argv[i]); Generate($argv[i]:r + ".ttf", "", 0); i = i+1; endloop' \
	AlcoSansTmp.sfd
mv AlcoSansTmp.ttf AlcoSans.ttf
rm AlcoSansTmp.sfd

# Inject PUAA table
PUAAFLAGS="cwadkkypjqvgtt --no-sylabica-2013 --sylabica-2017 --pua-a-sylabica-2013"
$BLOCKS $PUAAFLAGS > Blocks.txt
$UNIDATA $PUAAFLAGS > UnicodeData.txt
$PUAABOOK -D Blocks.txt UnicodeData.txt -I AlcoSans.ttf -O pua.html
$PYPUAA compile -D Blocks.txt UnicodeData.txt -I AlcoSans.ttf
rm Blocks.txt UnicodeData.txt

# Convert to woff2
$FONTTOOLS ttLib AlcoSans.ttf --flavor woff2 -o AlcoSans.woff2

# Create zip
zip AlcoSans.zip OFL.txt AlcoSans.sfd AlcoSans.ttf AlcoSans.woff2 pua.html

# Create lowercase versions
mkdir alcosans
cp AlcoSans.ttf alcosans/alcosans.ttf
cp AlcoSans.woff2 alcosans/alcosans.woff2
cp AlcoSans.zip alcosans/alcosans.zip
