# Technology Stack

## Current choices

- Godot **4.7.2 stable**.
- GDScript and native Godot scenes/resources.
- Windows PC first; keyboard and controller.
- Local Git; repository supplied by the creator: `isharpals-06/TFG`.
- Godot JSON save in the user-data directory.
- Generated procedural ambience, slow area motifs, and event tones; no external audio library.
- Built-in image generation was used for the title-screen illustration.
- No third-party plugin or runtime service.
- Offline engine notices use `Engine.get_license_text()`, `get_copyright_info()` and `get_license_info()` from the running binary; asset provenance is explicitly included by the export preset. See [Godot's engine API](https://docs.godotengine.org/en/stable/classes/class_engine.html) and [notice guidance](https://docs.godotengine.org/en/stable/about/complying_with_licenses.html). This supplies runtime notices without choosing the project's own distribution license.

## Rendering

320×180 logical viewport, integer scaling, nearest texture filtering, GL Compatibility renderer. These values are a working baseline and still require display review.

## Deferred

External pixel editor, audio editor, signing, storefront, distribution channel, and any paid service. The matching Windows export template is installed and used by the local exporter. Do not add a dependency unless it solves a real project need.
