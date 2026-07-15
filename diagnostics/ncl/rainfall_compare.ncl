
;--------------------------------------------------------------------------
; Script by PHINOUS OKOTH OTHOO
; The date is the 5th October, 2023... 
; S.H.M.G
;---------------------------------------------------------------------------
; This is a basic NCL template for creating Spatial maps using       |
; WRF data, and attaches shapefile outlines from shapefiles         |
;---------------------------------------------------------------------------
;load "/home/phyn/miniconda3/envs/ncl/lib/ncarg/nclscripts/csm/gsn_code.ncl"
;load "/home/phyn/miniconda3/envs/ncl/lib/ncarg/nclscripts/csm/gsn_csm.ncl"
;load "/home/phyn/miniconda3/envs/ncl/lib/ncarg/nclscripts/wrf/WRFUserARW.ncl"

begin

filenamem  = "../../data/wrf/cntrlwrfout_d02_2023-11-01_12.nc"
filenamen  = "../../data/wrf/gtswrfout_d02_2023-11-01_12.nc"
filenamep  = "../../data/wrf/fywrfout_d02_2023-11-01_12.nc"
filenameq  = "../../data/wrf/enswrfout_d02_2023-11-01_12.nc"

filenameS  = "../../data/wrf/cntrlwrfout_d02_2023-11-02_00.nc"
filenameR  = "../../data/wrf/gtswrfout_d02_2023-11-02_00.nc"
filenameT  = "../../data/wrf/fywrfout_d02_2023-11-02_00.nc"
filenameV  = "../../data/wrf/enswrfout_d02_2023-11-02_00.nc"

   m        = addfile(filenamem,"r")
   n        = addfile(filenamen,"r")
   p        = addfile(filenamep,"r")
   q        = addfile(filenameq,"r")

   s        = addfile(filenameS,"r")
   r        = addfile(filenameR,"r")
   t        = addfile(filenameT,"r")
   v        = addfile(filenameV,"r")
   
   
   wks = gsn_open_wks("pdf","T+24h")

;=====================================================================
;CNTRL

  RAINC1 = m->RAINC(0,:,:)  
  RAINNC1 = m->RAINNC(0,:,:)  
  cnt = RAINC1(:,:) + RAINNC1(:,:) 
 ; cnt = RAINC1(:,:) + RAINNC1(:,:) 
  
;=====================================================================
;GTS

  RAINC1 = n->RAINC(0,:,:)  
  RAINNC1 = n->RAINNC(0,:,:)  
  gts = RAINC1(:,:) + RAINNC1(:,:)
;=====================================================================
;AMS_PREP

  RAINC1 = p->RAINC(0,:,:)  
  RAINNC1 = p->RAINNC(0,:,:)  
  ams = RAINC1(:,:) + RAINNC1(:,:) 
;=====================================================================
;ENS

  RAINC1 = q->RAINC(0,:,:)  
  RAINNC1 = q->RAINNC(0,:,:)  
  ens = RAINC1(:,:) + RAINNC1(:,:) 
;=====================================================================






;RADIANCE









;=====================================================================
;CNTRL

  RAINC1 = s->RAINC(0,:,:)  
  RAINNC1 = s->RAINNC(0,:,:)  
  cnt1 = RAINC1(:,:) + RAINNC1(:,:) 
;=====================================================================
;GTS

  RAINC1 = r->RAINC(0,:,:)  
  RAINNC1 = r->RAINNC(0,:,:)  
  gts1 = RAINC1(:,:) + RAINNC1(:,:)
;=====================================================================
;AMS_PREP

  RAINC1 = t->RAINC(0,:,:)  
  RAINNC1 = t->RAINNC(0,:,:)  
  ams1 = RAINC1(:,:) + RAINNC1(:,:) 
;=====================================================================
;ENS

  RAINC1 = v->RAINC(0,:,:)  
  RAINNC1 = v->RAINNC(0,:,:)  
  ens1 = (RAINC1(:,:) + RAINNC1(:,:))
  
;=====================================================================
;=====================================================================
;ONE
;=====================================================================
;=====================================================================


;  gsn_define_colormap(wks,"BlGrYeOrReVi200")  ; Very beautiful color
;    wks = gsn_open_wks("eps","D1_compare_deepblue")
  gsn_define_colormap(wks,"WhiteBlueGreenYellowRed")  ; Very beautiful color

