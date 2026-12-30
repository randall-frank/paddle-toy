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

The design is about as simple as can be.  A single Arduino is used with a pair of pushbuttons and a single hall effect sensor.  Using built-in pullups, only seven pads need be soldered.  

Care must be taken when programming the micro-controller as once programmed, it will appear as a 'joystick' to the host.  The 'reset' pad (or button if the controller has one) can be used to reprogram the device if needed.  This design uses the hall effect board in 'analog' mode.  One may need to remove a resistor from the board to switch it into this mode.


Schematic View of the Device
^^^^^^^^^^^^^^^^^^^^^^^^^^^^

The following is a notional schematic of a cross section of the device.  There is a dial on top with a 12mm hex shaft connection and a slot for the top of a 5mm shaft.  The shaft passes through a pair of bearings and slots into the top hole of a cam.  The cam has a spot for the hall effects magnet.  Affix the magnet in the hole with a drop of rubber cement.  The magnet should sit flush with the bottom of the cam. 

The second part of the cam is optional.  A curved block will act as a stop for the cam if you want to limit the range of the dial.  If free rotation is desired, do not include the block.  Otherwise, a pair of screws are used to affix the stop to the lid of the box (and can be removed later if needed).


.. raw:: html

   <p align="center">
     <img src="drawing.svg" style="width:600px; height:auto;">
   </p>


The Case Model
^^^^^^^^^^^^^^

This model was generated using OpenSCAD.  The source code can be downloaded `here. <https://github.com/randall-frank/paddle-toy/raw/refs/heads/main/paddle.scad>`_.  There are a lot of parameters to the model which can be modified as desired.   

One interesting note is that the model includes a "test strip" of holes of varying diameters.  These holes can be used to test the fit of the paddle in the slot.  Printers can have different tolerances and the test strip can be used to find the best fit.  There is need for a 5mm hole that should fit snugly and smaller holes for screws.

The OpenSCAD file includes models of the Arduino and hall effects sensor.  These should not be printed.  They are included in the 'view' version of the .3mf file, but not in the 'print' version of the file.

.. raw:: html

   <p align="center">
      <a href="http://3dviewer.net/#model=https://github.com/randall-frank/paddle-toy/blob/master/paddletoy_view.3mf" target="_blank" rel="noopener noreferrer">
         <img src="media/stl.png" style="width:600px; height:auto;">
      </a>
   </p>

`Interactive 3D view <http://3dviewer.net/#model=https://github.com/randall-frank/paddle-toy/blob/master/paddletoy_view.3mf>`_ of the STL model.


.. raw:: html

   <p align="center">
     <img src="media/plate.png" style="width:600px; height:auto;">
   </p>


A `printable version <https://github.com/randall-frank/paddle-toy/raw/refs/heads/main/paddletoy_print.3mf>`_ of the 3D model from Bambu Studio.


The Dial
^^^^^^^^

Any RC wheel with a 12mm hex can be used as the dial.  One is included in the project.  It was made using the `Wheel Studio <https://randall-frank.github.io/wheel_studio/>`_ online tool.  Use the file **dial_params.json** as the input to the online tool and the output will be the file **dial.stl**.  This file is imported by the **paddle.scad** file to generate the final enclosure.


Diagram of the circuit
^^^^^^^^^^^^^^^^^^^^^^

.. raw:: html

   <p align="center">
     <img src="media/circuit.png" style="width:600px; height:auto;">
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

    The AS5600 needs to be in analog mode.  In many cases, the resistor R4 (near the GP0 pin) 
    needs to be removed.  With the resistor in place, the output on GP0 is PWM.  With it 
    removed, the output is an analog signal from [GND, VCC].


Building
~~~~~~~~

Print the **paddletoy_print.3mf** file for the enclosure (it can be regenerated using the **paddle.scad** file using OpenSCAD if needed).  Program the Arduino with the **paddletoy/paddletoy.ino** file.  Solder a few wires, put the enclosure together, and you're done!

Construct the lid of the enclosure. Place a bearing in the space on the top of the lid and a second on the bottom of the lid.  Pass the metal axel through the bearings then press fit the cam top and bottom.

.. raw:: html

   <div style="display:flex; gap: 10px; justify-content: center;">
     <img src="media/bearing.png" style="width:25%; height:auto; object-fit: cover;">
     <img src="media/lid_top.png" style="width:25%; height:auto; object-fit: cover;">
     <img src="media/lid_bottom.png" style="width:25%; height:auto; object-fit: cover;">
   </div>


The blue cam stop has been screwed into the lid.  It prevents the dial from rotating a full 360 degrees.


.. raw:: html

   <p align="center">
     <img src="media/case_bottom.png" style="width:600px; height:auto;">
   </p>

The case bottom has been assembled with the PCBs mounted.  Screws can be used to hold the hall effects chip in place. Notice that R4 has been removed from the hall effect PCB in the image. The micro-controller should fit snugly into the case, but can be held in place with some hot glue if needed.

.. raw:: html

   <p align="center">
     <img src="media/paddletoy.png" style="width:600px; height:auto;">
   </p>

Plug a USB C cable into the micro-controller and plug the other end into a PC and one should see a new game controller device in the device manager.

Calibration
^^^^^^^^^^^

One interesting issue is that there is no simple way to set the 'zero' point for the controller as the magnet can be difficult to adjust.  Instead, there is a feature in the software that can help.  If one holds the paddle '0' button down as the device starts up, it will measure and store the "zero point".  One needs to hold the button down before the chip is powered and needs to be held down for 5 full seconds.  The zero point is stored in the micro-controller nvram.


Things To Do
~~~~~~~~~~~~

- Handle a second input pair in the Arduino code
- Perhaps make the lid and case bottom a little thicker
- Improve ergonomics
- Consider getting a USB ID via the `Open Registry <https://github.com/openmoko/openmoko-usb-oui>`_

License
-------
`PaddleToy` is licensed under the MIT license.
