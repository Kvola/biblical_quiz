#!/usr/bin/env python3
"""Police manuscrite de l'image à partager -> assets/fonts/Caveat-Medium.ttf

Caveat (SIL OFL 1.1) n'existe qu'en police variable (~400 Ko) : on la fige en
graisse 500 et on ne garde que les caractères des deux Bibles, le latin étendu
et la ponctuation typographique (~120 Ko). Un caractère absent (hébreu des
intertitres du Psaume 119 en anglais) est dessiné par la police du système.

    python3 -m venv /tmp/ft && /tmp/ft/bin/pip install fonttools
    curl -L -o /tmp/Caveat.ttf 'https://github.com/google/fonts/raw/main/ofl/caveat/Caveat%5Bwght%5D.ttf'
    /tmp/ft/bin/python3 scripts/subset_caveat.py /tmp/Caveat.ttf
"""
import gzip
import pathlib
import sys

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

ROOT = pathlib.Path(__file__).resolve().parent.parent


def main(source):
    chars = set()
    for path in (ROOT / 'assets' / 'bible').glob('*.tsv.gz'):
        chars |= set(gzip.open(path, 'rt', encoding='utf-8').read())
    chars |= {chr(c) for c in range(0x20, 0x7F)} | {chr(c) for c in range(0xA0, 0x180)}
    chars |= set('“”‘’«»…–—·•  €')
    font = instantiateVariableFont(TTFont(source), {'wght': 500})
    cmap = font.getBestCmap()
    options = subset.Options()
    options.layout_features = ['*']
    options.name_IDs = ['*']
    options.notdef_outline = True
    subsetter = subset.Subsetter(options)
    subsetter.populate(unicodes=[ord(c) for c in chars if ord(c) in cmap])
    subsetter.subset(font)
    out = ROOT / 'assets' / 'fonts' / 'Caveat-Medium.ttf'
    font.save(out)
    print(f'{out} : {out.stat().st_size} octets')


if __name__ == '__main__':
    main(sys.argv[1])
