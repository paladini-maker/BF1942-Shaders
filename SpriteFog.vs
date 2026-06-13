; (c) Copyright 2000 - Digital Illusions CE AB, All Rights Reserved
;
;
; @file SpriteFog.vs (oridginally Sprite.nvv)
;
; @author	Marco Hjerpe & Robert Győrvari & Torbjörn Söderman & Henk
; @enhanced	Fixed fog calculation precision and improved visual quality
;

//-------------------- DEFINES --------------------------------------------------------

#define VERTEX_POSITION			v0

#define DIFFUSE					v5
						
#define SPRITE_WH				v7

#define SPRITE_SIN_COS			v8

#define TEX_COORDS				v9

#define R_EYE_DISTANCE			r9

#define VIEW_MATRIX_1			c[0]
#define VIEW_MATRIX_2			c[1]
#define VIEW_MATRIX_3			c[2]
#define VIEW_MATRIX_4			c[3]

#define PROJ_MATRIX_1			c[4]
#define PROJ_MATRIX_2			c[5]
#define PROJ_MATRIX_3			c[6]
#define PROJ_MATRIX_4			c[7]
								
#define CONST					c[8]

#define C_CAMPOS				c[9]

#define FOGDATA					c[10]

vs.1.1

//--- Get delta position (vertex position (world coord)) - (camera pos (world coord))

add r6, VERTEX_POSITION, -C_CAMPOS

//--- Transform by world-view transform. (in this case only View matrix with out transformation) and transposed
//----------- OPTIMIZED STEP 1 ------------------------------------------------

dp3 r0.x, r6, VIEW_MATRIX_1	//X component of all angles don't need the position part (W) here because it is 0,0,0,1 therefor the dp3
dp3 r0.y, r6, VIEW_MATRIX_2 //Y component of all angles
dp3 r0.z, r6, VIEW_MATRIX_3 //Z component of all angles
mov r0.w, CONST.y					//set 1 to w

//--- init some parameters

mov r5.xy, SPRITE_SIN_COS.xy// X=> SIN , Y=> COS
mov r5.z, -SPRITE_SIN_COS.x // -SIN

//-----------Rotate & translate X & Y back to translated sprite origo!---------
//-----------OPTIMIZED STEP 4 -------------------------------------------------

mad r2.xy, SPRITE_WH.yy, r5.zy, r0.xy
mad r0.xy, SPRITE_WH.xx, r5.yx, r2.xy

//
mov oT0, TEX_COORDS

//--- Proj transform. And output pos.

dp4 oPos.x, r0,	PROJ_MATRIX_1
dp4 oPos.y, r0,	PROJ_MATRIX_2
dp4 oPos.z, r0, PROJ_MATRIX_3
dp4 oPos.w, r0, PROJ_MATRIX_4

//--- Output to colors

mov oD0, DIFFUSE

//--- Enhanced Fog calculation with improved precision

; Get distance from camera to eye 
dp3 R_EYE_DISTANCE, r0, r0
rsq R_EYE_DISTANCE, R_EYE_DISTANCE
rcp R_EYE_DISTANCE, R_EYE_DISTANCE

; (fogend -  d ) / (fogend - fogstart) with clamping
add r6.x, FOGDATA.y, - R_EYE_DISTANCE.y
mul r6.x, r6.x, FOGDATA.z

; Clamp fog factor to [0, 1] range for better visual quality
max r6.x, r6.x, CONST.x  ; Min value = 0
min oFog.x, r6.x, CONST.y ; Max value = 1

//-----------------------ASM SOURCE END -----------------------------------------------
// 22 instr (enhanced for better quality)
