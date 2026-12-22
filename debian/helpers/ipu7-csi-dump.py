#!/usr/bin/env python3
# Read-only dump of IPU7/IPU7.5 CSI-2 host + D-PHY gpreg status.
# Run as root WHILE streaming (IPU must be runtime-active, else reads 0xffffffff).
# usage: ipu7-csi-dump.py [port] [loops] [bdf]
import mmap, os, struct, sys, time

port = int(sys.argv[1]) if len(sys.argv) > 1 else 0
loops = int(sys.argv[2]) if len(sys.argv) > 2 else 1
bdf = sys.argv[3] if len(sys.argv) > 3 else "0000:00:05.0"

IS_IO_BASE = 0x280000
HOST = IS_IO_BASE + 0x40000 + 0x2000 * port          # DWC CSI-2 host
ADPL = IS_IO_BASE + 0x40800 + 0x2000 * port          # adaptation layer
ERR_IRQ = IS_IO_BASE + 0x40c00 + 0x2000 * port       # legacy error irq
SYNC_IRQ = IS_IO_BASE + 0x40d00 + 0x2000 * port      # legacy FS/FE irq
GPREG = IS_IO_BASE + 0x53400 + 0x1000 * port         # PHY gpregs (ipu7/7.5)

host_regs = [("VERSION", 0x0), ("N_LANES", 0x4), ("CSI2_RESETN", 0x8),
             ("INT_ST_MAIN", 0xc), ("CDPHY_MODE", 0x1c),
             ("PHY_SHUTDOWNZ", 0x40), ("DPHY_RSTZ", 0x44),
             ("PHY_RX", 0x48), ("PHY_STOPSTATE", 0x4c), ("PHY_CAL", 0xcc),
             ("INT_ST_PHY_FATAL", 0xe0), ("INT_ST_PKT_FATAL", 0xf0),
             ("INT_ST_PHY", 0x110), ("INT_ST_LINE", 0x130),
             ("INT_ST_BNDRY_FRAME_FATAL", 0x280),
             ("INT_ST_SEQ_FRAME_FATAL", 0x290),
             ("INT_ST_CRC_FRAME_FATAL", 0x2a0),
             ("INT_ST_PLD_CRC_FATAL", 0x2b0), ("INT_ST_DATA_ID", 0x2c0),
             ("INT_ST_ECC_CORRECTED", 0x2d0)]
gpreg_regs = [("PHY_MODE", 0x20), ("PHY_READY", 0x24),
              ("PHY_CLK_LANE_FORCE_CONTROL", 0x28),
              ("PHY_CLK_LANE_CONTROL", 0x2c), ("PHY_CLK_LANE_STATUS", 0x30),
              ("PHY_LANE_FORCE_CONTROL", 0x44), ("PHY_LANE_CONTROL_EN", 0x48),
              ("PHY_LANE_STATUS", 0x50), ("PHY_LANE_ERR", 0x54),
              ("PHY_LANE_RXALP", 0x58), ("PHY_PARITY_ERROR", 0x60)]
irq_regs = [("ADPL_INPUT_MODE", ADPL + 0x0),
            ("ADPL_RX_ERR_IRQ_STATUS", ADPL + 0xc),
            ("ADPL_IRQ_COMMON_STATUS", ADPL + 0xa4),
            ("ADPL_IRQ_FS_STATUS", ADPL + 0xbc),
            ("ADPL_IRQ_FE_STATUS", ADPL + 0xc8),
            ("LEGACY_ERR_IRQ_STATUS", ERR_IRQ + 0x8),
            ("LEGACY_SYNC_IRQ_STATUS", SYNC_IRQ + 0x8)]

path = f"/sys/bus/pci/devices/{bdf}/resource0"
fd = os.open(path, os.O_RDONLY | os.O_SYNC)
size = os.fstat(fd).st_size
mm = mmap.mmap(fd, size, mmap.MAP_SHARED, mmap.PROT_READ)


def rd(off):
    return struct.unpack_from("<I", mm, off)[0]


for n in range(loops):
    print(f"==== IPU {bdf} CSI port {port} sample {n} ====")
    for name, off in host_regs:
        print(f"  host  {name:28s} [0x{HOST + off:06x}] = 0x{rd(HOST + off):08x}")
    for name, off in gpreg_regs:
        print(f"  gpreg {name:28s} [0x{GPREG + off:06x}] = 0x{rd(GPREG + off):08x}")
    for name, off in irq_regs:
        print(f"  irq   {name:28s} [0x{off:06x}] = 0x{rd(off):08x}")
    if n + 1 < loops:
        time.sleep(0.5)

mm.close()
os.close(fd)
