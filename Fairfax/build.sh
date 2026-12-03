#!/usr/bin/env bash

# Find Bits'n'Picas
if command -v bitsnpicas >/dev/null 2>&1; then
	BITSNPICAS="bitsnpicas"
elif test -f BitsNPicas.jar; then
	BITSNPICAS="java -jar BitsNPicas.jar"
elif test -f ../BitsNPicas/BitsNPicas.jar; then
	BITSNPICAS="java -jar ../BitsNPicas/BitsNPicas.jar"
elif test -f ../Workspace/BitsNPicas/BitsNPicas.jar; then
	BITSNPICAS="java -jar ../Workspace/BitsNPicas/BitsNPicas.jar"
elif test -f ../../BitsNPicas/BitsNPicas.jar; then
	BITSNPICAS="java -jar ../../BitsNPicas/BitsNPicas.jar"
elif test -f ../../Workspace/BitsNPicas/BitsNPicas.jar; then
	BITSNPICAS="java -jar ../../Workspace/BitsNPicas/BitsNPicas.jar"
elif test -f ../../../BitsNPicas/BitsNPicas.jar; then
	BITSNPICAS="java -jar ../../../BitsNPicas/BitsNPicas.jar"
elif test -f ../../../Workspace/BitsNPicas/BitsNPicas.jar; then
	BITSNPICAS="java -jar ../../../Workspace/BitsNPicas/BitsNPicas.jar"
elif test -f ../../../../BitsNPicas/BitsNPicas.jar; then
	BITSNPICAS="java -jar ../../../../BitsNPicas/BitsNPicas.jar"
elif test -f ../../../../Workspace/BitsNPicas/BitsNPicas.jar; then
	BITSNPICAS="java -jar ../../../../Workspace/BitsNPicas/BitsNPicas.jar"
else
	echo "Could not find BitsNPicas."
	exit 1
fi

# Find fonttools
if command -v fonttools >/dev/null 2>&1; then
	FONTTOOLS="fonttools"
else
	echo "Could not find fonttools."
	exit 1
fi

STRFTIME="python ../openrelay-tools/tools/strftime.py"
SITELENPANA="python ../openrelay-tools/tools/sitelenpana.py"
BLOCKS="python ../openrelay-tools/tools/blocks.py"
UNIDATA="python ../openrelay-tools/tools/unicodedata.py"
PUAABOOK="python ../openrelay-tools/tools/puaabook.py"
PYPUAA="python ../openrelay-tools/tools/pypuaa.py"

# Clean
rm -f *_base.* Fairfax*.ttf Fairfax*.woff2 Fairfax*.zip
rm -rf fairfax

# Generate patched kbitx
$BITSNPICAS convertbitmap -f kbitx \
	-t 0xF800 -d 0x10FF40-0x10FFC0 \
	-spe 0x0021-0x007E -spc 0x0021-0x007E -spc 0x00B0 \
	-spc 0x3001-0x3002 -spc uni3001.vs2 -spc uni3002.vs2 \
	-spc 0x300C-0x300F -spc 0x309B-0x309C -spc 0xFF9E-0xFF9F \
	-spc 0xF1900-0xF198F -spc 0xF199C-0xF199D -spc 0xF19A0-0xF19FF \
	-spc uF1910.rand01 -spc uF1910.rand02 -spc uF1910.rand03 -spc uF1910.rand04 \
	-spc 0xF1C40-0xF1C7D -spc 0xF1C80-0xF1C9F \
	-s '20XX[.]XX[.]XX' -r `$STRFTIME '%Y.%m.%d'` \
	-s '20XXXXXX' -r `$STRFTIME '%Y%m%d'` \
	-s '20XX' -r `$STRFTIME '%Y'` \
	-o Fairfax_base.kbitx Fairfax.kbitx \
	-o FairfaxBold_base.kbitx FairfaxBold.kbitx \
	-o FairfaxItalic_base.kbitx FairfaxItalic.kbitx \
	-o FairfaxSerif_base.kbitx FairfaxSerif.kbitx

# Generate fea

$SITELENPANA -f Fairfax_base.kbitx \
             -i ../features/sitelenpona.txt \
             -a ../features/sitelenpona-ascii.fea \
             -o ../features/sitelenpona-unicode.fea \
             -g glyphs.html -e Fairfax.eot -t Fairfax.ttf

