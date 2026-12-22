// Debug switches: uncomment locally inside a component's script_component.hpp, never commit them enabled.
// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#include "\x\cba\addons\main\script_macros_common.hpp"
#include "\x\cba\addons\xeh\script_xeh.hpp"

#undef PREP
#define PREP(fncName) [QPATHTOF(functions\DOUBLES(fnc,fncName).sqf), QFUNC(fncName)] call CBA_fnc_compileFunction
// Function in a subfolder: functions\<sub>\fnc_<name>.sqf
#define PREP_SUB(sub,fncName) [QPATHTOF(functions\sub\DOUBLES(fnc,fncName).sqf), QFUNC(fncName)] call CBA_fnc_compileFunction
#define PREP_RECOMPILE_START ; /* disabled */
#define PREP_RECOMPILE_END ; /* disabled */

// Calls the function by name, so that a recompiled function is used right away
#define LINKFUNC(fncName) {_this call FUNC(fncName)}
