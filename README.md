# Plasma UPS Monitor

See your UPS charge, estimated runtime, and load in KDE Plasma 6. Put a compact battery display in the panel or add a detailed readout to the desktop. Both work with a local or remote UPS served by Network UPS Tools (NUT).

[Download the latest release](https://github.com/maku2903/plasma-ups-monitor/releases/latest) · [KDE Store](https://store.kde.org/p/2364633) · [Check UPS compatibility](https://networkupstools.org/stable-hcl.html)

**Panel demo.** The battery icon cycles through UPS readings.

![Animated demo of the UPS readings carousel inside the Plasma panel battery icon](screenshots/panel-carousel.gif)

**Battery warning demo.** The orange battery icon pulses as the carousel shows UPS load, output voltage, and battery charge.

![Pulsing orange battery icon cycling through UPS load, output voltage, and charge](screenshots/panel-battery-warning.gif)

## Panel and desktop views

**Panel.** Keep charge, watts, or runtime in view. Hover for the readings and events you select.

![Plasma panel battery icon showing 42 minutes of runtime and a tooltip with UPS status, charge, power, load, voltage, and the last outage](screenshots/panel-tooltip.png)

**Desktop.** See the UPS model, power source, battery charge, power, output voltage, estimated runtime, load, and last observed outage together.

![Desktop UPS Monitor showing an online Eaton Ellipse ECO 1600 at 100 percent charge with power, voltage, runtime, load, and last outage](screenshots/desktop-overview.png)

The screenshots show UPS Monitor 0.3.0 in the Breeze Dark theme.

## What you can customize

| Setting | What it does |
| --- | --- |
| **Panel readings** | Show or hide the battery icon, charge, power, and runtime. The battery fill follows the reported charge. Set a fixed icon size if you prefer. |
| **Tooltip** | Choose the readings and events shown on hover, including input and output voltage, battery health, the last self-test result, and the age of the last successful reading. |
| **Carousel** | Rotate selected readings on the panel or inside the battery icon. Set the interval and choose instant switching, a directional slide, or a fade with adjustable duration. |
| **Battery states** | Choose colors, pulsing, and a pinned reading for battery operation and low battery. Configure charging and alarm indicators and the display when telemetry is unavailable. |
| **Notifications** | Opt in to desktop notifications for new UPS alarms and battery replacement events. Multiple widgets watching the same configured UPS receive one notification per incident in a Plasma session. |
| **Language** | Follow KDE or choose English, German, French, Polish, Italian, Spanish, Japanese, or Simplified Chinese. English fills in missing translations. |

<details>
<summary>Preview the settings</summary>

**General settings.** Choose the language, NUT target, refresh interval, and panel readings.

![General settings with language selection, UPS connection, and controls for what appears in the panel](screenshots/general-settings.png)

**Tooltip settings.** Choose the status, history, and live readings shown on hover.

![Tooltip settings grouped into status and history and live readings](screenshots/tooltip-settings.png)

**Carousel settings.** Select readings, their display interval, and how the widget switches between them.

![Carousel settings with selected readings, a four-second interval, and a top-to-bottom transition](screenshots/carousel-settings.png)

**Battery icon settings.** Set a fixed size and tailor the display when the UPS switches to battery or reaches a warning threshold.

![Battery icon settings with a fixed size of 55 by 20 pixels](screenshots/battery-icon-settings.png)

![Battery profiles for battery operation, low battery, and charging, with thresholds of 20 percent or 5 minutes](screenshots/battery-behavior.png)

</details>

## Install and connect

1. Use **KDE Plasma 6** on a machine with the NUT client command `upsc`. Your NUT server can run on the same machine or on another host. Check that the client can read your UPS. Replace the example address with yours.

   ```bash
   upsc eaton@localhost
   ```

2. Download [the latest widget ZIP](https://github.com/maku2903/plasma-ups-monitor/releases/latest/download/plasma-ups-monitor-latest.zip). Install it through Plasma’s **Get New Widgets** menu or run the command below from the download directory. For an existing installation, use `-u` in place of `-i`. See the [Plasma widget guide](https://docs.kde.org/stable_kf6/en/plasma-desktop/plasma-desktop/plasma-desktop.pdf#page=14).

   ```bash
   kpackagetool6 -t Plasma/Applet -i plasma-ups-monitor-latest.zip
   ```

3. Use **Add Widgets** to place **UPS Monitor** on your panel or desktop. Open its settings, choose a detected local UPS or enter a NUT target such as `ups@192.168.1.20`, and apply. The initial target is `eaton@localhost` and the default refresh interval is 10 seconds.

### Install the development version

```bash
git clone https://github.com/maku2903/plasma-ups-monitor.git
cd plasma-ups-monitor
kpackagetool6 -t Plasma/Applet -i package
```

Use `-u package` to update an existing installation from the checkout.

## Readings and warnings

- Available readings depend on the UPS and its NUT driver. Missing readings can appear as **N/A** in the desktop view. The carousel skips unavailable readings, and the tooltip omits optional fields that the device does not report.
- The widget records the last outage it observes when the UPS switches to battery power. If the driver reports only nominal output voltage, the tooltip labels that value as nominal.
- State-specific behavior starts disabled. Enable it under **Battery icon** to use profiles and thresholds. The initial low-battery thresholds are **20% charge** or **5 minutes of estimated runtime** while on battery. The widget also honors NUT’s low-battery flag.
- A pinned reading pauses the carousel. The normal display resumes when the warning clears. Desktop notifications use KDE’s notification QML module when available.

## Development

- Run `plasmawindowed io.maciek.plasma.upsmonitor` to preview an installed copy.
- Run `qmltestrunner -input tests` with the Qt 6 test runner to check settings, language selection, and UPS state handling.
- Edit `translations/messages.tsv` and run `python3 scripts/build-translations.py` to rebuild translations. This requires GNU gettext (`msgfmt`).
- Run `bash scripts/build-release-archives.sh` to build versioned and stable-name ZIPs in `dist/`.

## License

MIT. See [LICENSE](LICENSE).
