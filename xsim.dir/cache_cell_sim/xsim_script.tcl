set_param project.enableReportConfiguration 0
load_feature core
current_fileset
xsim {cache_cell_sim} -autoloadwcfg -tclbatch {xsim_cell_waves.tcl}