Kenya1 = "../../data/shapefiles/gadm41_KEN_0.shp"
KENYA2 = "../../data/shapefiles/National_bdry_KNSDI_Line.shp"
BDI = "../../data/shapefiles/gadm36_BDI_0.shp"
RWA = "../../data/shapefiles/gadm36_RWA_0.shp"
TZA = "../../data/shapefiles/gadm36_TZA_0.shp"
UGA = "../../data/shapefiles/gadm36_UGA_0.shp"
SSD = "../../data/shapefiles/gadm36_SSD_0.shp"
SOM = "../../data/shapefiles/gadm36_SOM_0.shp"
ETH = "../../data/shapefiles/gadm36_ETH_0.shp"
EA_Lakes = "../../data/shapefiles/EA_lakes.shp" 
;###################################################################################
;###################################################################################

; Generate maps.
  resm = True
  
  map5 = wrf_map(wks,m,resm)
  map6 = wrf_map(wks,n,resm)
  map7 = wrf_map(wks,p,resm)
  map8 = wrf_map(wks,q,resm)
  
  map9 = wrf_map(wks,s,resm)
  map10 = wrf_map(wks,r,resm)
  map11 = wrf_map(wks,t,resm)
  map12 = wrf_map(wks,v,resm)

;=========================================================================
;Legend resources 

  res   = True 
;  res@cnLevelSelectionMode = "ManualLevels"
  res@InitTime             = False
  res@ValidTime            = False
  res@TimeLabel            = False
  res@Footer               = False
  res@cnLevelSelectionMode = "ExplicitLevels"   ; set explicit contour levels
  res@cnLevels    = (/ 1.,4.,10.,20.,30.,40.,70/)   ; set levels
  res@mpOutlineBoundarySets = "NoBoundaries"
  res@lbLabelBarOn = False
  res@mpMinLatF    = -10
  res@mpMaxLatF    = 8.5
  res@mpMinLonF    = 27
  res@mpMaxLonF    = 45
  res@lbLabelBarOn         = False        ; turn off indivi
  res@lbLabelStride              = 10
  res@lbLabelFontHeightF         = 0.015
  res@pmLabelBarHeightF          = 0.10
  res@mpLandFillColor       = "Background"        ; set to white  
  res@mpPerimOn             = False               ; don't draw box around map
  res@mpGridAndLimbOn       = False               ; Don't draw lat/lon lines.
  res@lbBoxEndCapStyle           = "TriangleBothEnds"
  res@lbOrientation              = "Horizontal"        ; orientation
  res@pmLabelBarOrthogonalPosF   = 0.1          ; move label bar closer
  res@pmTickMarkDisplayMode  = "NoCreate"           ; turn on fancy tickmarks
  res@mpGridAndLimbOn        = False
  res@mpFillOn                    = False        ; turn off gray fill

;=================================================================================
;=================================================================================
  rest              = res
  rest@cnFillOn     = True
  rest@cnLinesOn            = False        ; True is default
  rest@cnLineLabelsOn       = False            ; turn off line labels
  rest@cnInfoLabelOn        = False            ; turn off info label
    rest@gsnRightString   = ""		 
  contour_t1         = wrf_contour(m,wks,cnt,rest)

  resth             = res
  resth@cnFillOn    = True
  contour_th1        = wrf_contour(n,wks,gts,resth)

  resp             = res
  resp@cnFillOn    = True
  contour_p1        = wrf_contour(p,wks,ams,resp)

  resq             = res
  resq@cnFillOn    = True
  contour_q1        = wrf_contour(q,wks,ens,resq) 
;=================================================================================
  
  rest2             = res
  rest2@cnFillOn     = True
  contour_t2         = wrf_contour(s,wks,cnt1,rest2)

  resth2            = res
  resth2@cnFillOn    = True
  contour_th2        = wrf_contour(r,wks,gts1,resth2)

  resp2            = res
  resp2@cnFillOn    = True
  contour_p2        = wrf_contour(t,wks,ams1,resp2)

  resq2            = res
  resq2@cnFillOn    = True
  contour_q2        = wrf_contour(v,wks,ens1,resq2) 
  
  delete(res@gsnLeftString) 
