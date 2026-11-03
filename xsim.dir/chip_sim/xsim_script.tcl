set_param project.enableReportConfiguration 0
load_feature core
current_fileset
xsim {chip_sim} -autoloadwcfg -tclbatch {xsim_waves.tcl}
