# rmk-corne-jiemao

[RMK](https://github.com/rmk-rs/rmk) firmware for the 42-key **Corne-ish Zen v2**
(nRF52840). The left half connects to your computer over USB or Bluetooth LE
(BLE). The right half connects to the left over BLE. The display and underglow
stay off.

## Flash the keyboard

1. Download and unzip the `rmk-corne-jiemao` artifact from a successful
   [GitHub Actions build](https://github.com/linrongbin16/rmk-corne-jiemao/actions/workflows/build.yml).
2. Connect the **left half** by USB, double-tap its reset button, and copy
   `central.uf2` to the drive that appears.
3. Repeat with the **right half** and `peripheral.uf2`.

## Default shortcuts

Hold **Esc** for the Fun layer. Wait 220 ms before tapping a left-hand key.

| Key on the Fun layer | Action |
| --- | --- |
| `Q`, `W`, `E`, `R`, `T` | Select BLE profile 0, 1, 2, 3, or 4 |
| `Z` or `X` | Forget the device on the selected profile |
| `V` or `B` | Toggle the preferred output between USB and BLE |
| `/` | Switch to the Mac layout |
| Right GUI (Win or Command) | Switch to the Windows layout |
| `Tab` | Enter the left half's bootloader when you release `Tab` |

Hold **Backslash** for Nav, **Space** for Edit, **Enter** for Num, or
**Backspace** for Sym. For same-hand shortcuts, hold the thumb key for 220 ms
before pressing the next key. For faster cross-hand shortcuts, press and release
the other key while holding the thumb key. During typing, a thumb key pressed
within 60 ms of the previous letter counts as a tap.

## Customize

Edit the eight layers, macros, and tap-hold settings in [keyboard.toml](keyboard.toml)
and rebuild, or use [rmk-gui](https://github.com/liyang8246/rmk-gui) over USB or BLE.
Hold **Tab + Q** when prompted to unlock protected operations.

## Build locally

Install stable Rust and the Arm GNU toolchain (`arm-none-eabi-gcc`). From the
repository root, run these commands to generate both UF2 files.

```sh
rustup target add thumbv7em-none-eabihf
rustup component add llvm-tools
cargo install cargo-binutils cargo-hex-to-uf2
cargo build --release --locked --bin central --bin peripheral
cargo objcopy --release --bin central -- -O ihex central.hex
cargo objcopy --release --bin peripheral -- -O ihex peripheral.hex
cargo hex-to-uf2 --input-path central.hex --output-path central.uf2 --family nrf52840
cargo hex-to-uf2 --input-path peripheral.hex --output-path peripheral.uf2 --family nrf52840
```
