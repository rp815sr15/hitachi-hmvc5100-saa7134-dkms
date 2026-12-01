#!/bin/bash
set -e
SRC=$(ls /usr/src/linux-source-6.*.tar.xz | sort -V | tail -n1)
echo "Using $SRC"

# saa7134本体と、cards.cがincludeする周辺ヘッダを展開
tar -xf "$SRC" --strip-components=5 --wildcards \
    '*/drivers/media/pci/saa7134/*.c' '*/drivers/media/pci/saa7134/*.h'
mkdir -p inc/tuners inc/dvb-frontends inc/i2c
tar -xf "$SRC" --strip-components=4 --wildcards -C inc/tuners \
    '*/drivers/media/tuners/*.h'
tar -xf "$SRC" --strip-components=4 --wildcards -C inc/dvb-frontends \
    '*/drivers/media/dvb-frontends/*.h'
tar -xf "$SRC" --strip-components=4 --wildcards -C inc/i2c \
    '*/drivers/media/i2c/*.h'

python3 - <<'EOF'
import re

# --- saa7134.h: ボード番号を最大値+1で追加 ---
h = open('saa7134.h').read()
nums = [int(n) for n in re.findall(r'#define\s+SAA7134_BOARD_\w+\s+(\d+)', h)]
new = max(nums) + 1
last = list(re.finditer(r'#define\s+SAA7134_BOARD_\w+\s+\d+[^\n]*\n', h))[-1]
h = h[:last.end()] + f'#define SAA7134_BOARD_HITACHI_HMVC5100 {new}\n' + h[last.end():]
open('saa7134.h', 'w').write(h)

# --- saa7134-cards.c ---
c = open('saa7134-cards.c').read()

board = '''
	[SAA7134_BOARD_HITACHI_HMVC5100] = {
		.name           = "HITACHI HMVC-5100",
		.audio_clock    = 0x00187de7,
		.tuner_type     = TUNER_HITACHI_NTSC,
		.radio_type     = UNSET,
		.tuner_addr     = ADDR_UNSET,
		.radio_addr     = ADDR_UNSET,
		.inputs         = {{
			.type = SAA7134_INPUT_TV,
			.vmux = 4,
			.amux = LINE2,
		},{
			.type = SAA7134_INPUT_COMPOSITE1,
			.vmux = 0,
			.amux = LINE1,
		},{
			.type = SAA7134_INPUT_SVIDEO,
			.vmux = 7,
			.amux = LINE1,
		}},
		.mute = {
			.type = SAA7134_INPUT_MUTE,
			.amux = TV,
		},
	},
'''
pci = '''
	{
		.vendor       = PCI_VENDOR_ID_PHILIPS,
		.device       = PCI_DEVICE_ID_PHILIPS_SAA7130,
		.subvendor    = 0x1054,
		.subdevice    = 0x0103,
		.driver_data  = SAA7134_BOARD_HITACHI_HMVC5100,
	},
'''
# 配列の先頭に挿入（designated initializerなので順序は無関係）
c, n1 = re.subn(r'(struct saa7134_board saa7134_boards\[\]\s*=\s*\{\n)', lambda m: m.group(1)+board, c, count=1)
c, n2 = re.subn(r'(struct pci_device_id saa7134_pci_tbl\[\]\s*=\s*\{\n)', lambda m: m.group(1)+pci, c, count=1)
assert n1 == 1 and n2 == 1, "挿入位置が見つかりません"
open('saa7134-cards.c', 'w').write(c)
print("HMVC-5100 board id =", new)
EOF