;==============================================================================================
;==============================================================================================

  wrfres           = True
  wrfres@PanelPlot = True      ; Indicate these plots are to be paneled.
  wrfres@gsnDraw   = True      ; Go ahead and draw individual plots.
  wrfres@gsnFrame  = True
  
  wrfres@cnLinesOn            = False        ; True is default
  wrfres@cnLineLabelsOn       = False            ; turn off line labels
  wrfres@cnInfoLabelOn        = False            ; turn off info label
    wrfres@gsnRightString   = ""	
      delete(wrfres@gsnLeftString) 
  
  wrfres@tiMainFont           = 12     ;10 is fancy but not formal. 12 good
  wrfres@tiMainFontHeightF    = 0.018

;=============================================================================================
  
  wrf_map_overlay(wks,map5,(/contour_t1/),wrfres)
  wrf_map_overlay(wks,map6,(/contour_th1/),wrfres)
  wrf_map_overlay(wks,map7,(/contour_p1/),wrfres)
  wrf_map_overlay(wks,map8,(/contour_q1/),wrfres)
  
  wrf_map_overlay(wks,map9,(/contour_t2/),wrfres)
  wrf_map_overlay(wks,map10,(/contour_th2/),wrfres)
  wrf_map_overlay(wks,map11,(/contour_p2/),wrfres)
  wrf_map_overlay(wks,map12,(/contour_q2/),wrfres)
  
  lnres                  = True
  lnres@gsLineColor      = "gray37"
  lnres@gsLineThicknessF = 1  
  Kenya_id = gsn_add_shapefile_polylines(wks,(/map5,map6,map7,map8,map9,map10,map11,map12/),Kenya1,lnres)
  Ken = gsn_add_shapefile_polylines(wks,(/map5,map6,map7,map8,map9,map10,map11,map12/),KENYA2,lnres)
  BDI_id = gsn_add_shapefile_polylines(wks,(/map5,map6,map7,map8,map9,map10,map11,map12/),BDI,lnres)
  RWA_id = gsn_add_shapefile_polylines(wks,(/map5,map6,map7,map8,map9,map10,map11,map12/),RWA,lnres)
  TZ_id = gsn_add_shapefile_polylines(wks,(/map5,map6,map7,map8,map9,map10,map11,map12/),TZA,lnres)
  UG_id = gsn_add_shapefile_polylines(wks,(/map5,map6,map7,map8,map9,map10,map11,map12/),UGA,lnres)
  SS_id = gsn_add_shapefile_polylines(wks,(/map5,map6,map7,map8,map9,map10,map11,map12/),SSD,lnres)
  SO_id = gsn_add_shapefile_polylines(wks,(/map5,map6,map7,map8,map9,map10,map11,map12/),SOM,lnres)
  ET_id = gsn_add_shapefile_polylines(wks,(/map5,map6,map7,map8,map9,map10,map11,map12/),ETH,lnres)
;============================================================================
  
  pnlres = True
  pnlres@gsnPanelMainString = "24hr Rainfall Forecast" 
  pnlres@tiMainFont      = 2
  pnlres@mpOutlineOn          = False    
  
  pnlres@cnLinesOn            = False        ; True is default
  pnlres@cnLineLabelsOn       = False            ; turn off line labels
  pnlres@cnInfoLabelOn        = False            ; turn off info label
  pnlres@gsnRightString   = ""	
  delete(pnlres@gsnLeftString) 
   
  pnlres@gsnPanelLabelBar     = True    
;  pnlres@cnInfoLabelOn       = True    
  pnlres@pmLabelBarWidthF     = 1
  pnlres@pmLabelBarOrthogonalPosF = 0.1 
  pnlres@txFont   = "helvetica"
;  pnlres@gsnPanelFigureStrings = (/"A","B","C","D","E","F","G","H"/)
  
;  pnlres@gsnPanelFigureStrings= (/"a","b","c","d","e","f","g","h"/) ; add strings to panel
  pnlres@amJust   = "TopLeft"
  
  gsn_panel(wks,(/map5,map6,map7,map8,map9,map10,map11,map12/),(/2,4/),pnlres)
    
;&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&& 
;OTHER PLOTS
;&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&

end

