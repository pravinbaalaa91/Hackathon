# Interconnect Data Compression using Base–Delta and Bus-Invert Encoding

## Overview

This project implements a **lossless interconnect compression and toggle reduction encoder** for System-on-Chip (SoC) buses.

The design reduces:

- **Bus bandwidth usage**
- **Switching activity**
- **Dynamic power consumption**

The encoder pipeline combines:

1. **Base–Delta Compression**
2. **XOR Differential Encoding**
3. **Bus-Invert Encoding**

The design is implemented in **Verilog RTL** and verified using simulation testbenches.

---

## Architecture

Input consists of three 8-bit values:

```
d0, d1, d2
```

Processing pipeline:

```
d0,d1,d2
   │
   ▼
Base–Delta Encoder
   │
   ▼
XOR + Bus-Invert Encoder
   │
   ▼
Encoded Interconnect Output
```

---

## Base–Delta Compression

Base–Delta compression exploits the similarity between nearby data values.

```
Base = d0
delta1 = d1 - d0
delta2 = d2 - d0
```

Compression condition:

```
-8 ≤ delta ≤ +7
```

### Compressed Format

```
Cycle 1 : 1 | Base
Cycle 2 : 0 | delta1 | delta2
```

If compression fails:

```
Cycle 1 : 0 | d0
Cycle 2 : 0 | d1
Cycle 3 : 0 | d2
```

### Benefit

```
Without compression : 3 cycles
With compression    : 2 cycles
```

Bandwidth improvement ≈ **33%**

---

## XOR + Bus-Invert Encoding

To reduce switching activity:

### XOR Differential Encoding

```
xor_data = data_in XOR prev_data
```

### Bus-Invert Encoding

If the number of toggling bits exceeds half the bus width:

```
ones_count > WIDTH/2
```

the data is inverted.

Output format:

```
encoded_data = {invert_bit, payload}
```

This ensures that bus transitions never exceed **WIDTH/2**.

---

## Dynamic Power Reduction

Dynamic power consumption:

```
P_dynamic = α · C · V² · f
```

Where:

```
α = switching activity
C = load capacitance
V = supply voltage
f = clock frequency
```

Reducing **switching activity (α)** reduces overall power consumption.

---

## Project Structure

```
project/
│
├── base_delta_encoder.v
├── xor_businvert_encoder.v
├── top.v
│
├── tb_base_delta_encoder.v
├── tb_encoder.v
├── top_tb.v
│
└── README.md
```

---

## Running Simulation

### Icarus Verilog

```
iverilog base_delta_encoder.v xor_businvert_encoder.v top.v top_tb.v
vvp a.out
```

View waveforms:

```
gtkwave top_wave.vcd
```

### Cadence Xcelium

```
xrun base_delta_encoder.v xor_businvert_encoder.v top.v top_tb.v
```

---

## Test Cases

The design is verified using multiple scenarios:

- Normal compression cases
- Boundary values
- Compression failure cases
- Equal inputs
- Increasing sequences
- Decreasing sequences
- Maximum values
- Minimum values
- Random patterns

---

## Advantages

- Lossless compression
- Reduced switching activity
- Improved bandwidth utilization
- Low hardware overhead
- Suitable for SoC interconnects

---

## Future Work

Possible improvements:

- Adaptive compression algorithms
- Run-Length Encoding integration
- Wider bus support (32/64-bit)
- Decoder implementation
- Integration with Network-on-Chip (NoC)

---

## Conclusion

This project demonstrates a hardware-efficient interconnect encoding architecture that combines **Base–Delta compression** with **Bus-Invert toggle reduction**.

The design improves **bandwidth efficiency and power consumption**, making it suitable for **low-power SoC interconnect systems**.

