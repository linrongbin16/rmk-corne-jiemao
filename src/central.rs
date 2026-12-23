#![no_main]
#![no_std]

use rmk::macros::rmk_central;

// Central half = left half of the Corne-ish Zen v2 (USB + BLE + split central).
#[rmk_central]
mod keyboard_central {}
