set_param project.enableReportConfiguration 0
load_feature core
current_fileset
xsim {cache_test_sim} -autoloadwcfg -tclbatch {xsim_array_waves.tcl}
