##########################################################################################
cat > 12_24h.ncl << EOF
;-----------------------------------------------------------
;    Phinous Okoth
;    PhD in Meteorology (NUIST)
;    M.Sc. in Meteorology (NUIST)
;    B.Sc. in Meteorology (UoN)
;    Founder and Director of The Nairobi Modelling Centre
;----------------------------------------------------------

; Import total precipiation dataset

 f  = addfile("/media/nwp/PHINOUS/DATA/tp_20231101_20231115.nc","r")
 a = short2flt(f->tp(:,{-10:8.5},{27:45}))
 
 tpa = a*1000*1.35
 copy_VarMeta(a,tpa)
  
 printVarSummary(tpa)
 printMinMax(tpa,0)

;dy3
   kk   = dim_sum_n_Wrap(tpa(61:72,:,:),0)
    kk1   = dim_sum_n_Wrap(tpa(61:84,:,:),0)
 
;dy5
 kk   = dim_sum_n_Wrap(tpa(109:120,:,:),0)
  kk1   = dim_sum_n_Wrap(tpa(109:132,:,:),0)
 
;dy7
 kk   = dim_sum_n_Wrap(tpa(157:168,:,:),0)
  kk1   = dim_sum_n_Wrap(tpa(157:180,:,:),0)

;dy 10
 kk   = dim_sum_n_Wrap(tpa(229:240,:,:),0)
  kk1   = dim_sum_n_Wrap(tpa(229:252,:,:),0)
  
;dy 11
 kk   = dim_sum_n_Wrap(tpa(253:264,:,:),0)
  kk1   = dim_sum_n_Wrap(tpa(253:276,:,:),0)
  
;dy 12
 kk   = dim_sum_n_Wrap(tpa(277:288,:,:),0)
  kk1   = dim_sum_n_Wrap(tpa(277:300,:,:),0)
  
;dy 14
 kk   = dim_sum_n_Wrap(tpa(337:336,:,:),0)
  kk1   = dim_sum_n_Wrap(tpa(337:348,:,:),0)
  
;dy 13
 kk   = dim_sum_n_Wrap(tpa(301:312,:,:),0)
  kk1   = dim_sum_n_Wrap(tpa(301:336,:,:),0)
  
;dy9
 kk   = dim_sum_n_Wrap(tpa(205:216,:,:),0)
  kk1   = dim_sum_n_Wrap(tpa(205:228,:,:),0)
  

;dy3
   kk   = dim_sum_n_Wrap(tpa(61:72,:,:),0)
    kk1   = dim_sum_n_Wrap(tpa(61:84,:,:),0)
    
;dy1
  kk   = dim_sum_n_Wrap(tpa(13:24,:,:),0)
   kk1   = dim_sum_n_Wrap(tpa(13:36,:,:),0)
   
;dy2 
 kk   = dim_sum_n_Wrap(tpa(37:48,:,:),0)
  kk1   = dim_sum_n_Wrap(tpa(37:60,:,:),0)

;dy5
 kk   = dim_sum_n_Wrap(tpa(109:120,:,:),0)
  kk1   = dim_sum_n_Wrap(tpa(109:132,:,:),0)
   
;dy6
 kk   = dim_sum_n_Wrap(tpa(133:144,:,:),0)
  kk1   = dim_sum_n_Wrap(tpa(133:156,:,:),0) 

;dy6
 kk   = dim_sum_n_Wrap(tpa(133:144,:,:),0)
  kk1   = dim_sum_n_Wrap(tpa(133:156,:,:),0)
  
;dy7
 kk   = dim_sum_n_Wrap(tpa(157:168,:,:),0)
  kk1   = dim_sum_n_Wrap(tpa(157:180,:,:),0)

;dy4
 kk   = dim_sum_n_Wrap(tpa(85:96,:,:),0)
  kk1   = dim_sum_n_Wrap(tpa(85:108,:,:),0)

;dy1
  kk   = dim_sum_n_Wrap(tpa(13:24,:,:),0)
   kk1   = dim_sum_n_Wrap(tpa(13:36,:,:),0)  

;dy2 
 kk   = dim_sum_n_Wrap(tpa(37:48,:,:),0)
  kk1   = dim_sum_n_Wrap(tpa(37:60,:,:),0)
  
;dy8
 kk   = dim_sum_n_Wrap(tpa(178:190,:,:),0)
  kk1   = dim_sum_n_Wrap(tpa(178:204,:,:),0) 
  

 printVarSummary(kk)
 printMinMax(kk,0)
 
 ;------------------------------------------------
 ; creat plot
 ;------------------------------------------------

  pltType = "pdf"            
  pltDir  = "./"
  pltName = "ERA5_T+12+24h"
  pltPath = pltDir + pltName 
  wks  = gsn_open_wks(pltType,pltPath)
  plot = new(2,graphic)       
			   
  res                      = True         
  res@gsnDraw              = False        ; don't draw yet
  res@gsnFrame             = False        ; don't advance frame yet
  res@gsnAddCyclic         = False        ; plotted dataa are not cyclic
  res@mpFillOn             = False        ; turn off map fill
  res@mpFillDrawOrder      = "PostDraw"          ; color of land
  res@mpLandFillColor      = "grey"              ; color of land
  res@pmTickMarkDisplayMode       = "Always"
  
  res@cnLevelSelectionMode = "ExplicitLevels"   ; set explicit contour levels
  res@cnLevels    = (/ 1.,4.,10.,20.,30.,40.,70/)   ; set levels           
  res@mpOutlineBoundarySets = "NoBoundaries"
   
     
  ; subset of region interest
  
  res@mpMinLatF    = -10
  res@mpMaxLatF    = 8.5
  res@mpMinLonF    = 27
  res@mpMaxLonF    = 45
  
