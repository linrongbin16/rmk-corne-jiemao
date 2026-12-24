# rmk-corne-jiemao

RMK firmware for the **Corne-ish Zen v2** (LOWPROKB), implementing the same
hardware setup and keymap as the sibling ZMK config `../zmk-corne-jiemao`,
with live configuration through [rmk-gui](https://github.com/liyang8246/rmk-gui)
(Rynk protocol 0.3).

## Hardware mapping

| Item | Value |
| --- | --- |
| MCU | nRF52840, Adafruit nRF52 UF2 bootloader |
| Halves | left = **central** (USB + BLE), right = **peripheral** (BLE) |
| Matrix | 4 rows x 6 cols per half, col2row |
| Row pins | `P0_22`, `P0_24`, `P1_00`, `P0_11` (both halves) |
| Left col pins | `P0_31`, `P0_29`, `P0_02`, `P1_15`, `P1_13`, `P1_11` |
| Right col pins | `P1_11`, `P1_13`, `P1_15`, `P0_02`, `P0_29`, `P0_31` |
| Battery | `vddh` on both halves (ZMK `zmk,battery-nrf-vddh`) |
| EXT_POWER | `P0_13`, not driven (only powered the EPD and WS2812 in ZMK) |
| Flash | `0x1000..0xd4000` app, `0xd4000..0xf4000` storage, `0xf4000..0x100000` bootloader |

The reference ZMK config disables the EPD display (`CONFIG_ZMK_DISPLAY=n`);
RMK has no EPD or WS2812 underglow driver, so neither is driven. ZMK's
`EXT_POWER` (`P0_13`) only fed those two, so RMK leaves it off to save power.

## Keymap

All eight ZMK layers are reproduced in `keyboard.toml`:

1. `Qwer_Mac`
2. `Qwer_Win`
3. `Fun`
4. `Nav`
5. `Num`
6. `Sym`
7. `Edit_Mac`
8. `Edit_Win`

Behavior mapping:

| ZMK | RMK |
| --- | --- |
| `as` auto-shift (160 ms, quick-tap 130 ms) | `TH(..., AS)` profile |
| `hml` / `hmr` home-row mods (220 ms, quick-tap 175 ms, balanced, opposite-hand trigger) | `MT(..., HRM)` with `permissive_hold + unilateral_tap` (hand comes from the layout markers, so one profile serves both sides) |
| `mol` layer-tap (220 ms, quick-tap 175 ms, opposite-hand hold trigger) | `LT(..., HRM)` with `permissive_hold + unilateral_tap` |
| `mor` layer-tap (220 ms, quick-tap 175 ms, hold on same-hand keys) | `LT(..., MOR)` with `permissive_hold` only (no `unilateral_tap`; see differences) |
| `tap2_macro A B` | 8 static RMK macros (`Macro(0)`..`Macro(7)`) |
| `&bt BT_SEL 0..4` | `User0`..`User4` (`num_ble_profiles = 5`) |
| `&bt BT_CLR` / `&bt BT_CLR_ALL` | `User7` (clears current profile bond; see limitations) |
| `&out OUT_BLE` / `&out OUT_USB` | `User8` (toggles preferred USB/BLE output; see limitations) |
| `&bootloader` | `Bootloader` |
| `&to 0` / `&to 1` | `TO(0)` / `TO(1)` |

### Known RMK-vs-ZMK differences

- **`BT_CLR_ALL`**: RMK's user key `User(N+2)` clears only the selected BLE
  profile bond, not all bonds. Both ZMK clear keys map to `User7`; use rmk-gui
  to forget individual profiles or `ClearEeprom` for a full reset.
- **`OUT_BLE` / `OUT_USB`**: RMK exposes a toggle (`User(N+3)`) instead of
  explicit selection, so both keys map to `User8`.
- **`mor` hold hand**: ZMK's `mor` lists the left-hand key positions, so its
  hold fires on the same hand as the key; RMK's `MOR` profile has no
  `unilateral_tap`, so Space/Backslash hold the layer on any interrupting key
  (same or opposite hand). `HRM` keeps `unilateral_tap`, so home-row mods and
  `mol` still hold only on the opposite hand.
- **`require-prior-idle-ms`**: RMK has a single global `prior_idle_time`.
  The ZMK values (100 ms for auto-shift, 60/59 ms for home-row mods) are
  approximated with `60ms`.
- **32 kHz clock**: RMK's nRF BLE stack uses the internal LFRC; ZMK used the
  external 32.768 kHz crystal (`CONFIG_CLOCK_CONTROL_NRF_K32SRC_XTAL`).
- **EPD / WS2812 underglow**: not driven by RMK.

## rmk-gui support

The firmware is built with RMK's `rynk` feature and:

```toml
[host]
vial_enabled = false
rynk_enabled = true
unlock_keys = [[0, 0], [0, 1]]
```

rmk-gui discovers it over:

- **USB** — vendor bulk interface `0xFF/0x52/0x52` (central, left half)
- **BLE** — Rynk GATT service, or BLE HID on a bonded host

The `[layout]` map carries hand markers and Corne stagger/thumb shapes, so
rmk-gui renders the 42-key Corne-ish Zen layout and can edit keymap, layers,
macros, tap-hold profiles and behavior settings live. Hold `Tab` + `Q`
(matrix `(0,0)` and `(0,1)`) to unlock bootloader/storage/matrix operations.

## Build

Requires Rust (stable), the Cortex-M4F target, and an ARM C toolchain
(`arm-none-eabi-gcc`, used by `p256-cortex-m4-sys`):

```shell
rustup target add thumbv7em-none-eabihf
# Debian/Ubuntu: sudo apt-get install gcc-arm-none-eabi
# Windows:       scoop install gcc-arm-none-eabi
cargo build --release --bin central --bin peripheral
```

The project tracks the **main branch** of `rmk-rs/rmk` (not the crates.io
release) so the Rynk protocol matches the **main branch** of `rmk-gui`.

### UF2 (bootloader flashing)

With `cargo-binutils` and `cargo-hex-to-uf2` installed (or use the GitHub
Actions workflow):

```shell
cargo objcopy --release --bin central -- -O ihex central.hex
cargo objcopy --release --bin peripheral -- -O ihex peripheral.hex
cargo hex-to-uf2 --input-path central.hex --output-path central.uf2 --family nrf52840
cargo hex-to-uf2 --input-path peripheral.hex --output-path peripheral.uf2 --family nrf52840
```

Flash `central.uf2` to the **left** half and `peripheral.uf2` to the **right**
half. Put a half into bootloader mode by double-tapping reset. Only the left
(central) half can also use the `Bootloader` key on the Fun layer; the right
(peripheral) half has no keymap and must use its reset button.