$SITELENPANA -f Fairfax_base.kbitx \
             -i ../features/sitelenpona.txt \
             -l ../features/titipula.txt \
             -a ../features/titipula-ascii.fea

# Generate ttf
$BITSNPICAS convertbitmap -f ttf \
	-o Fairfax_base.ttf Fairfax_base.kbitx \
	-o FairfaxBold_base.ttf FairfaxBold_base.kbitx \
	-o FairfaxItalic_base.ttf FairfaxItalic_base.kbitx \
	-o FairfaxSerif_base.ttf FairfaxSerif_base.kbitx \
	-s 'Fairfax( Serif)?' -r '$0 Pona' \
	-o FairfaxPona_base.ttf Fairfax_base.kbitx \
	-s ' Pona' -r ' Pula' \
	-o FairfaxPula_base.ttf Fairfax_base.kbitx \
	-s ' Pula' -r ' Hax' \
	-o FairfaxHax_base.ttf Fairfax_base.kbitx \
	-o FairfaxHaxBold_base.ttf FairfaxBold_base.kbitx \
	-o FairfaxHaxItalic_base.ttf FairfaxItalic_base.kbitx \
	-o FairfaxSerifHax_base.ttf FairfaxSerif_base.kbitx \
	-s ' Hax' -r ' SM' -c \
	-o FairfaxSM_base.ttf Fairfax_base.kbitx \
	-o FairfaxSMBold_base.ttf FairfaxBold_base.kbitx \
	-o FairfaxSMItalic_base.ttf FairfaxItalic_base.kbitx \
	-o FairfaxSerifSM_base.ttf FairfaxSerif_base.kbitx

# Add OpenType features
$FONTTOOLS feaLib -o Fairfax.ttf ../features/base.fea Fairfax_base.ttf
$FONTTOOLS feaLib -o FairfaxBold.ttf ../features/base.fea FairfaxBold_base.ttf
$FONTTOOLS feaLib -o FairfaxItalic.ttf ../features/base.fea FairfaxItalic_base.ttf
$FONTTOOLS feaLib -o FairfaxSerif.ttf ../features/base.fea FairfaxSerif_base.ttf
$FONTTOOLS feaLib -o FairfaxPona.ttf ../features/asuki.fea FairfaxPona_base.ttf
$FONTTOOLS feaLib -o FairfaxPula.ttf ../features/atuki.fea FairfaxPula_base.ttf
$FONTTOOLS feaLib -o FairfaxHax.ttf ../features/code.fea FairfaxHax_base.ttf
$FONTTOOLS feaLib -o FairfaxHaxBold.ttf ../features/code.fea FairfaxHaxBold_base.ttf
$FONTTOOLS feaLib -o FairfaxHaxItalic.ttf ../features/code.fea FairfaxHaxItalic_base.ttf
$FONTTOOLS feaLib -o FairfaxSerifHax.ttf ../features/code.fea FairfaxSerifHax_base.ttf
cp FairfaxSM_base.ttf FairfaxSM.ttf
cp FairfaxSMBold_base.ttf FairfaxSMBold.ttf
cp FairfaxSMItalic_base.ttf FairfaxSMItalic.ttf
cp FairfaxSerifSM_base.ttf FairfaxSerifSM.ttf

# Remove intermediate artifacts
rm *_base.kbitx
rm ../features/sitelenpona-ascii.fea
rm ../features/sitelenpona-unicode.fea
rm ../features/titipula-ascii.fea
rm *_base.ttf

# Inject PUAA table
PUAAFLAGS="czuowbanxkkfeypjqvgsittl --no-sylabica-2013 --sylabica-2017 --pua-a-sylabica-2013"
$BLOCKS $PUAAFLAGS > Blocks.txt
$UNIDATA $PUAAFLAGS > UnicodeData.txt
$PUAABOOK -D Blocks.txt UnicodeData.txt -I Fairfax.ttf -O pua.html
$PYPUAA compile -D Blocks.txt UnicodeData.txt \
	-I Fairfax.ttf FairfaxBold.ttf FairfaxItalic.ttf FairfaxSerif.ttf \
	-I FairfaxPona.ttf FairfaxPula.ttf \
	-I FairfaxHax.ttf FairfaxHaxBold.ttf FairfaxHaxItalic.ttf FairfaxSerifHax.ttf \
	-I FairfaxSM.ttf FairfaxSMBold.ttf FairfaxSMItalic.ttf FairfaxSerifSM.ttf
