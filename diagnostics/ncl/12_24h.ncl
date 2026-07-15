;=============================================================
; ERA5 precipitation verification
; East Africa WRFDA Radiance DA diagnostics
;
; Phinous Okoth Othoo
;=============================================================

begin

;-------------------------------------------------------------
; Input ERA5 precipitation dataset
;-------------------------------------------------------------

era5_file = "../../data/ERA5/tp_20231101_20231115.nc"

if (.not. fileexists(era5_file)) then
  print("ERA5 file not available: " + era5_file)
  print("Skipping ERA5 verification")
  exit
end if

f = addfile(era5_file,"r")

; ERA5 total precipitation
tp = short2flt(f->tp(:,{-10:8.5},{27:45}))


; Convert m to mm
tp = tp * 1000.0 * 1.35


printVarSummary(tp)
printMinMax(tp,0)


;-------------------------------------------------------------
; Forecast verification window
; Change indices according to forecast cycle
;-------------------------------------------------------------

; Example:
; T+12 h rainfall
rain12 = dim_sum_n_Wrap(tp(13:24,:,:),0)

; T+24 h rainfall
rain24 = dim_sum_n_Wrap(tp(13:36,:,:),0)


printVarSummary(rain12)
printVarSummary(rain24)


;-------------------------------------------------------------
; Output
;-------------------------------------------------------------

wks = gsn_open_wks("pdf","ERA5_T+12+24h")


;-------------------------------------------------------------
; Plot resources
;-------------------------------------------------------------

res=True

res@gsnDraw=False
res@gsnFrame=False

res@gsnAddCyclic=False

res@cnFillOn=True
res@cnLinesOn=False
res@cnLineLabelsOn=False
res@cnInfoLabelOn=False


res@cnLevelSelectionMode="ExplicitLevels"
res@cnLevels=(/1,4,10,20,30,40,70/)


res@cnFillMode="RasterFill"
res@cnRasterSmoothingOn=True


res@mpMinLatF=-10
res@mpMaxLatF=8.5
res@mpMinLonF=27
res@mpMaxLonF=45


res@mpOutlineBoundarySets="NoBoundaries"


gsn_define_colormap(wks,"WhiteBlueGreenYellowRed")


;-------------------------------------------------------------
; Panel
;-------------------------------------------------------------

plot=new(2,graphic)


res@gsnLeftString="ERA5 T+12 h precipitation"
plot(0)=gsn_csm_contour_map(wks,rain12,res)


res@gsnLeftString="ERA5 T+24 h precipitation"
plot(1)=gsn_csm_contour_map(wks,rain24,res)



panel=True

panel@gsnMaximize=True
panel@gsnPanelLabelBar=True

panel@gsnPanelMainString="ERA5 precipitation verification"


gsn_panel(wks,plot,(/2,1/),panel)


frame(wks)


end
