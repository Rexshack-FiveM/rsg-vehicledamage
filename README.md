# rsg-vehicledamage

> **For FiveM for GTA V Enhanced only.** Not tested on a live server.

Crashes have consequences for driving. The harder the impact, the more breaks:

- **Engine damage** by the speed lost in the impact. A head-on crash that takes 60 km/h off costs 20% engine health, 90 km/h costs 42%. A hit on the side or the other end costs less.
- **Less power** below 70% engine health, down to 40% of the power at the worst.
- **Stalling.** An impact of 40 km/h or more stops the engine for 2 to 5 seconds. Below 30% engine health it also cuts out now and then. It always starts again by itself.
- **Burst tyres** near the impact, from 45 km/h upwards by chance.
- **Bent steering** from 35 km/h upwards: the car pulls slightly to one side while you do not steer.
- **Bigger dents** where the car was hit.

**Nobody is left stranded.** A crash never destroys the engine and never sets the car on fire: at the worst the car limps on, also a police car or another job vehicle.

**Repairs** are the ones the server already has: a mechanic, a customs shop, the dealership, or the staff repair button. Each of them fixes everything above.

Large vehicles, police cars and other emergency vehicles take less damage. Armour fitted at a customs shop lowers it further, and bulletproof tyres do not burst. Bicycles, boats, aircraft and trains are not changed.

## Install
1. Requires rsg-core.
2. Add `ensure rsg-vehicledamage` to server.cfg after rsg-core.
3. No tables and no items.

Settings: `shared/config.lua`; `Config.Strength` makes all engine damage milder or harder. Language: `setr rsg_locale "en"` (en, de, el, es, fr, ja, nl, pl, pt-br, ro).

See DOCS.md for details.

## Discord log
Nothing is logged: this resource has no server side.

## Support
- https://buymeacoffee.com/rexshack
- https://rexshack.tebex.store

## License
Copyright (C) 2026 RexShack. Released under the [GNU General Public License v3.0](LICENSE) (GPLv3).