rm Blocks.txt UnicodeData.txt

# Convert to woff2
$FONTTOOLS ttLib Fairfax.ttf --flavor woff2 -o Fairfax.woff2
$FONTTOOLS ttLib FairfaxBold.ttf --flavor woff2 -o FairfaxBold.woff2
$FONTTOOLS ttLib FairfaxItalic.ttf --flavor woff2 -o FairfaxItalic.woff2
$FONTTOOLS ttLib FairfaxSerif.ttf --flavor woff2 -o FairfaxSerif.woff2
$FONTTOOLS ttLib FairfaxPona.ttf --flavor woff2 -o FairfaxPona.woff2
$FONTTOOLS ttLib FairfaxPula.ttf --flavor woff2 -o FairfaxPula.woff2
$FONTTOOLS ttLib FairfaxHax.ttf --flavor woff2 -o FairfaxHax.woff2
$FONTTOOLS ttLib FairfaxHaxBold.ttf --flavor woff2 -o FairfaxHaxBold.woff2
$FONTTOOLS ttLib FairfaxHaxItalic.ttf --flavor woff2 -o FairfaxHaxItalic.woff2
$FONTTOOLS ttLib FairfaxSerifHax.ttf --flavor woff2 -o FairfaxSerifHax.woff2
$FONTTOOLS ttLib FairfaxSM.ttf --flavor woff2 -o FairfaxSM.woff2
$FONTTOOLS ttLib FairfaxSMBold.ttf --flavor woff2 -o FairfaxSMBold.woff2
$FONTTOOLS ttLib FairfaxSMItalic.ttf --flavor woff2 -o FairfaxSMItalic.woff2
$FONTTOOLS ttLib FairfaxSerifSM.ttf --flavor woff2 -o FairfaxSerifSM.woff2

# Create zip
zip Fairfax.zip OFL.txt Fairfax*.ttf Fairfax*.woff2 pua.html

# Create lowercase versions
mkdir fairfax
cp Fairfax.ttf fairfax/fairfax.ttf
cp Fairfax.woff2 fairfax/fairfax.woff2
cp FairfaxBold.ttf fairfax/fairfaxbold.ttf
cp FairfaxBold.woff2 fairfax/fairfaxbold.woff2
cp FairfaxItalic.ttf fairfax/fairfaxitalic.ttf
cp FairfaxItalic.woff2 fairfax/fairfaxitalic.woff2
cp FairfaxSerif.ttf fairfax/fairfaxserif.ttf
cp FairfaxSerif.woff2 fairfax/fairfaxserif.woff2
cp FairfaxPona.ttf fairfax/fairfaxpona.ttf
cp FairfaxPona.woff2 fairfax/fairfaxpona.woff2
cp FairfaxPula.ttf fairfax/fairfaxpula.ttf
cp FairfaxPula.woff2 fairfax/fairfaxpula.woff2
cp FairfaxHax.ttf fairfax/fairfaxhax.ttf
cp FairfaxHax.woff2 fairfax/fairfaxhax.woff2
cp FairfaxHaxBold.ttf fairfax/fairfaxhaxbold.ttf
cp FairfaxHaxBold.woff2 fairfax/fairfaxhaxbold.woff2
cp FairfaxHaxItalic.ttf fairfax/fairfaxhaxitalic.ttf
cp FairfaxHaxItalic.woff2 fairfax/fairfaxhaxitalic.woff2
cp FairfaxSerifHax.ttf fairfax/fairfaxserifhax.ttf
cp FairfaxSerifHax.woff2 fairfax/fairfaxserifhax.woff2
cp FairfaxSM.ttf fairfax/fairfaxsm.ttf
cp FairfaxSM.woff2 fairfax/fairfaxsm.woff2
cp FairfaxSMBold.ttf fairfax/fairfaxsmbold.ttf
cp FairfaxSMBold.woff2 fairfax/fairfaxsmbold.woff2
cp FairfaxSMItalic.ttf fairfax/fairfaxsmitalic.ttf
cp FairfaxSMItalic.woff2 fairfax/fairfaxsmitalic.woff2
cp FairfaxSerifSM.ttf fairfax/fairfaxserifsm.ttf
cp FairfaxSerifSM.woff2 fairfax/fairfaxserifsm.woff2
cp Fairfax.zip fairfax/fairfax.zip
