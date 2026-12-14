# OBDrix Beginner's Guide

Welcome to **OBDrix**! This step-by-step guide shows you how to safely inspect your car's health, read live engine data, and understand Check Engine fault codes—even if you have never used an OBD-II scanner before.

---

## Option A: Try the App Without a Car (Demo Simulator Mode)

Before going to your car, you can practice using every screen offline:

1. Open **OBDrix** on the **Connect** tab.
2. Turn on **Demo Simulator Mode**.
3. Scroll down to **Simulated Paired Adapters**, find **`OBDII`**, and tap **Connect**.
4. Switch between **KOEO 12.8V** (key on, engine off) and **Running 14.2V** (engine running) to see how battery voltage and RPM behave.
5. Tap the **Dashboard** tab to watch simulated live telemetry, then tap **Diagnostics** → **Scan Fault Codes** to inspect sample fault codes.

> **Tip:** You can switch the app language between **English**, **العربية (Arabic RTL)**, and **System Default** anytime using the translate icon in the top bar.

---

## Option B: Connect to a Real Car with an ELM327 Adapter

### Step 1: Plug in the ELM327 v1.5 Bluetooth Adapter
1. Make sure your car is **parked** with the parking brake engaged.
2. Locate the **16-pin OBD-II diagnostic port**—usually under the steering wheel / driver-side dashboard near the pedals.
3. Firmly plug in your **ELM327 v1.5 Classic Bluetooth** adapter (commonly named **`OBDII`**).
4. Turn your car key to **ON / Ignition (Accessory II)**—or start the engine if you want to check charging voltage and live RPM.

### Step 2: Pair the Adapter in Android Bluetooth Settings (First Time Only)
1. Open your phone's **Android Settings → Connected devices / Bluetooth**.
2. Scan for devices and select **`OBDII`**.
3. If asked for a pairing PIN, enter **`1234`** or **`0000`**.
4. Once paired, return to **OBDrix**.

### Step 3: Connect Inside OBDrix
1. Make sure **Demo Simulator Mode** is **OFF**.
2. Tap **Grant Permissions** if prompted (Bluetooth permissions on Android 12+, or Bluetooth + Location on Android 11 and earlier).
3. Keep **OBD-II Bus Protocol** on **Auto** (`ATSP0`)—this works for almost all modern vehicles.
   - If auto-detection fails on your car, try **CAN 500k** (`ATSP6`) for most 2008+ cars, or **KWP Fast** (`ATSP4`) for older European/Asian vehicles.
4. Find **`OBDII`** in **Paired Classic Bluetooth Devices** and tap **Connect**.
5. Wait a few seconds while OBDrix initializes the adapter (`ATZ → ATE0 → ATL0 → ATS0 → ATSP0`). When the top banner turns green and says **Connected: OBDII**, you are ready!

---

## Understanding the Live Dashboard

Tap the **Dashboard** tab while connected to view real-time readings from your car's computer (ECU):

| Gauge | Normal Range (Idling / Driving) | What It Means for Beginners |
| :--- | :--- | :--- |
| **Engine RPM** (`010C`) | **650–900 rpm** at warm idle; rises with throttle | Engine revolutions per minute. Rough or hunting idle can hint at vacuum/ignition issues. |
| **Vehicle Speed** (`010D`) | Matches your speedometer (`km/h`) | Wheel/transmission speed reported by the ECU. |
| **Coolant Temp** (`0105`) | **85–98 °C** when fully warmed up | Engine coolant temperature. Readings **≥ 105 °C** indicate overheating—pull over safely! |
| **Battery Voltage** (`ATRV`) | **~12.4–12.8 V** (engine off) / **13.5–14.5 V** (engine running) | Checks battery health (KOEO) and whether the alternator is charging properly while running. |
| **Engine Load** (`0104`) | **15–30%** at idle; higher under acceleration | Percentage of peak available airflow/torque the engine is currently using. |
| **Throttle Pos** (`0111`) | **~10–15%** closed idle; rises toward **100%** at full pedal | Electronic/mechanical throttle opening percentage. |
| **Intake Air & Fuel Trims** (`010F`, `0106`, `0107`) | Fuel trims normally stay within **-10% to +10%** | Shows whether the ECU is adding (`+`) or removing (`-`) fuel to keep combustion balanced. |

> **Safety Note:** Always mount your phone safely or have a passenger read the screen. Never adjust settings while driving.

---

## Scanning & Understanding Fault Codes (Diagnostics Tab)

When your Check Engine Light comes on, tap the **Diagnostics** tab and press **Scan Fault Codes**.

### Stored vs. Pending Codes
- **Stored (Mode 03):** Confirmed faults that have triggered the Check Engine Light.
- **Pending (Mode 07):** Early or intermittent issues noticed by the ECU that haven't yet occurred enough times to illuminate the Check Engine Light.

### How to Read a Fault Code Letter
Every OBD-II Diagnostic Trouble Code (DTC) starts with a letter indicating which system reported it:
- **`P` — Powertrain:** Engine, transmission, fuel, ignition, and emissions (e.g., `P0133` O2 Sensor Slow Response, `P0300` Random Misfire).
- **`C` — Chassis:** ABS brakes, traction control, steering, and suspension.
- **`B` — Body:** Airbags, climate control, and interior body electronics.
- **`U` — Network:** CAN bus / communication errors between modules (e.g., `U0100` Lost Communication With ECM/PCM).

### Clearing Fault Codes (`Mode 04`)
Tapping **Clear Fault Codes** asks for confirmation before sending Mode `04`, which erases stored/pending codes and turns off the Check Engine Light.
- **Before clearing:** Always write down or screenshot your codes first. Clearing codes does **not** fix a mechanical problem—if the issue remains, the light will return.

---

## Troubleshooting Quick Tips

- **`OBDII` doesn't appear in the list:** Pair it in Android's system Bluetooth settings first, then tap the refresh icon in **Paired Classic Bluetooth Devices**.
- **`UNABLE TO CONNECT` or `BUS INIT: ...ERROR`:** Ensure the vehicle ignition key is turned **ON** (not just accessory radio mode), then try **CAN 500k** (`ATSP6`) or **KWP Fast** (`ATSP4`).
- **Testing raw adapter communication:** Open the collapsible **Raw AT Console** on the **Connect** tab and tap **`ATI`** (should reply `ELM327 v1.5`) or **`ATRV`** (returns battery voltage).
