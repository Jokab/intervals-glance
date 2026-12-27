# Intervals glance

A Connect IQ glance for the Garmin Forerunner 255S Music that shows fitness, fatigue and form from [intervals.icu](https://intervals.icu).

| Glance | Today | Fitness and fatigue | Form |
|---|---|---|---|
| ![Glance](docs/glance.png) | ![Today](docs/today.png) | ![Fitness and fatigue](docs/trend.png) | ![Form](docs/form.png) |

The screenshots show made-up data.

- **Glance:** today's fitness (CTL), fatigue (ATL) and form (CTL − ATL), coloured by zone. Without the phone it turns grey and shows when the values were fetched.
- **Today:** form on a zone gauge, with fitness, ramp rate and fatigue.
- **Fitness and fatigue:** the last six weeks.
- **Form:** the last six weeks, one bar a day, coloured by zone.

Press up and down to move between the pages. Form is shown in absolute values: Transition above 20, Fresh 5 to 20, Grey zone −10 to 5, Optimal −30 to −10, High risk below −30.

The watch fetches new values every 30 minutes, and when you open the app. The request goes through Garmin Connect on the phone.

## Install

1. Set up the SDK, the Forerunner 255S Music device and a developer key as in Garmin's [Getting Started](https://developer.garmin.com/connect-iq/connect-iq-basics/getting-started/).
2. Copy `source/Secrets.mc.example` to `source/Secrets.mc` and put your intervals.icu API key in it (Settings → Developer Settings). The file is git-ignored.
3. Build for `fr255sm`:
   ```sh
   monkeyc -d fr255sm -f monkey.jungle -o bin/intervals.prg -y <your developer key> -r
   ```
4. Copy `bin/intervals.prg` to the watch as in [Side Loading an App](https://developer.garmin.com/connect-iq/connect-iq-basics/your-first-app/). On a Mac this needs an MTP app such as [OpenMTP](https://openmtp.ganeshrvel.com).

The API key is compiled into `intervals.prg`, so don't share the file.

## Other watches

The app is made for the Forerunner 255S Music, but it is easy to adapt. Add the watch's product id in `manifest.xml` and build with `-d` set to it. The glance takes its size from the watch. The detail pages are drawn for a round 218 × 218 screen, so on another size their coordinates in `source/DetailView.mc` need adjusting.
