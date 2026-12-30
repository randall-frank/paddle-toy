// SPDX-FileCopyrightText: 2026 Randall Frank
// SPDX-License-Identifier: MIT

// Version history:
//     30 Dec 2026 1.0.0  - Initial release

#include <EEPROM.h>

// Note: this is Arduino Joystick Library 2.1.1 by Matthew Heironimus
// https://github.com/mheironimus/arduinojoysticklibrary
#include <Joystick.h>

// Target: 
//  Arduino Pro Micro
// Connections: 
//  AS5600s Analog Mode (A0,A1) 
//  Pushbuttons connected to ground using internal pullups (A2,A3)

// Paddle 0
const int ANALOG_PIN0 = A0;
const int BUTTON_PIN0 = A2;

// Paddle 1
const int ANALOG_PIN1 = A1;  
const int BUTTON_PIN1 = A3;

// TODO: implement the second device (A1,A3)

// Minimum angle step change (0..1023) required to trigger an update (effectively 0-256 -> 0-360)
const int ANGLE_CHANGE_THRESHOLD = 4;

// Debounce timing (ms)
const unsigned long DEBOUNCE_DELAY_MS = 30;

// Button state tracking (active LOW with INPUT_PULLUP)
// Button 0
int lastRawButton0State = HIGH;
int debouncedButton0State = HIGH;
unsigned long debounceButton0Time = 0;
// Button 1
int lastRawButton1State = HIGH;
int debouncedButton1State = HIGH;
unsigned long debounceButton1Time = 0;

// Angle state tracking
int lastAngle = -1;

// Angle 'zero' positions
int zeroAngle0 = 0;
int zeroAngle1 = 0;

// The Joystick status
Joystick_ Joystick(JOYSTICK_DEFAULT_REPORT_ID, JOYSTICK_TYPE_GAMEPAD,
  2, 0,                  // Button Count, Hat Switch Count
  true, true, false,     // X and Y, but no Z Axis
  false, false, false,   // No Rx, Ry, or Rz
  false, false,          // No rudder or throttle
  false, false, false);  // No accelerator, brake, or steering

void setup() {
  pinMode(ANALOG_PIN0, INPUT);
  pinMode(BUTTON_PIN0, INPUT_PULLUP);
  pinMode(ANALOG_PIN1, INPUT);
  pinMode(BUTTON_PIN1, INPUT_PULLUP);

  debouncedButton0State = digitalRead(BUTTON_PIN0);
  lastRawButton0State = debouncedButton0State;

  debouncedButton1State = digitalRead(BUTTON_PIN1);
  lastRawButton1State = debouncedButton1State;
  
  lastAngle = analogRead(ANALOG_PIN0);

  // Check to see if the 'zero' angles should be updated
  check_zero_reset();

  // Read the 'zero' angle values
  EEPROM.get(0, zeroAngle0);
  EEPROM.get(2, zeroAngle1);

  // In case the zero value was uninitialized, 
  // legalize it by clamping to [0,1023]
  zeroAngle0 = zeroAngle0 & 0x03ff;
  zeroAngle1 = zeroAngle1 & 0x03ff;

  // Init the Joystick USB library
  Joystick.setXAxisRange(0, 1023);
  Joystick.setYAxisRange(0, 1023);
  Joystick.begin(false);  // Use explicit sends...
}

void loop() {
  // 1. Get the current time and check for button changes
  unsigned long now = millis();
  bool buttonChanged = false;

  // 2. Read and debounce pushbutton on A2
  int rawButton = digitalRead(BUTTON_PIN0);
  if (rawButton != lastRawButton0State) {
    debounceButton0Time = now;
    lastRawButton0State = rawButton;
  }
  if ((now - debounceButton0Time) >= DEBOUNCE_DELAY_MS) {
    if (rawButton != debouncedButton0State) {
      debouncedButton0State = rawButton;
      buttonChanged = true;
    }
  }

  // 3. Read and debounce pushbutton on A3
  rawButton = digitalRead(BUTTON_PIN1);
  if (rawButton != lastRawButton1State) {
    debounceButton1Time = now;
    lastRawButton1State = rawButton;
  }
  if ((now - debounceButton1Time) >= DEBOUNCE_DELAY_MS) {
    if (rawButton != debouncedButton1State) {
      debouncedButton1State = rawButton;
      buttonChanged = true;
    }
  }

  // 4. Read AS5600 analog value on A0 (0..1023)
  int currentAngle = analogRead(ANALOG_PIN0);
  int angleDelta = abs(currentAngle - lastAngle);
  bool angleChanged = (lastAngle < 0) || (angleDelta >= ANGLE_CHANGE_THRESHOLD);

  // 5. Emit a USB message whenever angle value or debounced button state changes
  if (buttonChanged || angleChanged) {
    lastAngle = currentAngle;

    // Update the structure
    Joystick.setXAxis(remap(lastAngle, zeroAngle0));
    Joystick.setYAxis(remap(lastAngle, zeroAngle0));
    Joystick.setButton(0, debouncedButton0State == LOW);
    Joystick.setButton(1, debouncedButton1State == LOW);
    // Send it
    Joystick.sendState();
  }
}

// Apply the zero offset and wrap it around 12bits [0,1023]
int remap(int sensor, int zero) {
  return (sensor - zero) & 0x03ff;
}

void check_zero_reset() {
// If the pushbutton is down for 3s on startup, save the current angle as the 'zero' position
  int startT = millis();
  while (millis() - startT < 3000) {
    if (digitalRead(BUTTON_PIN0) == HIGH) return;
  }

  // Write the 'zero' points to the first 4 bytes of the EEPROM (PDL0 - 16bits, PDL1 - 16bits)
  zeroAngle0 = analogRead(ANALOG_PIN0);
  zeroAngle1 = analogRead(ANALOG_PIN0);
  EEPROM.put(0, zeroAngle0);
  EEPROM.put(2, zeroAngle1);
}
