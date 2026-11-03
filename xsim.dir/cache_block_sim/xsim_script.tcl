set_param project.enableReportConfiguration 0
load_feature core
current_fileset
xsim {cache_block_sim} -autoloadwcfg -tclbatch {xsim_block_waves.tcl}
