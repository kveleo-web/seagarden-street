"""Az autó kívülről: a naplementés kép esős borúra festve (Virág, 2026-12-25: „Legyen esős”),
hogy illeszkedjen az átcsúszás esőáztatta szélvédőjéhez. A paletta a szélvédő szürkészöldjeiből jön.
Az eredeti: *_naplemente.png. Futtatás a game/ mappából."""
from PIL import Image
H = lambda s: tuple(int(s[i:i+2], 16) for i in (0, 2, 4))
M = {
    '1f3a5a': '4a5656', 'a5739a': '66726f', 'd6929e': '74807c', '4c7490': '6a7674', '7d8fa6': '84908c',
    'f0bba8': '96a29e', 'f6d3a8': '7e8a86', 'fff0d0': 'a2aea8', 'c98a86': '6e7a76', '6a5a86': '56625f',
    '7a4e56': '4a5654', '2f5677': '465252', '5d6c88': '626e6c', '34425a': '3a4644', '263248': '2c3636',
    '222b42': '283030', '141a2a': '1a2020', '131624': '151a1a', '1c2436': '202828', '7c8094': '76827e',
}
M = {H(a): H(b) for a, b in M.items()}
for n in ('auto_taj', 'auto_kocsi'):
    im = Image.open(f'art/fejezet1/{n}_naplemente.png').convert('RGBA'); px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            p = px[x, y]
            if p[3] and p[:3] in M: px[x, y] = M[p[:3]] + (p[3],)
    im.save(f'art/fejezet1/{n}.png')
    if n == 'auto_taj':
        im.convert('RGB').resize((960, 540), Image.NEAREST).save('/tmp/claude-0/s/137674499259/scratchpad/taj_esos.png')
