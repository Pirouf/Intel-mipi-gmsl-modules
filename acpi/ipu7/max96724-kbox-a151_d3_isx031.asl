/*
 * SPDX-License-Identifier: GPL-2.0
 * Copyright (c) 2026 Intel Corporation.
 *
 * SSDT overlay: D457 (D4xx) GMSL camera configuration on PTL platform.
 *   Two MAX96724 deserializers (DES0, DES1) with CPHY connection to PTL platform,
 *   each carrying two D457 cameras over GMSL Links 0..1, fronted by MAX9295A serializers.
 *   Each D457 exposes four virtual channels (X/Y/Z/U) for its image streams.
 *
 * DES-level defines (set per DESx, undef'd at the end of each Device):
 *   DES_PHY_TYPE             - DES PHY type (0 for CPHY, 1 for DPHY)
 *   DES_I2C_ADDR             - DES I2C slave address (e.g. 0x0027 for MAX96724)
 *   DES_INTERNAL_PHY         - DES internal PHY (PHY0 = 4, PHY1 = 5, PHY2 = 6, PHY3 = 7)
 *   DES_TO_MIPI_PORT         - DES connected to IPU0 MIPI port (e.g. 0/1/2/3)
 *   DES_I2C_BUS              - DES I2C bus path (e.g. "\\_SB.PC00.I2C1")
 *   DES_PATH                 - DES ACPI path string (e.g. "\\_SB.PC00.DES0")
 *   DES_REF                  - DES ACPI namespace reference (e.g. \_SB.PC00.DES0)
 *   DES_PIPE_STR_AUTOSELECT  - DES pipe stream autoselect (0/1)
 *   I2C_SPEED                - I2C bus speed across DES, SER and CAM (e.g. 100000 for 100kHz)
 *
 * Channel-level defines (set per CHxx, undef'd by _des_ch_common_d457.asl):
 *   DESCH_LINK_NUM           - Channel/link number (0..3) - used for _ADR, reg, SER remote port
 *   DESCH_CH                 - Channel device name (e.g. CH00)
 *   DESCH_SER                - Serializer device name (e.g. SER0)
 *   DESCH_CAM                - Camera device name (e.g. CAM0)
 *   DESCH_SER_I2C            - SER I2C slave address (e.g. 0x40 for MAX9295A)
 *   DESCH_CH_PATH            - CHxx ACPI path string (e.g. "\\_SB.PC00.DES0.CH00")
 *   DESCH_SER_PATH           - SERx ACPI path string (e.g. "\\_SB.PC00.DES0.CH00.SER0")
 *   DESCH_SER_REF            - SERx ACPI namespace reference (e.g. \_SB.PC00.DES0.CH00.SER0)
 *   DESCH_SER_GPIOREF        - SERx GPIO controller reference (e.g. ^^SER0)
 *   CAM_ALIAS                - Camera alias I2C address used in i2c-alias-pool of the SER
 *   CAM_LANES                - Number of MIPI data lanes for the camera (e.g. 2, 4)
 *   DESCH_SER_X_VC           - D457 X-stream virtual channel mapping (Package of VC indices)
 *   DESCH_SER_Y_VC           - D457 Y-stream virtual channel mapping
 *   DESCH_SER_Z_VC           - D457 Z-stream virtual channel mapping
 *   DESCH_SER_U_VC           - D457 U-stream virtual channel mapping
 *   DESCH_SER_EXTRA_GPIO_PIN - Optional: extra SER GPIO pin number
 *   DESCH_CAM_FSIN_GPIO      - Optional: camera FSIN GPIO index on the SER
 */

/* !! IMPORTANT !!
 * kbox-a151 FAKRA connectors DES0 and DES1 max96724 GMSL A, B, C and D links pinout
      _______               _______
     /_ _ _ _\             /_ _ _ _\
    |         |           |         |
    | (C) (B) |           | (C) (B) |
    |         |           |         |
    | (D) (A) |           | (D) (A) |
    |____v____|           |____v____|

   MIPI-0 / I2C1          MIPI-1 / I2C5

*/

DefinitionBlock ("", "SSDT", 2, "", "IMG_IPU", 0x20261110)
{
    External (_SB.PC00, DeviceObj)

    // kbox-a151 DES0 D-PHY 2-lanes -> IPU7 CSI PHY0 D0/D1
    #define IPU_PRT0_LANES 2
    #include "_ipu.asl"

    Scope (\_SB.PC00)
    {
        Device (DES0)
        {
            // DES-level defines for DES0
            #define DES_PHY_TYPE 1
            #define DES_I2C_ADDR 0x0027
            #define DES_LANES 2
            // KBox A-151: CKAP/N clock lane driven by CSI1 DPLL
            #define DES_PHY0_CSI1_DPLL_CLK 1
            #define DES_INTERNAL_PHY 4
            #define DES_TO_MIPI_PORT 0
            #define DES_I2C_BUS "\\_SB.PC00.I2C1"
            #define DES_PATH "\\_SB.PC00.DES0"
            #define DES_REF \_SB.PC00.DES0
            #include "_des_common_max96724.asl"

            // Channel 0
            #define DESCH_LINK_NUM 0
            #define DESCH_CH CH00
            #define DESCH_SER SER0
            #define DESCH_CAM CAM0
            #define DESCH_SER_I2C 0x40
            #define DESCH_CH_PATH "\\_SB.PC00.DES0.CH00"
            #define DESCH_SER_PATH "\\_SB.PC00.DES0.CH00.SER0"
            #define DESCH_SER_REF \_SB.PC00.DES0.CH00.SER0
            #define DESCH_SER_GPIOREF ^^SER0
            #define CAM_ALIAS 0x54
            #define CAM_LANES 4
            #include "_des_ch_common_isx031.asl"
            #undef DESCH_CH
            #undef DESCH_SER
            #undef DESCH_CAM
            #undef DESCH_CH_PATH
            #undef DESCH_SER_PATH
            #undef DESCH_SER_REF
            #undef DESCH_LINK_NUM
            #undef DESCH_SER_I2C
            #undef DESCH_SER_GPIOREF
            #undef CAM_ALIAS
            #undef CAM_LANES
            #undef DESCH_SER_X_VC
            #undef DESCH_SER_Y_VC
            #undef DESCH_SER_Z_VC
            #undef DESCH_SER_U_VC
            #ifdef DESCH_SER_EXTRA_GPIO_PIN
            #undef DESCH_SER_EXTRA_GPIO_PIN
            #endif
            #ifdef DESCH_CAM_FSIN_GPIO
            #undef DESCH_CAM_FSIN_GPIO
            #endif


            // Clean up DES0-level defines
            #undef DES_PHY_TYPE
            #undef DES_I2C_ADDR
            #undef DES_LANES
            #undef DES_PHY0_CSI1_DPLL_CLK
            #undef DES_INTERNAL_PHY
            #undef DES_TO_MIPI_PORT
            #undef DES_I2C_BUS
            #undef DES_PATH
            #undef DES_REF
            #undef DES_PIPE_STR_AUTOSELECT
            #undef I2C_SPEED
        }
    }
}
