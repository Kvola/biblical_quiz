#!/usr/bin/env python3
"""Polices de l'image à partager -> assets/fonts/

Écritures « Manuscrite » (Caveat) et « Calligraphie » (Great Vibes), toutes deux
SIL OFL 1.1. On ne garde que les caractères des deux Bibles, le latin étendu et
la ponctuation typographique (~120 Ko chacune). Caveat n'existe qu'en police
variable : elle est figée en graisse 500. Un caractère absent (hébreu des
intertitres du Psaume 119 en anglais) est dessiné par la police du système.

    python3 -m venv /tmp/ft && /tmp/ft/bin/pip install fonttools
    curl -L -o /tmp/Caveat.ttf 'https://github.com/google/fonts/raw/main/ofl/caveat/Caveat%5Bwght%5D.ttf'
    curl -L -o /tmp/GreatVibes.ttf 'https://github.com/google/fonts/raw/main/ofl/greatvibes/GreatVibes-Regular.ttf'
    /tmp/ft/bin/python3 scripts/subset_fonts.py caveat /tmp/Caveat.ttf
    /tmp/ft/bin/python3 scripts/subset_fonts.py greatvibes /tmp/GreatVibes.ttf
"""
import gzip
import pathlib
import sys

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

ROOT = pathlib.Path(__file__).resolve().parent.parent

# nom -> (fichier produit, graisse à figer pour une police variable)
FONTS = {
    'caveat': ('Caveat-Medium.ttf', 500),
    'greatvibes': ('GreatVibes-Regular.ttf', None),
}


def main(name, source):
    out_name, weight = FONTS[name]
    chars = set()
    for path in (ROOT / 'assets' / 'bible').glob('*.tsv.gz'):
        chars |= set(gzip.open(path, 'rt', encoding='utf-8').read())
    chars |= {chr(c) for c in range(0x20, 0x7F)} | {chr(c) for c in range(0xA0, 0x180)}
    chars |= set('“”‘’«»…–—·•  €')
    font = TTFont(source)
    if weight is not None:
        font = instantiateVariableFont(font, {'wght': weight})
    cmap = font.getBestCmap()
    options = subset.Options()
    options.layout_features = ['*']
    options.name_IDs = ['*']
    options.notdef_outline = True
    subsetter = subset.Subsetter(options)
    subsetter.populate(unicodes=[ord(c) for c in chars if ord(c) in cmap])
    subsetter.subset(font)
    out = ROOT / 'assets' / 'fonts' / out_name
    font.save(out)
    print(f'{out} : {out.stat().st_size} octets')


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
