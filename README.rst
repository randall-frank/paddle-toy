PaddleToy
=========

|MIT| |openscad| |drawio|

.. |MIT| image:: https://img.shields.io/badge/License-MIT-yellow.svg
   :target: https://opensource.org/licenses/MIT

.. |openscad| image:: https://img.shields.io/badge/OpenSCAD-57A143.svg
    :target: https://github.com/openscad/openscad/

.. |drawio| image:: https://img.shields.io/badge/draw.io-DC6803.svg
    :target: https://www.drawio.com/


Overview
--------
This is a very simple project to create a dual **paddle** controller.  The basic
design is to use a pair of hall effects sensors attached to a 'paddle' dial and
a pair of push buttons to recreate the classic paddle controllers common in the
1980's on Apple II, Atari 2600 and other early home computers.  

This is an extremely simple design.  Connect the inputs to an Arduino Micro Pro
micro-controller and set the micro-controller to emulate a USB joystick.  The 
cases are 3D printed. Standard RC wheels can be used as the dials.
 
Tools used in this project:

- draw.io used to create images/diagrams
- Arduino IDE used to compile the source and program the micro-controller
- OpenSCAD used to create the STL files for 3D printing
- `Arduino Joystick Library <https://github.com/MHeironimus/ArduinoJoystickLibrary>`_ by Matthew Heironimus 

Design
------
Rough device design:

.. raw:: html

   <p align="center">
     <img src="drawing.svg" style="width:600px; height:auto;">
   </p>

STL model (OpenSCAD):

.. raw:: html

   <p align="center">
      <a href="http://3dviewer.net/#model=https://github.com/randall-frank/paddle-toy/blob/master/paddletoy.3mf" target="_blank" rel="noopener noreferrer">
         <img src="stl.png" style="width:600px; height:auto;">
      </a>
   </p>

`Interactive 3D view <http://3dviewer.net/#model=https://github.com/randall-frank/paddle-toy/blob/master/paddletoy.3mf>`_ of the STL model.


Circuit:

.. raw:: html

   <p align="center">
     <img src="circuit.png" style="width:600px; height:auto;">
   </p>

Partlist
~~~~~~~~
- Arduino Micro Pro - 16Mhz ATmega32u4 
- AS5600 Magnetic Encoder
- Pushbutton - panel mount, momentary contact, normally open
- Screws: 10 M3 6mm, 1 M3 6mm
- Bearing: 11mm O.D., 5mm I.D.
- Axel: 5mm dia, 20mm long
- PLA filament
- Wire

.. note::
    The AS5600 needs to be in analog mode.  In some cases, the resistor R4 (near the GP0 pin) 
    needs to be removed.  With the resistor in place, the output on GP0 is PWM.  With it 
    removed, the output is an analog signal from [GND, VCC].

Building
~~~~~~~~

Print the **paddletoy.stl** file for the enclosure (it can be regenerated using the **paddle.scad file** using OpenSCAD if needed).  Program the Arduino with the **paddletoy/paddletoy.ino** file.  Solder a few wires, put the enclosure together, and you're done!

Any RC wheel with a 12mm hex can be used as the dial.  One is included in the project using the `Wheel Studio <https://randall-frank.github.io/wheel_studio/>`_ online tool.  Use the file **dial_params.json** as the input to the online tool and the output will be the file **dial.stl**.  This file is imported by the **paddle.scad** file to generate the final enclosure.

TODO

Things To Do
~~~~~~~~~~~~
- Handle a second input pair in the Arduino code
- Consider reworking the Arduino code for non-blocking debouncing
- Consider getting a USB ID via the `Open Registry <https://github.com/openmoko/openmoko-usb-oui>`_

License
-------
`PaddleToy` is licensed under the MIT license.
