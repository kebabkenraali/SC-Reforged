"""Derive the F-16 photo-cockpit calibration from the ORIGINAL CKPT data.

Reads the measured instrument quads from OBJECTS/F16-CKPT.IFF (FORM:INST /
FORM:ALTI and FORM:AIRS INFO chunks) and compares them with the original
libRealSpace LAYOUT keys used by cockpit_instruments.gd. Prints the lateral
scale that maps original coordinates to the measured CKPT screen positions.

Local/authoritative source: the player's own installation. No game data is
stored in the project.
"""
import os, struct, sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools", "cutscenes"))
import sclib

# Original FORM:CKPT keys from cockpit_instruments.gd (libRealSpace layout).
LAYOUT = {
    "alti": (5.90, -3.535, 0.460),
    "airs": (5.90, -3.535, -0.460),  # original name AIRS = our SPEED key
}


def info_of(form_name):
    d = sclib.get("OBJECTS/F16-CKPT.IFF")
    i = d.find(form_name.encode())
    if i < 0:
        return None
    # IFF chunk: id(4) size(4) then payload; INFO begins after 4 header bytes.
    j = d.find(b"INFO", i)
    if j < 0:
        return None
    size = struct.unpack_from(">I", d, j + 4)[0]
    return d[j + 8:j + 8 + size]


def center(info):
    vals = struct.unpack_from("<4H", info, 0)
    return ((vals[0] + vals[2]) / 2.0, (vals[1] + vals[3]) / 2.0)


def main():
    print("Original F-16 CKPT instrument quads (320x200 screen space):")
    measured = {}
    for name in ("ALTI", "AIRS"):
        info = info_of(name)
        if info is None:
            print(" ", name, "not found")
            continue
        c = center(info)
        measured[name.lower()] = c
        print("  %-4s center=(%.1f, %.1f)  normalized=(%.4f, %.4f)" %
              (name, c[0], c[1], c[0] / 320.0, 1.0 - c[1] / 200.0))
    if len(measured) == 2:
        # Lateral scale from measured CKPT positions: fx = 0.5 + (-z) * k
        k = []
        for key, (_lx, _ly, lz) in LAYOUT.items():
            fx = measured[key][0] / 320.0
            if abs(lz) > 0.01:
                k.append((fx - 0.5) / (-lz))
        scale = sum(k) / len(k)
        print("measured lateral scale k = %.5f" % scale)
        print("This is the source of PHOTO_GAIN.x for ALTI/SPEED; MFD and RAWS")
        print("gain.x values are fitted to the same original key order.")
    print("No data written to the project.")


if __name__ == "__main__":
    main()
