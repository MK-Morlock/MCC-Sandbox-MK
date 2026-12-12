class MCCMK_RscButtonRoundTiny: MCC_RscButtonRoundSmall
{
	animTextureNormal = "\mcc_sandbox_mod\data\btn_round_sq_n_ca.paa";
	animTextureDisabled = "\mcc_sandbox_mod\data\btn_round_sq_n_ca.paa";
	animTextureOver = "\mcc_sandbox_mod\data\btn_round_sq_n_ca.paa";
	animTextureFocused = "\mcc_sandbox_mod\data\btn_round_sq_n_ca.paa";
	animTexturePressed = "\mcc_sandbox_mod\data\btn_round_sq_n_ca.paa";
	animTextureDefault = "\mcc_sandbox_mod\data\btn_round_sq_n_ca.paa";
};
class MCCMK_RscTaperBtn: MCC_RscButtonRoundSmall
{
	animTextureNormal = "#(argb,8,8,3)color(0,0,0,0)";
	animTextureDisabled = "#(argb,8,8,3)color(0,0,0,0)";
	animTextureOver = "#(argb,8,8,3)color(0,0,0,0)";
	animTextureFocused = "#(argb,8,8,3)color(0,0,0,0)";
	animTexturePressed = "#(argb,8,8,3)color(0,0,0,0)";
	animTextureDefault = "#(argb,8,8,3)color(0,0,0,0)";
};
#define MCCBTN_S MCC_RscButtonRoundSmall
#define MCCBTN_R MCC_RscButtonRound
#define MCCBTN_T MCCMK_RscButtonRoundTiny
#define MCCTEX "\mcc_sandbox_mod\data\"
#define MCCDLG_NAME ArtilleryDialog
#include "Artillery.hpp"
#undef MCCDLG_NAME
#undef MCCBTN_S
#undef MCCBTN_R
#undef MCCBTN_T
#undef MCCTEX
#define MCCBTN_S MCC_RscButtonRoundSmall3D
#define MCCBTN_R MCC_RscButtonRound3D
#define MCCBTN_T MCC_RscButtonRoundTiny3D
#define MCCTEX "\mcc_sandbox_mod\data\classic\"
#define MCCDLG_NAME ArtilleryDialogButtons
#include "Artillery.hpp"
#undef MCCDLG_NAME
#undef MCCBTN_S
#undef MCCBTN_R
#undef MCCBTN_T
#undef MCCTEX
