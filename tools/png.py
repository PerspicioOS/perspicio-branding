"""PNGs simples (sombra da janela, caixa de senha do Plymouth) sem dependências externas."""
import math
import struct
import zlib


def write(path, w, h, pixel):
    rows = b"".join(b"\0" + b"".join(bytes(pixel(x + .5, y + .5)) for x in range(w)) for y in range(h))
    chunk = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
    path.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) +
                     chunk(b"IDAT", zlib.compress(rows, 9)) + chunk(b"IEND", b""))


def distance(x, y, w, h, r):
    """Distância até um retângulo arredondado centrado na imagem (negativa dentro)."""
    qx, qy = abs(x) - w / 2 + r, abs(y) - h / 2 + r
    return math.hypot(max(qx, 0), max(qy, 0)) + min(max(qx, qy), 0) - r


def window_shadow(path, pad, r, strength):
    size = 2 * (pad + r) + 4
    def pixel(x, y):
        d = distance(x - size / 2, y - size / 2, size - 2 * pad, size - 2 * pad, r)
        return 0, 0, 0, round(255 * strength * max(0, 1 - max(d, 0) / pad) ** 2.4)
    write(path, size, size, pixel)


def pill(path, w, h, r, fill, border):
    def pixel(x, y):
        d = distance(x - w / 2, y - h / 2, w, h, r)
        inside, edge = min(1, max(0, .5 - d)), min(1, max(0, d + 2))
        c = [f * (1 - edge) + b * edge for f, b in zip(fill, border)]
        return round(c[0]), round(c[1]), round(c[2]), round(c[3] * inside)
    write(path, w, h, pixel)
