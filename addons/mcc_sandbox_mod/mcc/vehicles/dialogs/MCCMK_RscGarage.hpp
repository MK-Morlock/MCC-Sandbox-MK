/*
	Based on the Zeus Enhanced (ZEN) garage by mharis001 - https://github.com/zen-mod/ZEN - GPLv3. Changed for MCC Sandbox MK.
*/
#define MKZG_QUOTE(var1) #var1
#define MKZG_GW (((safezoneW / safezoneH) min 1.2) / 40)
#define MKZG_GH ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)
#define MKZG_W(N) ((N) * MKZG_GW)
#define MKZG_H(N) ((N) * MKZG_GH)

class RscFrame;
class RscListBox;
class RscButtonMenu;
class RscButtonArsenal;
class RscActivePicture;

class MCCMK_RscGarage {
    idd = 10511;
    onKeyDown = "_this call MCCMK_fnc_zgKey";
    onMouseButtonDown = "_this call MCCMK_fnc_zgMouseDown";
    onMouseButtonUp = "_this call MCCMK_fnc_zgMouseUp";
    onUnload = "if (!isNil 'MCCMK_zgActive') then {[] call MCCMK_fnc_zgClose}";
    class controlsBackground {
        class BlackLeft: RscText {
            idc = -1;
            x = "safeZoneXAbs";
            y = "safeZoneY";
            w = "safeZoneXAbs - safeZoneX";
            h = "safeZoneH";
            colorBackground[] = {0, 0, 0, 1};
        };
        class BlackRight: BlackLeft {
            x = "safeZoneX + safeZoneW";
        };
        class MouseArea: RscText {
            idc = 300;
            onMouseMoving = "_this call MCCMK_fnc_zgMouse";
            onMouseHolding = "_this call MCCMK_fnc_zgMouse";
            onMouseZChanged = "_this call MCCMK_fnc_zgMouseZ";
            onMouseButtonClick = "_this call MCCMK_fnc_zgMouseClick";
            style = 16;
            x = "safeZoneX";
            y = "safeZoneY";
            w = "safeZoneW";
            h = "safeZoneH";
        };
    };
    class controls {
        class MenuBar: RscControlsGroupNoScrollbars {
            idc = 340;
            x = MKZG_QUOTE(safeZoneX + MKZG_W(0.5));
            y = MKZG_QUOTE(safeZoneY + safezoneH - MKZG_H(1.5));
            w = MKZG_QUOTE(safeZoneW - MKZG_W(1));
            h = MKZG_QUOTE(MKZG_H(1));
            class controls {
                class ButtonClose: RscButtonMenu {
                    onButtonClick = "[] call MCCMK_fnc_zgClose";
                    text = "$STR_DISP_CLOSE";
                    tooltip = "Exit Garage (Escape)";
                    x = 0;
                    y = 0;
                    w = MKZG_QUOTE((safeZoneW - MKZG_W(1)) / 5);
                    h = MKZG_QUOTE(MKZG_H(1));
                };
                class ButtonHide: ButtonClose {
                    onButtonClick = "[] call MCCMK_fnc_zgToggleUI";
                    text = "$STR_CA_HIDE";
                    tooltip = "Hide Interface (Backspace)";
                    x = MKZG_QUOTE((safeZoneW - MKZG_W(1)) / 5 + MKZG_W(0.1));
                    w = MKZG_QUOTE((safeZoneW - MKZG_W(1)) / 8);
                };
                class ButtonApply: ButtonHide {
                    idc = 341;
                    onButtonClick = "[] call MCCMK_fnc_zgApplyAll";
                    text = "Apply To All";
                    tooltip = "Apply the current vehicle's customization to all selected vehicles of this type.";
                    x = MKZG_QUOTE((safeZoneW - MKZG_W(1)) / 5 + (safeZoneW - MKZG_W(1)) / 8 + MKZG_W(0.2));
                };
            };
        };
        class InfoGroup: RscControlsGroupNoScrollbars {
            idc = 350;
            x = MKZG_QUOTE(safeZoneX + safeZoneW - MKZG_W(20.1));
            y = MKZG_QUOTE(safeZoneY + safeZoneH - MKZG_H(4.5));
            w = MKZG_QUOTE(MKZG_W(17.6));
            h = MKZG_QUOTE(MKZG_H(3));
            class controls {
                class Background: RscText {
                    idc = -1;
                    x = MKZG_QUOTE(MKZG_W(2.6));
                    y = 0;
                    w = MKZG_QUOTE(MKZG_W(15));
                    h = MKZG_QUOTE(MKZG_H(2.5));
                    colorBackground[] = {0, 0, 0, 0.8};
                };
                class InfoName: RscText {
                    idc = 351;
                    x = MKZG_QUOTE(MKZG_W(2.6));
                    y = MKZG_QUOTE(MKZG_H(0));
                    w = MKZG_QUOTE(MKZG_W(15));
                    h = MKZG_QUOTE(MKZG_H(1.5));
                    sizeEx = MKZG_QUOTE(MKZG_H(1.5));
                };
                class InfoAuthor: RscText {
                    idc = 352;
                    x = MKZG_QUOTE(MKZG_W(2.6));
                    y = MKZG_QUOTE(MKZG_H(1));
                    w = MKZG_QUOTE(MKZG_W(15));
                    h = MKZG_QUOTE(MKZG_H(1.5));
                    sizeEx = MKZG_QUOTE(MKZG_H(0.8));
                    colorText[] = {1, 1, 1, 0.5};
                };
                class DLCBackground: RscText {
                    idc = 353;
                    x = 0;
                    y = 0;
                    w = MKZG_QUOTE(MKZG_W(2.5));
                    h = MKZG_QUOTE(MKZG_H(2.5));
                    colorBackground[] = {0, 0, 0, 0.5};
                };
                class DLCIcon: RscActivePicture {
                    idc = 354;
                    x = 0;
                    y = 0;
                    w = MKZG_QUOTE(MKZG_W(2.5));
                    h = MKZG_QUOTE(MKZG_H(2.5));
                    color[] = {1, 1, 1, 1};
                    colorActive[] = {1, 1, 1, 1};
                };
            };
        };
        class BackgroundAnimations: RscText {
            idc = 310;
            x = "safeZoneX";
            y = MKZG_QUOTE(safeZoneY + MKZG_H(0.5));
            w = MKZG_QUOTE(MKZG_W(3.5));
            h = MKZG_QUOTE(MKZG_H(2));
            colorBackground[] = {0, 0, 0, 1};
        };
        class ButtonAnimations: RscButtonArsenal {
            idc = 311;
            onButtonClick = "0 call MCCMK_fnc_zgTab";
            text = "\A3\Ui_f\data\GUI\Rsc\RscDisplayGarage\AnimationSources_ca.paa";
            tooltip = "$STR_A3_RscDisplayGarage_tab_AnimationSources";
            x = MKZG_QUOTE(safeZoneX + MKZG_W(0.5));
            y = MKZG_QUOTE(safeZoneY + MKZG_H(0.5));
            w = MKZG_QUOTE(MKZG_W(2));
            h = MKZG_QUOTE(MKZG_H(2));
            colorBackground[] = {0, 0, 0, 0.5};
        };
        class BackgroundTextures: BackgroundAnimations {
            idc = 320;
            y = MKZG_QUOTE(safeZoneY + MKZG_H(2.8));
        };
        class ButtonTextures: ButtonAnimations {
            idc = 321;
            onButtonClick = "1 call MCCMK_fnc_zgTab";
            text = "\A3\Ui_f\data\GUI\Rsc\RscDisplayGarage\TextureSources_ca.paa";
            tooltip = "$STR_A3_RscDisplayGarage_tab_TextureSources";
            y = MKZG_QUOTE(safeZoneY + MKZG_H(2.8));
        };
        class ListBackground: RscText {
            idc = 330;
            x = MKZG_QUOTE(safeZoneX + MKZG_W(3.5));
            y = MKZG_QUOTE(safeZoneY + MKZG_H(0.5));
            w = MKZG_QUOTE(MKZG_W(13));
            h = MKZG_QUOTE(safeZoneH - MKZG_H(2.5));
            colorBackground[] = {0, 0, 0, 0.5};
        };
        class ListFrame: RscFrame {
            idc = 331;
            x = MKZG_QUOTE(safeZoneX + MKZG_W(3.5));
            y = MKZG_QUOTE(safeZoneY + MKZG_H(0.5));
            w = MKZG_QUOTE(MKZG_W(13));
            h = MKZG_QUOTE(safeZoneH - MKZG_H(2.5));
            colorText[] = {0, 0, 0, 1};
        };
        class ListAnimations: RscListBox {
            idc = 312;
            onLBSelChanged = "_this call MCCMK_fnc_zgAnimation";
            x = MKZG_QUOTE(safeZoneX + MKZG_W(3.5));
            y = MKZG_QUOTE(safeZoneY + MKZG_H(0.5));
            w = MKZG_QUOTE(MKZG_W(13));
            h = MKZG_QUOTE(safeZoneH - MKZG_H(2.5));
            sizeEx = MKZG_QUOTE(MKZG_H(1.2));
            colorSelect[] = {1, 1, 1, 1};
            colorSelect2[] = {1, 1, 1, 1};
            colorBackground[] = {0, 0, 0, 0};
            colorSelectBackground[] = {1, 1, 1, 0.5};
            colorSelectBackground2[] = {1, 1, 1, 0.5};
            colorPictureSelected[] = {1, 1, 1, 1};
            colorPictureRightSelected[] = {1, 1, 1, 1};
        };
        class ListTextures: ListAnimations {
            idc = 322;
            onLBSelChanged = "_this call MCCMK_fnc_zgTexture";
        };
        class ListEmpty: RscText {
            idc = 332;
            style = 2;
            text = "$STR_lib_info_na";
            x = MKZG_QUOTE(safeZoneX + MKZG_W(3.5));
            y = MKZG_QUOTE(safeZoneY + MKZG_H(0.5));
            w = MKZG_QUOTE(MKZG_W(13));
            h = MKZG_QUOTE(safeZoneH - MKZG_H(2.5));
            sizeEx = MKZG_QUOTE(MKZG_H(2));
            colorText[] = {1, 1, 1, 0.15};
            shadow = 0;
        };
    };
};

#undef MKZG_QUOTE
#undef MKZG_GW
#undef MKZG_GH
#undef MKZG_W
#undef MKZG_H
