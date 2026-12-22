[QGVAR(maxHolograms), "SLIDER", [LLSTRING(SettingMax), LLSTRING(SettingMaxTip)], "HoloCom", [1, 8, 4, 0], 0] call CBA_fnc_addSetting;
[QGVAR(brightness), "SLIDER", [LLSTRING(SettingBrightness), LLSTRING(SettingBrightnessTip)], "HoloCom", [0.2, 3, 1, 2], 0] call CBA_fnc_addSetting;
[QGVAR(sameSide), "CHECKBOX", [LLSTRING(SettingSide), LLSTRING(SettingSideTip)], "HoloCom", true, 1] call CBA_fnc_addSetting;
[QGVAR(aiAnswer), "CHECKBOX", [LLSTRING(SettingAI), LLSTRING(SettingAITip)], "HoloCom", true, 1] call CBA_fnc_addSetting;
[QGVAR(around), "CHECKBOX", [LLSTRING(SettingRing), LLSTRING(SettingRingTip)], "HoloCom", true, 1] call CBA_fnc_addSetting;
[QGVAR(voice), "CHECKBOX", [LLSTRING(SettingVoice), LLSTRING(SettingVoiceTip)], "HoloCom", true, 1] call CBA_fnc_addSetting;
