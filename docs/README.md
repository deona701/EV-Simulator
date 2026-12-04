# EV Simulator

A Qt Quick dashboard prototype for an electric vehicle. It combines a live vehicle-state simulation with navigation, a 3D car view, and a music player.

## Features

- Speedometer, battery charge, estimated range, and energy-efficiency readouts
- Normal, Eco, and Sport drive modes
- Simulated acceleration, braking, regenerative braking, and one-pedal driving
- Battery and motor temperature readings with cooling-fan status
- Interactive map, rotatable 3D vehicle model, and music player
- Adjustable media volume and seat-heating level

## Requirements

- Qt 6.12 with Quick, Quick 3D, Positioning, Location, Multimedia, and ShaderTools
- CMake 3.16 or later
- A C++ compiler supported by Qt
- Python 3 for the local map tile server

The Qt installation path is currently set in `CMakeLists.txt` to `/home/d701/Qt/6.12.0/gcc_64`. Update `CMAKE_PREFIX_PATH` there if Qt is installed elsewhere.

## Build

From the repository root:

```sh
cmake -S . -B build
cmake --build build
```

The build produces the `appev_simulator` application in the build directory. The project can also be opened in Qt Creator as a CMake project.

## Run

The map uses a local tile proxy. Start it in one terminal:

```sh
cd tiles
python3 tiles.py
```

Then launch the simulator from the build directory in another terminal:

```sh
./appev_simulator
```

The proxy fetches map tiles on demand from OpenStreetMap and caches them according to the service's HTTP headers. An internet connection is needed for tiles that are not cached. This setup does not provide offline maps. The map displays OpenStreetMap attribution as required by the [tile usage policy](https://operations.osmfoundation.org/policies/tiles/).

## Controls

| Input | Action |
| --- | --- |
| Hold `Space` | Accelerate |
| Hold `B` | Brake |
| `E` | Eco mode |
| `N` | Normal mode |
| `S` | Sport mode |
| `O` | Toggle one-pedal mode |
| Click `NAV`, `CAR`, or `MEDIA` | Change center display |
| Drag the map | Pan |
| Mouse wheel or touchpad scroll over the map | Zoom |
| Drag the 3D car | Rotate the model |
| Click or drag the volume bars | Adjust media volume |
| Click the seat card | Cycle seat heating: Off, Low, Medium, High |

## Project layout

- `src/` — C++ vehicle simulation and QML properties
- `qml/` — dashboard, map, car, and media views
- `assets/` — music, images, and 3D vehicle assets
- `shaders/` — map appearance shader
- `tiles/` — local map tile proxy and its cache

## Credits

### Music

Tracks from Pixabay:

- “Industrial” by audioknap
- “Synthwave” by mondamusic
- “Cyberpunk” by monume
- “Interstellar Dance” by psychronic
- “Dark Synthwave (Black Neon)” by turtlebeats
- “Dark Synthwave (Spectral)” by turtlebeats

### 3D model

Tesla Model S by [neilnextlobo on CGTrader](https://www.cgtrader.com/designers/neilnextlobo), under a royalty-free license.

### Image

Car seat icon by [Game-icons.net](https://www.svgrepo.com/author/game-icons.net/), via SVGRepo under a CC Attribution license.

## License

Copyright (c) 2026 @deona701. All rights reserved.

This source code is proprietary and provided for viewing and evaluation only. Reuse, modification, distribution, and commercial use require written permission from the copyright holder.
