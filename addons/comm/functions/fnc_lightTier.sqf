#include "..\script_component.hpp"
// Every frame: brightness the holograms need to be seen, from the exposure of the game (night, shade, full sun...)
private _exposure = ln (((apertureParams select 0) / LIGHT_NIGHT) max 0.5) / ln LIGHT_STEP;
private _level = (_exposure + 0.6 + ln GVAR(brightness) / ln LIGHT_STEP / 2.5) max 0 min (LIGHT_TIERS - 1);
// The materials are changed only when the exposure really moved. The level is rounded up, and the picture dimmed for the
// difference: brightened instead, its black background would become a grey veil
if (_level > GVAR(tier) || {_level < GVAR(tier) - 1.2}) then {GVAR(tier) = ceil _level};
GVAR(tierGain) = LIGHT_STEP ^ (2.5 * (_level - GVAR(tier)));
GVAR(sun) = _exposure > ([LIGHT_SUN, LIGHT_SUN - 0.5] select GVAR(sun)); // dark halo needed behind the holograms
