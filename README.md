# Wayland bindings for The Odin programming langauge

All the bindings are generated from xml files in `protocols/` directory.

The Client side bindings are available in `bindings/client/` directory. 
Server side bindings are W.I.P ATM.

Both the Client and Server bindings are designed to load `libwayland-client.so` or `libwayland-server.so` respectively at runtime when `init()` is called. No need to `foreign import` the shared object files manually.
