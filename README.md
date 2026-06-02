# PiFanS (pifans)

PiFanS or PiFanSpeed is a ultra-lightweight manual override utility for the Raspberry Pi 5 active cooling fan running Pi OS. It let's you turn the fan on and off.

## Features

**Three Settings:** Manually turning your fan on (100% capacity), off or restore back to automatic settings.
* **Zero Footprint:** Runs purely as a single-execution command wrapper. No background daemons or idle memory consumption.
* **Hardware Override:** Bypasses aggressive OS thermal governors safely via raw pin control.
* **Intelligent Privileges:** Enforces root (`sudo`) only for hardware state changes (`-on`, `-off`, `-auto`), allowing regular users to check metrics.
* **Instant Telemetry:** Real-time visibility into CPU temp, clock speed, and throttling hardware hex indicators.


## The Core Problem

Standard `sysfs` manipulation (e.g., modifying `/sys/class/thermal/cooling_device0/cur_state`) fails on modern Raspberry Pi OS kernels because the system's internal thermal governor aggressively overwrites manual inputs within seconds. 

`PiFanS` bypasses the OS thermal layer entirely by interacting directly with the RP1 southbridge hardware Pulse Width Modulation (PWM) pin using the native `pinctrl` utility. This achieves a reliable manual override without disabling or unbinding critical kernel modules.


---

## Quick Installation (Recommended)

Deploy `PiFanS` instantly as a system-wide command using our 1-liner install script. This pulls the installer directly from GitHub, executes it, verifies system path integration, and runs a diagnostic check:

```bash
curl -sSL [https://raw.githubusercontent.com/YOUR_USERNAME/YOUR_REPO/main/install_pifans.sh](https://raw.githubusercontent.com/YOUR_USERNAME/YOUR_REPO/main/install_pifans.sh) | sudo bash