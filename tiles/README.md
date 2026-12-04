# OpenStreetMap tile proxy

Start the tile server before running the simulator:
python3 tiles.py

The server fetches only the tiles requested by the visible map from
`https://tile.openstreetmap.org/` and caches them according to the service's
HTTP caching headers. It needs an internet connection for tiles that are not
already cached. It does not pre-download areas or provide offline maps.