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
SITELENPANA="python ../openrelay-tools/tools/sitelenpana.py"
BLOCKS="python ../openrelay-tools/tools/blocks.py"
UNIDATA="python ../openrelay-tools/tools/unicodedata.py"
PUAABOOK="python ../openrelay-tools/tools/puaabook.py"
PYPUAA="python ../openrelay-tools/tools/pypuaa.py"
TTFHACK="python ../openrelay-tools/tools/ttfhack.py"

# Clean
rm -f *.sfd-* *Tmp* *_base.* *.ttf *.eot *.woff *.woff2 *.zip
rm -rf fairfaxhd Android BoundsHack/*.ttf

# Generate patched SFD files for each variant
$SFDPATCH FairfaxHD.sfd patches/base.txt > FairfaxHD_base.sfd
$SFDPATCH FairfaxHD_base.sfd patches/nocjk-newname.txt > FairfaxHD_NoCJK_NewName_base.sfd
$SFDPATCH FairfaxHD_base.sfd patches/nocjk-samename.txt > FairfaxHD_NoCJK_SameName_base.sfd
$SFDPATCH FairfaxHD_base.sfd patches/asuki.txt > FairfaxPonaHD_base.sfd
$SFDPATCH FairfaxHD_base.sfd patches/atuki.txt > FairfaxPulaHD_base.sfd
$SFDPATCH FairfaxHD_base.sfd patches/ligatures.txt > FairfaxHaxHD_base.sfd
$SFDPATCH FairfaxHD_base.sfd patches/strictmono.txt > FairfaxSMHD_base.sfd

# Generate fea
grep -v cjkMark ../features/marks.fea > ../features/marks-nocjk.fea
grep -v uni300 ../features/sequences.fea > ../features/sequences-nocjk.fea
grep -E -v "uni(30|4E|51|FF)" ../features/sitelenpona.txt > ../features/sitelenpona-nocjk.txt

$SITELENPANA -f FairfaxHD_NoCJK_NewName_base.sfd \
             -i ../features/sitelenpona-nocjk.txt \
             -o ../features/sitelenpona-nocjk.fea

$SITELENPANA -f FairfaxPonaHD_base.sfd \
             -i ../features/sitelenpona.txt \
             -a ../features/sitelenpona-ascii.fea \
             -o ../features/sitelenpona-unicode.fea \
             -g glyphs.html -e FairfaxHD.eot -t FairfaxHD.ttf

$SITELENPANA -f FairfaxPulaHD_base.sfd \
             -i ../features/sitelenpona.txt \
             -l ../features/titipula.txt \
             -a ../features/titipula-ascii.fea

# Generate ttf
$FONTFORGE -lang=ff -c 'i = 1; while (i < $argc); Open($argv[i]); Generate($argv[i]:r + ".ttf", "", 0); i = i+1; endloop' \
	FairfaxHD_base.sfd \
	FairfaxHD_NoCJK_NewName_base.sfd \
	FairfaxHD_NoCJK_SameName_base.sfd \
	FairfaxPonaHD_base.sfd \
	FairfaxPulaHD_base.sfd \
	FairfaxHaxHD_base.sfd \
	FairfaxSMHD_base.sfd

# Add OpenType features
$FONTTOOLS feaLib -o FairfaxHD.ttf ../features/base.fea FairfaxHD_base.ttf
$FONTTOOLS feaLib -o FairfaxHD-NoCJK-NewName.ttf ../features/nocjk.fea FairfaxHD_NoCJK_NewName_base.ttf
$FONTTOOLS feaLib -o FairfaxHD-NoCJK-SameName.ttf ../features/nocjk.fea FairfaxHD_NoCJK_SameName_base.ttf
$FONTTOOLS feaLib -o FairfaxPonaHD.ttf ../features/asuki.fea FairfaxPonaHD_base.ttf
$FONTTOOLS feaLib -o FairfaxPulaHD.ttf ../features/atuki.fea FairfaxPulaHD_base.ttf
$FONTTOOLS feaLib -o FairfaxHaxHD.ttf ../features/code.fea FairfaxHaxHD_base.ttf
cp FairfaxSMHD_base.ttf FairfaxSMHD.ttf

# Remove intermediate artifacts
rm *_base.sfd
rm ../features/marks-nocjk.fea
rm ../features/sequences-nocjk.fea
rm ../features/sitelenpona-nocjk.txt
rm ../features/sitelenpona-ascii.fea
rm ../features/sitelenpona-nocjk.fea
rm ../features/sitelenpona-unicode.fea
rm ../features/titipula-ascii.fea
rm *_base.ttf

# Convert to eot
$TTF2EOT < FairfaxHD.ttf > FairfaxHD.eot
$TTF2EOT < FairfaxHD-NoCJK-NewName.ttf > FairfaxHD-NoCJK-NewName.eot
$TTF2EOT < FairfaxHD-NoCJK-SameName.ttf > FairfaxHD-NoCJK-SameName.eot
$TTF2EOT < FairfaxPonaHD.ttf > FairfaxPonaHD.eot
$TTF2EOT < FairfaxPulaHD.ttf > FairfaxPulaHD.eot
$TTF2EOT < FairfaxHaxHD.ttf > FairfaxHaxHD.eot
$TTF2EOT < FairfaxSMHD.ttf > FairfaxSMHD.eot

# Convert to woff
$FONTTOOLS ttLib FairfaxHD.ttf --flavor woff -o FairfaxHD.woff
$FONTTOOLS ttLib FairfaxHD-NoCJK-NewName.ttf --flavor woff -o FairfaxHD-NoCJK-NewName.woff
$FONTTOOLS ttLib FairfaxHD-NoCJK-SameName.ttf --flavor woff -o FairfaxHD-NoCJK-SameName.woff
$FONTTOOLS ttLib FairfaxPonaHD.ttf --flavor woff -o FairfaxPonaHD.woff
$FONTTOOLS ttLib FairfaxPulaHD.ttf --flavor woff -o FairfaxPulaHD.woff
$FONTTOOLS ttLib FairfaxHaxHD.ttf --flavor woff -o FairfaxHaxHD.woff
$FONTTOOLS ttLib FairfaxSMHD.ttf --flavor woff -o FairfaxSMHD.woff

# Convert to woff2
$FONTTOOLS ttLib FairfaxHD.ttf --flavor woff2 -o FairfaxHD.woff2
$FONTTOOLS ttLib FairfaxHD-NoCJK-NewName.ttf --flavor woff2 -o FairfaxHD-NoCJK-NewName.woff2
$FONTTOOLS ttLib FairfaxHD-NoCJK-SameName.ttf --flavor woff2 -o FairfaxHD-NoCJK-SameName.woff2
$FONTTOOLS ttLib FairfaxPonaHD.ttf --flavor woff2 -o FairfaxPonaHD.woff2
$FONTTOOLS ttLib FairfaxPulaHD.ttf --flavor woff2 -o FairfaxPulaHD.woff2
$FONTTOOLS ttLib FairfaxHaxHD.ttf --flavor woff2 -o FairfaxHaxHD.woff2
$FONTTOOLS ttLib FairfaxSMHD.ttf --flavor woff2 -o FairfaxSMHD.woff2

# Inject PUAA table
PUAAFLAGS="
	--tengwar
	--cirth
	--kinya
	--ilianore
	--syai
	--verdurian
	--aui
	--amman-iar
	--xaini
	--mizarian
	--zirinka
	--sarkai
	--thelwik
	--olaetyan
	--niskloz
	--kazat-akkorou
	--kazvarad
	--zarkhand
	--rozhxh
	--kelwathi
	--saklor
	--rynnan
	--alzetjan
	--telarasso
	--gargoyle
	--ophidian
	--seussian-latin-extensions
	--sylabica-2017
	--ewellic
	--amlin
	--unifon
	--solresol
	--visible-speech
	--monofon
	--dni
	--aurebesh
	--tonal
	--glaitha-a
	--glaitha-b
	--lhenazi
	--wanya
	--orokin
	--standard-galactic
	--braille-extended
	--cistercian-numerals
	--lapointe-hexadecimal-numerals
	--martin-hexadecimal-numerals
	--cylenian
	--syrrin
	--graflect
	--whitaker-hexadecimal-numerals
	--deini
	--niji
	--iranic
	--tassarunese
	--zese
	--grawlixes
	--block-sextants-zvbi
	--block-sextants-unscii
	--hex-byte-pictures
	--kamakawi
	--box-drawing-extended
	--fill-patterns
	--shade-quadrants
	--sixel-graphics
	--block-sextants-fairfax
	--block-octants-fairfax
	--c1-control-pictures
	--ath
	--kodo-symbols
	--mathematical-symbols-appendix
	--camp-duodecimal-numerals
	--tally-marks
	--geomantic-figures
	--c64-os-symbols
	--commander-x16-symbols
	--kreative-software-private-use-f6
	--apple-mousetext-characters
	--kreative-software-private-use-f7
	--kreative-software-private-use-f8
	--aiha
	--klingon
	--kinya-syllables
	--pikto
	--derani
	--braille-supplement
	--sitelen-pona
	--shidinn
	--titi-pula
	--sitelen-pona-radicals
	--yapiri
	--sadalian
	--quikscript
	--hacm
	--liparxe
	--shaleian
	--zbalermorna
	--modifier-tone-letter-presentation-forms
	--latin-presentation-forms
	--betty-boop
	--tengwar-presentation-forms
	--niskloz-presentation-forms
	--ophidian-presentation-forms
	--pua-a-sylabica-2013
	--ewellic-presentation-forms
	--shaleian-presentation-forms
	--kreative-software-private-use-ff0
	--domino-tiles-extended
	--powerline-symbols
	--rayalaka-color-symbols
	--kreative-software-private-use-ff1
	--ihatemysalf
	--tahano-veno
	--aliphbepf
	--voynich
	--jurgenschmidt
	--derani-presentation-forms
	--seven-segment-display-patterns
	--pico-8-symbols
	--pico-8-number-forms
	--number-forms-appendix
	--aiha-presentation-forms
	--sitelen-pona-presentation-forms-a
	--sitelen-pona-presentation-forms-b
	--symbols-for-legacy-computing-appendix
	--sitelen-pona-presentation-forms-c
	--sitelen-pona-presentation-forms-d
	--halfwidth-and-fullwidth-forms-appendix-a
"
$BLOCKS $PUAAFLAGS > Blocks.txt
$UNIDATA $PUAAFLAGS > UnicodeData.txt
$PUAABOOK -D Blocks.txt UnicodeData.txt charts.txt -I FairfaxHD.ttf -O pua.html
$PYPUAA compile -D Blocks.txt UnicodeData.txt -I \
	FairfaxHD.ttf \
	FairfaxHD-NoCJK-NewName.ttf \
	FairfaxHD-NoCJK-SameName.ttf \
	FairfaxPonaHD.ttf \
	FairfaxPulaHD.ttf \
	FairfaxHaxHD.ttf \
	FairfaxSMHD.ttf
rm Blocks.txt UnicodeData.txt

# Create bounds hacked version
$TTFHACK if=FairfaxHD.ttf yMin=-544 yMax=1308 of=BoundsHack/FairfaxHD.ttf
$TTFHACK if=FairfaxHD-NoCJK-NewName.ttf yMin=-544 yMax=1308 of=BoundsHack/FairfaxHD-NoCJK-NewName.ttf
$TTFHACK if=FairfaxHD-NoCJK-SameName.ttf yMin=-544 yMax=1308 of=BoundsHack/FairfaxHD-NoCJK-SameName.ttf
$TTFHACK if=FairfaxPonaHD.ttf yMin=-544 yMax=1308 of=BoundsHack/FairfaxPonaHD.ttf
$TTFHACK if=FairfaxPulaHD.ttf yMin=-544 yMax=1308 of=BoundsHack/FairfaxPulaHD.ttf
$TTFHACK if=FairfaxHaxHD.ttf yMin=-544 yMax=1308 of=BoundsHack/FairfaxHaxHD.ttf
$TTFHACK if=FairfaxSMHD.ttf yMin=-544 yMax=1308 of=BoundsHack/FairfaxSMHD.ttf

# Create zip
zip FairfaxHD.zip OFL.txt \
	*.ttf *.eot *.woff *.woff2 \
	BoundsHack/* pua.html
cp FairfaxHD.zip FairfaxPonaHD.zip
cp FairfaxHD.zip FairfaxPulaHD.zip
cp FairfaxHD.zip FairfaxHaxHD.zip
cp FairfaxHD.zip FairfaxSMHD.zip

# Create lowercase versions
mkdir fairfaxhd
cp FairfaxHD.ttf fairfaxhd/fairfaxhd.ttf
cp FairfaxHD.eot fairfaxhd/fairfaxhd.eot
cp FairfaxHD.zip fairfaxhd/fairfaxhd.zip
cp FairfaxPonaHD.ttf fairfaxhd/fairfaxponahd.ttf
cp FairfaxPonaHD.eot fairfaxhd/fairfaxponahd.eot
cp FairfaxPonaHD.zip fairfaxhd/fairfaxponahd.zip
cp FairfaxPulaHD.ttf fairfaxhd/fairfaxpulahd.ttf
cp FairfaxPulaHD.eot fairfaxhd/fairfaxpulahd.eot
cp FairfaxPulaHD.zip fairfaxhd/fairfaxpulahd.zip
cp FairfaxHaxHD.ttf fairfaxhd/fairfaxhaxhd.ttf
cp FairfaxHaxHD.eot fairfaxhd/fairfaxhaxhd.eot
cp FairfaxHaxHD.zip fairfaxhd/fairfaxhaxhd.zip
cp FairfaxSMHD.ttf fairfaxhd/fairfaxsmhd.ttf
cp FairfaxSMHD.eot fairfaxhd/fairfaxsmhd.eot
cp FairfaxSMHD.zip fairfaxhd/fairfaxsmhd.zip
