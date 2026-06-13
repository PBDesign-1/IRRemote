# IR32 - Infrared ESP32 Sender with App
<a href='https://play.google.com/store/apps/details?id=com.pbdev.oneofthem'>
  <img width="auto" height="50" alt="image" src="https://github.com/user-attachments/assets/dcfad0ec-b05e-4bcb-a845-2dae2688432d" />
</a>
<br />
One of Them is a version of the popular party game "Impostor" which trended on social media. The essence of the game is that all of the players get a term. Except one, who is the imposter, who has to stay unnoticed.

## Microcontroller
### Hardware
The hardware consists of:

- 1x ESP32 with BLE ( [On Amazon](https://www.amazon.de/dp/B0DB8CYQBS) )
- 1x 1000mA 3.7V Battery ( [On Amazon](https://www.amazon.de/dp/B0DPZLNQ2C) )
- 1x Type-C USB 5V 1A 18650 Lithium Battery Charger Module ( [On Amazon](https://www.amazon.de/dp/B0B17R8CMG) )
- 1x HT7333-A 3.3 V 0.25 A LDO linear voltage regulator ( [On Amazon](https://www.amazon.de/dp/B0B17R8CMG) )
- 1x SS12F15 Mini Switch, 3-pole microswitch ( [On Amazon](https://www.amazon.de/dp/B0F7R18ZMT) )
- 1x JST 1.25 mm 2-Pin Micro Electronics Female Connector ( [On Amazon](https://www.amazon.de/dp/B0DK2113KL) )
- 1x Perfboard 40x60mm ( [On Amazon](https://www.amazon.de/dp/B0GFB1F1XL) )
- 1x 25 Ω Resistor
- 1x 1k Ω Resistor
- 1x IR LED

### Tech Stack
* **Plattform:** [PlattformIO](https://platformio.org/)
* **Framework:** [Arduino](https://www.arduino.cc/)
* **Language:** C++
* **Libaries** <ul>
  <li><strong>Sending IR-Codes </strong> <a href="https://github.com/crankyoldgit/irremoteesp8266">IRremoteESP8266</a></li>
  <li><strong>BLE </strong><a href="https://github.com/arduino-libraries/ArduinoBLE/tree/master">ArduinoBLE</a></li>
</ul>

## App
The app allows the users to:
- Connect to their ESP32 via BLE
- Send IR Hex-Codes to the ESP32
- Save IR Hex-Codes

### Connecting
The app either connects automatically on start or provides you a button to connect. After that the user gets a animated overview of the connection stage.

<p>
  <img height="500" alt="Screenshot 2026-06-13 174115" src="https://github.com/user-attachments/assets/16529bdc-2c0e-4a1c-a134-125b1ef7dd73" />
    &nbsp;&nbsp;&nbsp;&nbsp;
  <img height="500" alt="Screenshot 2026-06-11 220511" src="https://github.com/user-attachments/assets/a5b1ba8d-63a4-43bc-92da-26994e097ce8" />
</p>

### Sending codes
Once connected to the ESP32 the user can send IR codes to the ESP32 which will emit the signal with an IR LED. There is a wide range of protocols to choose from. Choosing a specific protocol can make the signal more reliable but sending codes with the standard protocol NEC also works perfectly fine most of the time. After clicking the send buttun the Code is send to the ESP32 through BLE.

<img height="500" alt="Screenshot 2026-06-12 112701" src="https://github.com/user-attachments/assets/0273b70f-9974-48b0-b381-ad3633d1a5a4" />

### Saving codes
Saving codes from the code sending screen is possible by clicking on the save button next to the send button. All saved codes are visible on the saved codes screen and can be executed easily by clicking on the play icon on the left side of the codes element.

<img height="500" alt="Screenshot 2026-06-12 114359" src="https://github.com/user-attachments/assets/d6c3af4a-63d4-4c8b-8d7b-da0a9bccfc9e" />


### Design
#### Color Scheme
-> Minimalistic, techy
| Primary | Secondary | Background |
| :---: | :---: | :---: |
| <img width="100" height="100" alt="IR32-prim" src="https://github.com/user-attachments/assets/bf2054a2-832c-4755-a726-6d361e6867e0" /> | <img width="100" height="100" alt="IR32-sec" src="https://github.com/user-attachments/assets/e0ed65e5-b435-4892-84b0-9cb9b41028f6" /> | <img width="100" height="100" alt="IR32-bg" src="https://github.com/user-attachments/assets/d0c61bfa-0e7c-47b1-8b3a-e8ba7f5e06b3" /> |
| `#A2D5C6` | `#CFFFE2` | `#000000` |

### Tech Stack
* **Framework:** [Flutter](https://flutter.dev)
* **Language:** [Dart](https://dart.dev)
* **Libaries** <ul>
  <li><strong>State Management </strong> <a href="https://riverpod.dev/">flutter_riverpod</a></li>
  <li><strong>Unique IDs </strong><a href="https://pub.dev/packages/uuid">uuid</a></li>
  <li><strong>Path Handeling </strong><a href="https://pub.dev/packages/path">path</a></li>
  <li><strong>BLE </strong><a href="https://pub.dev/packages/flutter_blue_plus">flutter_blue_plus</a></li>
  <li><strong>Local Database </strong><a href="https://pub.dev/packages/sqflite">sqflite</a></li>
  <li><strong>Splash Screen</strong> <a href="https://pub.dev/packages/flutter_native_splash">flutter_native_splash</a></li>
  <li><strong>App Icon</strong> <a href="https://pub.dev/packages/flutter_launcher_icons">flutter_launcher_icons</a></li>
  <li><strong>Animation</strong> <a href="https://pub.dev/packages/flutter_animate">flutter_animate</a></li>
</ul>
