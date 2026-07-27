# Real Rain

Real Rain adds staged, cinematic weather to Factorio 2.1. Storms build from drizzle into heavier rain, with layered rain sheets, tile-aware splashes, wind gusts, thunder, lightning flashes, and a short visual tail after the rain ends.

## Highlights

- Five weather stages: drizzle, rain, heavy rain, storm, and monsoon
- Separate rain-only, thunder-and-rain, and full-thunderstorm modes
- Foreground, midground, and mist rain layers
- Wind direction changes and optional gust ambience
- Splashes that react to water, concrete, factory floors, dirt, and grass
- Area-aware ambience around forests, factories, and water
- Blue-white lightning flashes with linked distant, close, rolling, and monsoon thunder
- Optional solar-output reduction, pollution washout, and fire extinguishing
- Cinematic, Balanced, and UPS Saver performance modes
- Nauvis-only weather by default, with Space Platform surfaces always excluded

## Settings

The Balanced preset and performance mode are recommended for most saves. The visual-density and splash settings have the largest performance impact.

Solar efficiency is expressed as a percentage of each surface's normal output. For example, `55` reduces a surface to 55% of its usual solar output while it rains. Set it to `-1` to disable the solar effect.

## Commands

Weather commands are available to everyone in single-player and to administrators in multiplayer.

```text
/real-rain status
/real-rain clear 300
/real-rain drizzle 240
/real-rain rain 240
/real-rain heavy 240
/real-rain thunder-rain 240
/real-rain thunderstorm 240
/real-rain storm 240
/real-rain monsoon 240
```

- `rain` creates rain without thunder or lightning.
- `thunder-rain` adds thunder sounds without lightning flashes.
- `thunderstorm` and `storm` create rain, lightning flashes, and linked thunder.

Immediate thunder and lightning tests:

```text
/real-rain thunder close
/real-rain thunder roll
/real-rain lightning close
/real-rain strike monsoon
/real-rain thunder-test
```

Short aliases:

```text
/rr
/rrrain 300
/rrthunderrain 300
/rrstorm 300
/rrthunder close
/rrlightning close
/rrstrike monsoon
/rrtest
```

Forced weather durations are rounded to whole seconds, must be positive, and are capped at seven real-time days.

## Remote interface

Other mods can read or control Real Rain through the `real-rain` remote interface:

```lua
remote.call("real-rain", "is_raining", surface.index)
remote.call("real-rain", "stage", surface.index)
remote.call("real-rain", "time_left", surface.index)
remote.call("real-rain", "describe", surface.index)
remote.call("real-rain", "force_stage", surface.index, "storm", 240)
remote.call("real-rain", "force_clear", surface.index, 300)
remote.call("real-rain", "force_weather_combo", surface.index, "rain", 240)
```

See `CREDITS.md` for sound sources and licence information.
