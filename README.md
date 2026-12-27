# ReachAssist Studio
**Interactive robotic-arm simulation and four-channel FPGA pulse controller**

ReachAssist Studio connects a browser-based four-joint motion model to the digital timing concepts behind hobby servo control. Explore joint commands, projected link geometry, bounded pulse widths, frame timing and estimated electrical demand. Run the motion sequence or manipulate each joint independently.

## Run

Open `index.html` in a modern browser. No dependencies or build step are required. Use the manual joint sliders, pick-and-place *motion sequence*, enable/disable controls and telemetry export. The interface simulates pose; it does not simulate object contact or grasp physics.

## Architecture

```mermaid
flowchart LR
 A[Joint target degrees] --> B[Joint limit and pulse mapping]
 B --> C[Verilog frame-latched PWM]
 B --> D[Browser timing preview]
 A --> E[Rate-limited kinematics]
 E --> F[Arm visualization]
 E --> G[Estimated power telemetry]
```

The browser computes a behavioral PWM preview from the requested angles; it does not execute or communicate with RTL. The RTL is verified independently in its testbench.

| Parameter | Design |
|---|---|
| Degrees of freedom | Base, shoulder, elbow, gripper |
| Link length assumptions | 105, 95, 47 mm |
| Servo timing | 50 Hz, 1–2 ms bounded high time |
| RTL default clock | 50 MHz, integer microsecond prescaler |
| Update semantics | Four staged pulse widths latched together at a 20 ms frame boundary |
| Watchdog | Outputs suppressed after five frames without a command by default |
| Disable | All outputs low, asynchronous output gating |
| Reset | Synchronous state reset; output gating while reset asserted |
| Electrical model | Illustrative speed-dependent current, resistive supply droop |

### RTL interface

`cmd_valid` is sampled on each rising clock edge. Present four requested pulse widths in microseconds with valid asserted for one cycle. Values outside 1000–2000 µs saturate; new widths become active together at the next frame boundary. Commands received exactly at that boundary take precedence. Reset and enable must be synchronous/clean at the system interface; enable changes gate outputs immediately and can truncate a pulse. Watchdog recovery occurs on a fresh command at a subsequent frame boundary. A new command must be delivered periodically. Do not use this as a safety-rated controller.

### Verification

```sh
node --test model.test.js
iverilog -g2012 -s tb_servo_pwm -o servo_sim servo_pwm.v tb_servo_pwm.v
vvp servo_sim
yosys -p 'read_verilog servo_pwm.v; synth -top servo_pwm; check; stat'
```

The software checks angle bounds, pulse timing, link lengths, rate-limited motion, electrical model behavior and valid trajectory points. The RTL bench counts high cycles for all four outputs, exercises saturation, changes commands during a frame, tests output disable and verifies watchdog expiration. CI is configured to run both simulations and generic synthesis; see Actions for actual execution results. The VCD waveform can be opened in GTKWave.

### Hardware integration

The planned low-voltage ReachAssist concept uses an ESP32, PCA9685, four MG90S-class servos, INA219 and a bulk supply capacitor. PCA9685 generates PWM in that architecture; the Verilog controller is an independent alternative for future FPGA experimentation, not an additional requirement. Physical servo calibration, measured current, regulated supply capacity, wiring, mechanical limits, feedback and protection would need validation before deployment.

## Scope

AI-assisted engineering prototype. Simulated geometry and electrical values only; no physical motion, FPGA board deployment, live sensor acquisition, target-specific timing closure or hardware safety validation is claimed.
