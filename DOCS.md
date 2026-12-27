# rsg-vehicledamage documentation

> **For FiveM for GTA V Enhanced only.**

## Overview
Runs on the client of the driver, whose game controls the vehicle. It compares the vehicle's speed over 150 ms; when it drops sharply together with a collision, that is an impact. What the impact breaks depends on the km/h lost and the side that was hit. Vehicles without a player at the wheel keep the damage of the normal game.

## Requirements
rsg-core. No tables, no items, no server side.

## An impact
| Part | Default | Setting |
|---|---|---|
| Engine health lost (of 1000), head-on | 20 km/h: 0, 40: 80, 60: 200, 90: 420, 130 and more: 700 | `Impact`, `Strength` |
| Share by side | end with the engine 100%, a side 60%, the other end 35% | `Zones` |
| Share by vehicle | motorcycles and cars 100%, off-road and vans 80%, utility, service and emergency 60%, industrial and commercial 50%, military and the armoured van 30% | `Classes`, `Models` |
| Armour from rsg-customs | 8% less for each level | `ArmourPerLevel` |
| Engine stops | from 40 km/h, for 2 to 5 seconds | `Stall` |
| Tyre nearest to the impact bursts | 0% at 45 km/h up to 60% at 110 km/h, at most 2 flat tyres | `Tyres` |
| Steering bends | from 35 km/h; not motorcycles | `Pull` |

- When the game itself took more engine health than the table says, the game's value counts. The two are not added up.
- A hard landing counts half.
- Body and petrol tank health are left to the game. Tips and bonuses of the jobs that look at the body stay as they were.
- `Strength = 0` switches the whole resource off.

## A damaged engine
| Engine health | Power |
|---|---|
| 700 and more | 100% |
| 400 | 75% |
| 150 (`Floor`) | 40% |

Below 300 the engine also cuts out for 1 to 3 seconds every 30 to 75 seconds.
Crashes never take the engine below `Floor`, and a damaged engine no longer gets worse by itself. Most jobs end the shift when the engine reaches 0, so keep `Floor` above 0. Bullets, fire and explosions still destroy a vehicle.

## Repairs
Any repair that restores the vehicle (`SetVehicleFixed`, engine and body at 1000) also straightens the steering: rsg-mechanic, rsg-customs, rsg-dealership, rsg-carwash and rsg-admin. Repair prices follow engine health, so hard crashes cost more than before.

## Other resources
- rsg-dealership and rsg-garages save engine, body and tank health, as before. Tyres and steering are not saved: they are whole when the car is taken out again. An engine is saved with at least the dealership's `Config.Damage.MinEngine` (250).
- rsg-cartheft and rsg-chopshop look at engine health for the condition of a car, so careless driving costs more there.
- Races and the test track have the same damage.
- Vehicles of staff in god mode are not damaged.

## State bag
`rsg_steerpull` on the vehicle: how far the steering pulls, left positive. Removed after a repair.

## Exports
Client: `GetPower(vehicle)` returns the engine power left, 0 to 1.

## Notes
- Check in game: how strong the pull feels (`Pull.Max`), the size of the dents (`Dents`), and the damage at common speeds (`Strength`).
- Languages: en, de, el, es, fr, ja, nl, pl, pt-br, ro.

## Discord log
None: there is no server side.

## Support
https://buymeacoffee.com/rexshack · https://rexshack.tebex.store
