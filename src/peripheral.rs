#![no_main]
#![no_std]

use rmk::macros::rmk_peripheral;

// Peripheral half = right half of the Corne-ish Zen v2 (BLE split peripheral).
#[rmk_peripheral(id = 0)]
mod keyboard_peripheral {}
