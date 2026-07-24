# Basys3 Four-Digit Seven-Segment Controller

This repository contains a small VHDL controller for driving a four-digit seven-segment display through multiplexed scanning. The design is split into three synthesizable entities: `four_digit_seven_seg_ctrl`, `four_val_mux`, and `disp_ctrl`.

The repository is currently work-in-progress as I only used it for displaying some simple values on the 7-segment display. In future iterations, I plan on makig it much more robust and capable.


## Overview

The design accepts a shared clock and four digit values in the range `0` to `16`, along with a decimal-point index in the range `0` to `3`. It time-multiplexes those values onto a single seven-segment interface by selecting one digit at a time, decoding the selected value into segment patterns, and driving the corresponding anode line active-low.

In normal operation, `four_val_mux` rotates through digit slots `0` to `3` on successive clocked intervals. During each active digit window it forwards the selected input value and asserts the decimal point only when the requested decimal-point index matches the active digit. Between digit windows it blanks the output value and disables the decimal point briefly before moving to the next digit.

`disp_ctrl` converts the selected value into the segment code and the selected digit index into a one-hot active-low anode pattern. The value `16` and any out-of-range value are treated as blank for the seven-segment output.


## Interface

The top-level synthesizable entity is `four_digit_seven_seg_ctrl`. It has no generics or parameters.

### Generics

None.

### Ports

| Port | Direction | Description |
| --- | --- | --- |
| `i_clk` | `in` | Clock input for the digit-scanning logic. The multiplexing state advances on the rising edge of this clock. |
| `i_disp_1_val` | `in` | Value for digit 1, constrained to `0` to `16`. Values `0` to `15` decode to hexadecimal segment patterns; `16` is used as blank. |
| `i_disp_2_val` | `in` | Value for digit 2, constrained to `0` to `16`. It is sampled by the scan logic when digit 2 is active. |
| `i_disp_3_val` | `in` | Value for digit 3, constrained to `0` to `16`. It is sampled by the scan logic when digit 3 is active. |
| `i_disp_4_val` | `in` | Value for digit 4, constrained to `0` to `16`. It is sampled by the scan logic when digit 4 is active. |
| `i_dp_idx` | `in` | Decimal-point selector in the range `0` to `3`. The decimal point is asserted only for the currently active digit when this index matches the scan position. |
| `o_seg` | `out` | Seven-segment output vector `o_seg(6 downto 0)`. The decode is active-low, so a cleared bit turns the corresponding segment on. |
| `o_dp` | `out` | Decimal-point output. It is active-low and is driven from the selected decimal-point enable. |
| `o_an` | `out` | Four-digit anode vector `o_an(3 downto 0)`. It is active-low one-hot and selects the currently scanned digit. |

## Implementation Details

`four_digit_seven_seg_ctrl` is a structural wrapper. It instantiates `four_val_mux` to choose the active digit value and active digit index, then passes those results into `disp_ctrl` to generate the display pins.

`four_val_mux` contains the scan timing. It uses a clocked process with two internal registers: `r_COUNTER` and `r_WHICH`. `c_ON_CYCLES` is fixed at `400000` and `c_OFF_CYCLES` is fixed at `10`, so the scan timing is hard-coded rather than parameterized. While the counter is below `c_ON_CYCLES`, the selected digit value is forwarded on `o_val_mux`, `o_which_mux` reflects the current digit index, and `o_dp_mux` is asserted only when `i_dp_idx` equals that digit. When the counter reaches the off interval, `o_val_mux` is forced to `16` and `o_dp_mux` is deasserted. After the on-plus-off interval completes, the digit index advances from `0` to `3` and then wraps back to `0`.

`disp_ctrl` implements the decoding and pin polarity. The process `p_VAL_DISP_SELECT` maps values `0` to `15` onto seven-segment codes and maps all other values to `"1111111"`, which blanks the display. The process `p_WHICH_DISP_SELECT` maps digit indices `0` to `3` onto active-low anode patterns `"1110"`, `"1101"`, `"1011"`, and `"0111"`. The decimal-point process `p_DP` inverts `i_dp_enable`, so the decimal point is active-low like the rest of the display outputs.

The design has no reset input. Its sequencing is therefore entirely clock-driven, with the initial signal declarations providing the starting counter and digit index values.

## Implementation Results

Measured results depend on the selected FPGA device, tool version, clock constraint, and scan timing constants. 

### Setup

| Item | Value |
| --- | --- |
| FPGA Part | Not provided in the repository |
| Tool Version | Not provided in the repository |
| Clock Constraint | Not provided in the repository |
| Important Configuration | `c_ON_CYCLES = 400000`, `c_OFF_CYCLES = 10` |
| Report Type | No measured reports present |

### Timing

| Metric | Value |
| --- | --- |
| Worst Negative Slack (WNS) | Not available |
| Total Negative Slack (TNS) | Not available |
| Worst Hold Slack (WHS) | Not available |
| Total Hold Slack (THS) | Not available |

### Utilization

| Resource | Used |
| --- | --- |
| LUT | Not available |
| LUTRAM | Not available |
| FF | Not available |
| BRAM | Not available |
| DSP | Not available |
| IO | Not available |

## Verification

currently, the repository does not include testbench sources. They are on the way.


## Waveforms




## Notes / Limitations

- The design has no reset input, so there is no explicit recovery path after configuration beyond clocked operation.
- Scan timing is fixed in RTL by `c_ON_CYCLES` and `c_OFF_CYCLES`; there are no generics or parameters to retune the refresh behavior for a different clock frequency.
- `i_disp_1_val` through `i_disp_4_val` only support values in the range `0` to `16`. The decoder defines `0` to `15` and blanks anything else.
- `o_seg`, `o_dp`, and `o_an` are active-low outputs.
- The decimal point is limited to a single digit at a time through `i_dp_idx`; there is no support for multiple decimal points.
- There is no ready/valid handshake, buffering, or write-acceptance logic. The display shows whatever values are present on the inputs as the scan cycles through the digits.
- The repository currently does not include constraint files, scripts, simulation sources, measured implementation reports, or waveform artifacts.
