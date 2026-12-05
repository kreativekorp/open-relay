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
rm -f KreativeSquare.sfd-* KreativeSquareTmp.* *.ttf *.eot *.woff *.woff2 *.zip
rm -rf kreativesquare

# Make timestamped version
$SFDPATCH KreativeSquare.sfd patches/timestamp.txt > KreativeSquareTmp.sfd

# Make strict monospace version
$SFDPATCH KreativeSquareTmp.sfd patches/strictmono.txt > KreativeSquareSM.sfd

# Generate ttf
$FONTFORGE -lang=ff -c 'i = 1; while (i < $argc); Open($argv[i]); Generate($argv[i]:r + ".ttf", "", 0); i = i+1; endloop' \
	KreativeSquareTmp.sfd KreativeSquareSM.sfd

# Add OpenType features
$FONTTOOLS feaLib -o KreativeSquare.ttf ksquare.fea KreativeSquareTmp.ttf

# Remove intermediate artifacts
rm KreativeSquareSM.sfd
rm KreativeSquareTmp.sfd
rm KreativeSquareTmp.ttf

# Convert to eot
$TTF2EOT < KreativeSquare.ttf > KreativeSquare.eot
$TTF2EOT < KreativeSquareSM.ttf > KreativeSquareSM.eot

# Convert to woff
$FONTTOOLS ttLib KreativeSquare.ttf --flavor woff -o KreativeSquare.woff
$FONTTOOLS ttLib KreativeSquareSM.ttf --flavor woff -o KreativeSquareSM.woff

# Convert to woff2
$FONTTOOLS ttLib KreativeSquare.ttf --flavor woff2 -o KreativeSquare.woff2
$FONTTOOLS ttLib KreativeSquareSM.ttf --flavor woff2 -o KreativeSquareSM.woff2

# Inject PUAA table
PUAAFLAGS="
	--block-sextants-zvbi
	--block-sextants-unscii
	--hex-byte-pictures
	--modular-font-elements
	--box-drawing-extended
	--fill-patterns
	--shade-quadrants
	--sixel-graphics
	--block-sextants-fairfax
	--block-octants-fairfax
	--c1-control-pictures
	--mathematical-symbols-appendix
	--commander-x16-symbols
	--kreative-software-private-use-f6
	--apple-mousetext-characters
	--kreative-software-private-use-f7
	--kreative-software-private-use-f8
	--klingon
	--latin-presentation-forms
	--betty-boop
	--kreative-software-private-use-ff0
	--domino-tiles-extended
	--powerline-symbols
	--rayalaka-color-symbols
	--kreative-software-private-use-ff1
	--seven-segment-display-patterns
	--symbols-for-legacy-computing-appendix
"
$BLOCKS $PUAAFLAGS > Blocks.txt
$UNIDATA $PUAAFLAGS > UnicodeData.txt
$PUAABOOK -D Blocks.txt UnicodeData.txt -I KreativeSquare.ttf -O pua.html
$PYPUAA compile -D Blocks.txt UnicodeData.txt -I KreativeSquare.ttf KreativeSquareSM.ttf
rm Blocks.txt UnicodeData.txt

# Create zip
zip KreativeSquare.zip OFL.txt *.ttf *.eot *.woff *.woff2 pua.html

# Create lowercase versions
mkdir kreativesquare
cp KreativeSquare.ttf kreativesquare/kreativesquare.ttf
cp KreativeSquare.eot kreativesquare/kreativesquare.eot
cp KreativeSquareSM.ttf kreativesquare/kreativesquaresm.ttf
cp KreativeSquareSM.eot kreativesquare/kreativesquaresm.eot
cp KreativeSquare.zip kreativesquare/kreativesquare.zip