;  latlon = (/29,-7,43,8/) ;start_lon start_lat end_lon end_lat
  
  res@cnFillOn             = True         ; turn on color fill
  res@cnLinesOn            = False        ; True is default
  res@cnLineLabelsOn       = False            ; turn off line labels
  res@cnInfoLabelOn        = False            ; turn off info label
  
  res@cnFillMode           = "RasterFill"
  res@cnRasterSmoothingOn  = True
  gsn_define_colormap(wks,"WhiteBlueGreenYellowRed")  ; Very beautiful color
  res@lbLabelBarOn         = False        ; turn off individual lb's
  res@lbLabelStride              = 2
  res@lbLabelFontHeightF         = 0.015
  res@pmLabelBarHeightF          = 0.10
  res@lbBoxEndCapStyle           = "TriangleBothEnds"
  res@lbOrientation              = "Horizontal"        ; orientation
  res@pmLabelBarOrthogonalPosF   = 0.1          ; move label bar closer
  
  
  Kenya1 = "/home/nwp/model/Shapefiles/gadm41_KEN_shp/gadm41_KEN_0.shp"
  KENYA2   = "/home/nwp/model/Shapefiles/National_bdry_KNSDI_Line.shp"
  BDI   = "/home/nwp/model/Shapefiles/gadm36_BDI_shp/gadm36_BDI_0.shp"
  RWA   = "/home/nwp/model/Shapefiles/gadm36_RWA_shp/gadm36_RWA_0.shp"
  TZA   = "/home/nwp/model/Shapefiles/gadm36_TZA_shp/gadm36_TZA_0.shp"
  UGA   = "/home/nwp/model/Shapefiles/gadm36_UGA_shp/gadm36_UGA_0.shp"
  SSD   = "/home/nwp/model/Shapefiles/gadm36_SSD_shp/gadm36_SSD_0.shp"
  SOM   = "/home/nwp/model/Shapefiles/gadm36_SOM_shp/gadm36_SOM_0.shp"
  ETH   = "/home/nwp/model/Shapefiles/gadm36_ETH_shp/gadm36_ETH_0.shp" 
  EA_Lakes = "/home/nwp/model/Shapefiles/EA_LAKES/EA_lakes.shp" 
  
  resP                     = True         ; modify the panel plot
  resP@gsnMaximize         = True         ; large format
  resP@gsnFrame            = False
  resP@gsnPanelLabelBar    = True         
;  labels = (/"a)","b)"/)
  resP@gsnPanelMainString = "ERA5"          ; set main title
;  resP@gsnPanelFigureStrings= (/"i)","ii)"/) ; add strings to panel
  resP@amJust   = "TopLeft"

  res@gsnStringFontHeightF = 0.019
  
  res@gsnLeftString    = labels(0)
  res@gsnRightString   = ""		 
  plot(0) =gsn_csm_contour_map(wks,kk,res)
  delete(res@gsnLeftString)
  
  res@gsnLeftString    = labels(1)
  res@gsnRightString   = ""		 
  plot(1) =gsn_csm_contour_map(wks,kk1,res)
  delete(res@gsnLeftString)
  
  lnres                  = True
  lnres@gsLineColor      = "gray37"
  lnres@gsLineThicknessF = 1    
  
  Kenya_id = gsn_add_shapefile_polylines(wks,(/plot(0),plot(1)/),Kenya1,lnres)
  Ken = gsn_add_shapefile_polylines(wks,(/plot(0),plot(1)/),KENYA2,lnres)
  BDI_id = gsn_add_shapefile_polylines(wks,(/plot(0),plot(1)/),BDI,lnres)
  RWA_id = gsn_add_shapefile_polylines(wks,(/plot(0),plot(1)/),RWA,lnres)
  TZ_id = gsn_add_shapefile_polylines(wks,(/plot(0),plot(1)/),TZA,lnres)
  UG_id = gsn_add_shapefile_polylines(wks,(/plot(0),plot(1)/),UGA,lnres)
  SS_id = gsn_add_shapefile_polylines(wks,(/plot(0),plot(1)/),SSD,lnres)
  SO_id = gsn_add_shapefile_polylines(wks,(/plot(0),plot(1)/),SOM,lnres)
  ET_id = gsn_add_shapefile_polylines(wks,(/plot(0),plot(1)/),ETH,lnres)     
  
  
  lnres                  = True
  lnres@gsLineColor      = "royalblue"
  lnres@gsLineThicknessF = 2
  
  gsn_panel(wks,plot,(/2,1/),resP)
  
  frame(wks)

EOF

ncl 12_24h.ncl

cp -f ERA5_T+12+24h.pdf $prod_path/${year}${month}${day1}${hh}/
##################################################################################################
