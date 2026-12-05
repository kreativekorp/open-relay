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

# Find ttf2eot
if command -v ttf2eot >/dev/null 2>&1; then
	TTF2EOT="ttf2eot"
else
	echo "Could not find ttf2eot."
	exit 1
fi

SFDPATCH="python ../openrelay-tools/tools/sfdpatch.py"
BLOCKS="python ../openrelay-tools/tools/blocks.py"
UNIDATA="python ../openrelay-tools/tools/unicodedata.py"
PUAABOOK="python ../openrelay-tools/tools/puaabook.py"
PYPUAA="python ../openrelay-tools/tools/pypuaa.py"

# Clean
rm -f Constructium.sfd-* ConstructiumTmp.* *.ttf *.eot *.woff *.woff2 *.zip
rm -rf constructium

# Make timestamped version
$SFDPATCH Constructium.sfd patches/timestamp.txt > ConstructiumTmp.sfd

# Generate ttf
$FONTFORGE -lang=ff -c 'i = 1; while (i < $argc); Open($argv[i]); Generate($argv[i]:r + ".ttf", "", 0); i = i+1; endloop' \
	ConstructiumTmp.sfd
mv ConstructiumTmp.ttf Constructium.ttf
rm ConstructiumTmp.sfd

# Convert to eot
$TTF2EOT < Constructium.ttf > Constructium.eot

# Convert to woff
$FONTTOOLS ttLib Constructium.ttf --flavor woff -o Constructium.woff

# Convert to woff2
$FONTTOOLS ttLib Constructium.ttf --flavor woff2 -o Constructium.woff2

# Inject PUAA table
PUAAFLAGS="
	--tengwar
	--cirth
	--amman-iar
	--olaetyan
	--seussian-latin-extensions
	--sylabica-2017
	--ewellic
	--unifon
	--solresol
	--dni
	--tonal
	--glaitha-a
	--glaitha-b
	--lapointe-hexadecimal-numerals
	--martin-hexadecimal-numerals
	--whitaker-hexadecimal-numerals
	--deini
	--kamakawi
	--mathematical-symbols-appendix
	--kreative-software-private-use-f6
	--kreative-software-private-use-f7
	--kreative-software-private-use-f8
	--aiha
	--klingon
	--latin-presentation-forms
	--tengwar-presentation-forms
	--pua-a-sylabica-2013
	--ewellic-presentation-forms
	--kreative-software-private-use-ff0
	--kreative-software-private-use-ff1
	--aliphbepf
	--pico-8-number-forms
	--number-forms-appendix
	--aiha-presentation-forms
	--symbols-for-legacy-computing-appendix
"
$BLOCKS $PUAAFLAGS > Blocks.txt
$UNIDATA $PUAAFLAGS > UnicodeData.txt
$PUAABOOK -D Blocks.txt UnicodeData.txt -I Constructium.ttf -O pua.html
$PYPUAA compile -D Blocks.txt UnicodeData.txt -I Constructium.ttf
rm Blocks.txt UnicodeData.txt

# Create zip
zip Constructium.zip OFL.txt *.ttf *.eot *.woff *.woff2 pua.html

# Create lowercase versions
mkdir constructium
cp Constructium.ttf constructium/constructium.ttf
cp Constructium.eot constructium/constructium.eot
cp Constructium.zip constructium/constructium.zip
