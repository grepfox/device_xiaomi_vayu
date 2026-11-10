#!/usr/bin/env python3
"""Pack stock bdwlan.* files into an ath10k board-2.bin (one entry per QMI board id).

bdwlan.bXX -> board id 0xXX, bdwlan.XXX -> 0xXXX, bdwlan.bin -> 0xff (unprogrammed).
usage: mkboard2.py <dir with bdwlan.*> <out board-2.bin>
"""
import os, struct, sys

def ie(ie_id, data):
    pad = (-len(data)) % 4
    return struct.pack('<II', ie_id, len(data)) + data + b'\0' * pad

src, out = sys.argv[1], sys.argv[2]
blob = b'QCA-ATH10K-BOARD\0'
blob += b'\0' * ((-len(blob)) % 4)
for name in sorted(os.listdir(src)):
    if not name.startswith('bdwlan.'):
        continue
    ext = name.split('.', 1)[1]
    board_id = 0xff if ext == 'bin' else int(ext[1:] if ext[0] == 'b' else ext, 16)
    data = open(os.path.join(src, name), 'rb').read()
    bname = 'bus=snoc,qmi-board-id=%x' % board_id
    blob += ie(0, ie(0, bname.encode()) + ie(1, data))  # BOARD{NAME, DATA}
open(out, 'wb').write(blob)
