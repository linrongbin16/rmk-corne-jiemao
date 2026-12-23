MEMORY
{
  /* nRF52840 flash layout matching the ZMK `nrf52840-nosd` snippet used by
   * corneish_zen_v2:
   *   0x00001000..0x000d4000  firmware (844 KiB)
   *   0x000d4000..0x000f4000  RMK storage (128 KiB)
   *   0x000f4000..0x00100000  Adafruit nRF52 bootloader (48 KiB)
   */
  FLASH : ORIGIN = 0x00001000, LENGTH = 844K
  RAM : ORIGIN = 0x20000008, LENGTH = 255K
}
