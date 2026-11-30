; HEADER_BLOCK_START
; BambuStudio 01.10.01.50
; model printing time: 2h 38m 12s; total estimated time: 2h 44m 54s
; total layer number: 841
; total filament length [mm] : 28027.93
; total filament volume [cm^3] : 67415.08
; total filament weight [g] : 82.25
; filament_density: 1.22
; filament_diameter: 1.75
; max_z_height: 115.84
; HEADER_BLOCK_END
; CONFIG_BLOCK_START
; accel_to_decel_enable = 0
; accel_to_decel_factor = 50%
; activate_air_filtration = 0
; additional_cooling_fan_speed = 0
; auxiliary_fan = 1
; bed_custom_model = 
; bed_custom_texture = 
; bed_exclude_area = 0x0,18x0,18x28,0x28
; before_layer_change_gcode = 
; best_object_pos = 0.5,0.5
; bottom_shell_layers = 3
; bottom_shell_thickness = 0
; bottom_surface_pattern = monotonic
; bridge_angle = 0
; bridge_flow = 1
; bridge_no_support = 0
; bridge_speed = 50
; brim_object_gap = 0.1
; brim_type = auto_brim
; brim_width = 5
; chamber_temperatures = 0
; change_filament_gcode = M620 S[next_extruder]A\nM204 S9000\n{if toolchange_count > 1 && (z_hop_types[current_extruder] == 0 || z_hop_types[current_extruder] == 3)}\nG17\nG2 Z{z_after_toolchange + 0.4} I0.86 J0.86 P1 F10000 ; spiral lift a little from second lift\n{endif}\nG1 Z{max_layer_z + 3.0} F1200\n\nG1 X70 F21000\nG1 Y245\nG1 Y265 F3000\nM400\nM106 P1 S0\nM106 P2 S0\n{if old_filament_temp > 142 && next_extruder < 255}\nM104 S[old_filament_temp]\n{endif}\n{if long_retractions_when_cut[previous_extruder]}\nM620.11 S1 I[previous_extruder] E-{retraction_distances_when_cut[previous_extruder]} F{old_filament_e_feedrate}\n{else}\nM620.11 S0\n{endif}\nM400\nG1 X90 F3000\nG1 Y255 F4000\nG1 X100 F5000\nG1 X120 F15000\nG1 X20 Y50 F21000\nG1 Y-3\n{if toolchange_count == 2}\n; get travel path for change filament\nM620.1 X[travel_point_1_x] Y[travel_point_1_y] F21000 P0\nM620.1 X[travel_point_2_x] Y[travel_point_2_y] F21000 P1\nM620.1 X[travel_point_3_x] Y[travel_point_3_y] F21000 P2\n{endif}\nM620.1 E F[old_filament_e_feedrate] T{nozzle_temperature_range_high[previous_extruder]}\nT[next_extruder]\nM620.1 E F[new_filament_e_feedrate] T{nozzle_temperature_range_high[next_extruder]}\n\n{if next_extruder < 255}\n{if long_retractions_when_cut[previous_extruder]}\nM620.11 S1 I[previous_extruder] E{retraction_distances_when_cut[previous_extruder]} F{old_filament_e_feedrate}\nM628 S1\nG92 E0\nG1 E{retraction_distances_when_cut[previous_extruder]} F[old_filament_e_feedrate]\nM400\nM629 S1\n{else}\nM620.11 S0\n{endif}\nG92 E0\n{if flush_length_1 > 1}\nM83\n; FLUSH_START\n; always use highest temperature to flush\nM400\n{if filament_type[next_extruder] == "PETG"}\nM109 S260\n{elsif filament_type[next_extruder] == "PVA"}\nM109 S210\n{else}\nM109 S[nozzle_temperature_range_high]\n{endif}\n{if flush_length_1 > 23.7}\nG1 E23.7 F{old_filament_e_feedrate} ; do not need pulsatile flushing for start part\nG1 E{(flush_length_1 - 23.7) * 0.02} F50\nG1 E{(flush_length_1 - 23.7) * 0.23} F{old_filament_e_feedrate}\nG1 E{(flush_length_1 - 23.7) * 0.02} F50\nG1 E{(flush_length_1 - 23.7) * 0.23} F{new_filament_e_feedrate}\nG1 E{(flush_length_1 - 23.7) * 0.02} F50\nG1 E{(flush_length_1 - 23.7) * 0.23} F{new_filament_e_feedrate}\nG1 E{(flush_length_1 - 23.7) * 0.02} F50\nG1 E{(flush_length_1 - 23.7) * 0.23} F{new_filament_e_feedrate}\n{else}\nG1 E{flush_length_1} F{old_filament_e_feedrate}\n{endif}\n; FLUSH_END\nG1 E-[old_retract_length_toolchange] F1800\nG1 E[old_retract_length_toolchange] F300\n{endif}\n\n{if flush_length_2 > 1}\n\nG91\nG1 X3 F12000; move aside to extrude\nG90\nM83\n\n; FLUSH_START\nG1 E{flush_length_2 * 0.18} F{new_filament_e_feedrate}\nG1 E{flush_length_2 * 0.02} F50\nG1 E{flush_length_2 * 0.18} F{new_filament_e_feedrate}\nG1 E{flush_length_2 * 0.02} F50\nG1 E{flush_length_2 * 0.18} F{new_filament_e_feedrate}\nG1 E{flush_length_2 * 0.02} F50\nG1 E{flush_length_2 * 0.18} F{new_filament_e_feedrate}\nG1 E{flush_length_2 * 0.02} F50\nG1 E{flush_length_2 * 0.18} F{new_filament_e_feedrate}\nG1 E{flush_length_2 * 0.02} F50\n; FLUSH_END\nG1 E-[new_retract_length_toolchange] F1800\nG1 E[new_retract_length_toolchange] F300\n{endif}\n\n{if flush_length_3 > 1}\n\nG91\nG1 X3 F12000; move aside to extrude\nG90\nM83\n\n; FLUSH_START\nG1 E{flush_length_3 * 0.18} F{new_filament_e_feedrate}\nG1 E{flush_length_3 * 0.02} F50\nG1 E{flush_length_3 * 0.18} F{new_filament_e_feedrate}\nG1 E{flush_length_3 * 0.02} F50\nG1 E{flush_length_3 * 0.18} F{new_filament_e_feedrate}\nG1 E{flush_length_3 * 0.02} F50\nG1 E{flush_length_3 * 0.18} F{new_filament_e_feedrate}\nG1 E{flush_length_3 * 0.02} F50\nG1 E{flush_length_3 * 0.18} F{new_filament_e_feedrate}\nG1 E{flush_length_3 * 0.02} F50\n; FLUSH_END\nG1 E-[new_retract_length_toolchange] F1800\nG1 E[new_retract_length_toolchange] F300\n{endif}\n\n{if flush_length_4 > 1}\n\nG91\nG1 X3 F12000; move aside to extrude\nG90\nM83\n\n; FLUSH_START\nG1 E{flush_length_4 * 0.18} F{new_filament_e_feedrate}\nG1 E{flush_length_4 * 0.02} F50\nG1 E{flush_length_4 * 0.18} F{new_filament_e_feedrate}\nG1 E{flush_length_4 * 0.02} F50\nG1 E{flush_length_4 * 0.18} F{new_filament_e_feedrate}\nG1 E{flush_length_4 * 0.02} F50\nG1 E{flush_length_4 * 0.18} F{new_filament_e_feedrate}\nG1 E{flush_length_4 * 0.02} F50\nG1 E{flush_length_4 * 0.18} F{new_filament_e_feedrate}\nG1 E{flush_length_4 * 0.02} F50\n; FLUSH_END\n{endif}\n; FLUSH_START\nM400\nM109 S[new_filament_temp]\nG1 E2 F{new_filament_e_feedrate} ;Compensate for filament spillage during waiting temperature\n; FLUSH_END\nM400\nG92 E0\nG1 E-[new_retract_length_toolchange] F1800\nM106 P1 S255\nM400 S3\n\nG1 X70 F5000\nG1 X90 F3000\nG1 Y255 F4000\nG1 X105 F5000\nG1 Y265 F5000\nG1 X70 F10000\nG1 X100 F5000\nG1 X70 F10000\nG1 X100 F5000\n\nG1 X70 F10000\nG1 X80 F15000\nG1 X60\nG1 X80\nG1 X60\nG1 X80 ; shake to put down garbage\nG1 X100 F5000\nG1 X165 F15000; wipe and shake\nG1 Y256 ; move Y to aside, prevent collision\nM400\nG1 Z{max_layer_z + 3.0} F3000\n{if layer_z <= (initial_layer_print_height + 0.001)}\nM204 S[initial_layer_acceleration]\n{else}\nM204 S[default_acceleration]\n{endif}\n{else}\nG1 X[x_after_toolchange] Y[y_after_toolchange] Z[z_after_toolchange] F12000\n{endif}\nM621 S[next_extruder]A\n
; close_fan_the_first_x_layers = 1
; complete_print_exhaust_fan_speed = 70
; cool_plate_temp = 45
; cool_plate_temp_initial_layer = 45
; curr_bed_type = Textured PEI Plate
; default_acceleration = 10000
; default_filament_colour = ""
; default_filament_profile = "Bambu PLA Basic @BBL X1C"
; default_jerk = 0
; default_print_profile = 0.20mm Standard @BBL X1C
; deretraction_speed = 30
; detect_narrow_internal_solid_infill = 1
; detect_overhang_wall = 1
; detect_thin_wall = 0
; different_settings_to_system = enable_support;sparse_infill_density;sparse_infill_pattern;support_on_build_plate_only;;
; draft_shield = disabled
; during_print_exhaust_fan_speed = 70
; elefant_foot_compensation = 0.15
; enable_arc_fitting = 1
; enable_long_retraction_when_cut = 2
; enable_overhang_bridge_fan = 1
; enable_overhang_speed = 1
; enable_pressure_advance = 0
; enable_prime_tower = 0
; enable_support = 1
; enforce_support_layers = 0
; eng_plate_temp = 0
; eng_plate_temp_initial_layer = 0
; ensure_vertical_shell_thickness = 1
; exclude_object = 1
; extruder_clearance_dist_to_rod = 33
; extruder_clearance_height_to_lid = 90
; extruder_clearance_height_to_rod = 34
; extruder_clearance_max_radius = 68
; extruder_colour = #018001
; extruder_offset = 0x2
; extruder_type = DirectDrive
; fan_cooling_layer_time = 100
; fan_max_speed = 100
; fan_min_speed = 100
; filament_colour = #000000
; filament_cost = 34.99
; filament_density = 1.22
; filament_diameter = 1.75
; filament_end_gcode = "; filament end gcode \nM106 P3 S0\n"
; filament_flow_ratio = 0.98
; filament_ids = GFA50
; filament_is_support = 0
; filament_long_retractions_when_cut = 1
; filament_max_volumetric_speed = 15
; filament_minimal_purge_on_wipe_tower = 15
; filament_notes = 
; filament_retraction_distances_when_cut = 18
; filament_scarf_gap = 15%
; filament_scarf_height = 10%
; filament_scarf_length = 10
; filament_scarf_seam_type = none
; filament_settings_id = "Bambu PLA-CF @BBL X1C"
; filament_shrink = 100%
; filament_soluble = 0
; filament_start_gcode = "; filament start gcode\n{if  (bed_temperature[current_extruder] >55)||(bed_temperature_initial_layer[current_extruder] >55)}M106 P3 S200\n{elsif(bed_temperature[current_extruder] >50)||(bed_temperature_initial_layer[current_extruder] >50)}M106 P3 S150\n{elsif(bed_temperature[current_extruder] >45)||(bed_temperature_initial_layer[current_extruder] >45)}M106 P3 S50\n{endif}\nM142 P1 R35 S40\n{if activate_air_filtration[current_extruder] && support_air_filtration}\nM106 P3 S{during_print_exhaust_fan_speed_num[current_extruder]} \n{endif}"
; filament_type = PLA-CF
; filament_vendor = "Bambu Lab"
; filename_format = {input_filename_base}_{filament_type[0]}_{print_time}.gcode
; filter_out_gap_fill = 0
; first_layer_print_sequence = 0
; flush_into_infill = 0
; flush_into_objects = 0
; flush_into_support = 1
; flush_multiplier = 1
; flush_volumes_matrix = 0
; flush_volumes_vector = 140,140
; full_fan_speed_layer = 0
; fuzzy_skin = none
; fuzzy_skin_point_distance = 0.8
; fuzzy_skin_thickness = 0.3
; gap_infill_speed = 250
; gcode_add_line_number = 0
; gcode_flavor = marlin
; has_scarf_joint_seam = 0
; head_wrap_detect_zone = 
; host_type = octoprint
; hot_plate_temp = 55
; hot_plate_temp_initial_layer = 55
; independent_support_layer_height = 1
; infill_combination = 0
; infill_direction = 45
; infill_jerk = 9
; infill_wall_overlap = 15%
; initial_layer_acceleration = 500
; initial_layer_flow_ratio = 1
; initial_layer_infill_speed = 105
; initial_layer_jerk = 9
; initial_layer_line_width = 0.5
; initial_layer_print_height = 0.2
; initial_layer_speed = 50
; inner_wall_acceleration = 0
; inner_wall_jerk = 9
; inner_wall_line_width = 0.45
; inner_wall_speed = 300
; interface_shells = 0
; internal_bridge_support_thickness = 0.8
; internal_solid_infill_line_width = 0.42
; internal_solid_infill_pattern = zig-zag
; internal_solid_infill_speed = 250
; ironing_direction = 45
; ironing_flow = 10%
; ironing_inset = 0.21
; ironing_pattern = zig-zag
; ironing_spacing = 0.15
; ironing_speed = 30
; ironing_type = no ironing
; is_infill_first = 0
; layer_change_gcode = ; layer num/total_layer_count: {layer_num+1}/[total_layer_count]\nM622.1 S1 ; for prev firware, default turned on\nM1002 judge_flag timelapse_record_flag\nM622 J1\n{if timelapse_type == 0} ; timelapse without wipe tower\nM971 S11 C10 O0\n{elsif timelapse_type == 1} ; timelapse with wipe tower\nG92 E0\nG1 E-[retraction_length] F1800\nG17\nG2 Z{layer_z + 0.4} I0.86 J0.86 P1 F20000 ; spiral lift a little\nG1 X65 Y245 F20000 ; move to safe pos\nG17\nG2 Z{layer_z} I0.86 J0.86 P1 F20000\nG1 Y265 F3000\nM400 P300\nM971 S11 C10 O0\nG92 E0\nG1 E[retraction_length] F300\nG1 X100 F5000\nG1 Y255 F20000\n{endif}\nM623\n; update layer progress\nM73 L{layer_num+1}\nM991 S0 P{layer_num} ;notify layer change
; layer_height = 0.2
; line_width = 0.42
; long_retractions_when_cut = 0
; machine_end_gcode = ;===== date: 20240528 =====================\nM400 ; wait for buffer to clear\nG92 E0 ; zero the extruder\nG1 E-0.8 F1800 ; retract\nG1 Z{max_layer_z + 0.5} F900 ; lower z a little\nG1 X65 Y245 F12000 ; move to safe pos\nG1 Y265 F3000\n\nG1 X65 Y245 F12000\nG1 Y265 F3000\nM140 S0 ; turn off bed\nM106 S0 ; turn off fan\nM106 P2 S0 ; turn off remote part cooling fan\nM106 P3 S0 ; turn off chamber cooling fan\n\nG1 X100 F12000 ; wipe\n; pull back filament to AMS\nM620 S255\nG1 X20 Y50 F12000\nG1 Y-3\nT255\nG1 X65 F12000\nG1 Y265\nG1 X100 F12000 ; wipe\nM621 S255\nM104 S0 ; turn off hotend\n\nM622.1 S1 ; for prev firware, default turned on\nM1002 judge_flag timelapse_record_flag\nM622 J1\n    M400 ; wait all motion done\n    M991 S0 P-1 ;end smooth timelapse at safe pos\n    M400 S3 ;wait for last picture to be taken\nM623; end of "timelapse_record_flag"\n\nM400 ; wait all motion done\nM17 S\nM17 Z0.4 ; lower z motor current to reduce impact if there is something in the bottom\n{if (max_layer_z + 100.0) < 250}\n    G1 Z{max_layer_z + 100.0} F600\n    G1 Z{max_layer_z +98.0}\n{else}\n    G1 Z250 F600\n    G1 Z248\n{endif}\nM400 P100\nM17 R ; restore z current\n\nM220 S100  ; Reset feedrate magnitude\nM201.2 K1.0 ; Reset acc magnitude\nM73.2   R1.0 ;Reset left time magnitude\nM1002 set_gcode_claim_speed_level : 0\n;=====printer finish  sound=========\nM17\nM400 S1\nM1006 S1\nM1006 A0 B20 L100 C37 D20 M40 E42 F20 N60\nM1006 A0 B10 L100 C44 D10 M60 E44 F10 N60\nM1006 A0 B10 L100 C46 D10 M80 E46 F10 N80\nM1006 A44 B20 L100 C39 D20 M60 E48 F20 N60\nM1006 A0 B10 L100 C44 D10 M60 E44 F10 N60\nM1006 A0 B10 L100 C0 D10 M60 E0 F10 N60\nM1006 A0 B10 L100 C39 D10 M60 E39 F10 N60\nM1006 A0 B10 L100 C0 D10 M60 E0 F10 N60\nM1006 A0 B10 L100 C44 D10 M60 E44 F10 N60\nM1006 A0 B10 L100 C0 D10 M60 E0 F10 N60\nM1006 A0 B10 L100 C39 D10 M60 E39 F10 N60\nM1006 A0 B10 L100 C0 D10 M60 E0 F10 N60\nM1006 A0 B10 L100 C48 D10 M60 E44 F10 N100\nM1006 A0 B10 L100 C0 D10 M60 E0 F10  N100\nM1006 A49 B20 L100 C44 D20 M100 E41 F20 N100\nM1006 A0 B20 L100 C0 D20 M60 E0 F20 N100\nM1006 A0 B20 L100 C37 D20 M30 E37 F20 N60\nM1006 W\n\nM17 X0.8 Y0.8 Z0.5 ; lower motor current to 45% power\nM960 S5 P0 ; turn off logo lamp\n
; machine_load_filament_time = 29
; machine_max_acceleration_e = 5000,5000
; machine_max_acceleration_extruding = 20000,20000
; machine_max_acceleration_retracting = 5000,5000
; machine_max_acceleration_travel = 9000,9000
; machine_max_acceleration_x = 20000,20000
; machine_max_acceleration_y = 20000,20000
; machine_max_acceleration_z = 500,200
; machine_max_jerk_e = 2.5,2.5
; machine_max_jerk_x = 9,9
; machine_max_jerk_y = 9,9
; machine_max_jerk_z = 3,3
; machine_max_speed_e = 30,30
; machine_max_speed_x = 500,200
; machine_max_speed_y = 500,200
; machine_max_speed_z = 20,20
; machine_min_extruding_rate = 0,0
; machine_min_travel_rate = 0,0
; machine_pause_gcode = M400 U1
; machine_start_gcode = ;===== machine: X1 ====================\n;===== date: 20240919 ==================\n;===== start printer sound ================\nM17\nM400 S1\nM1006 S1\nM1006 A0 B10 L100 C37 D10 M60 E37 F10 N60\nM1006 A0 B10 L100 C41 D10 M60 E41 F10 N60\nM1006 A0 B10 L100 C44 D10 M60 E44 F10 N60\nM1006 A0 B10 L100 C0 D10 M60 E0 F10 N60\nM1006 A46 B10 L100 C43 D10 M70 E39 F10 N100\nM1006 A0 B10 L100 C0 D10 M60 E0 F10 N100\nM1006 A43 B10 L100 C0 D10 M60 E39 F10 N100\nM1006 A0 B10 L100 C0 D10 M60 E0 F10 N100\nM1006 A41 B10 L100 C0 D10 M100 E41 F10 N100\nM1006 A44 B10 L100 C0 D10 M100 E44 F10 N100\nM1006 A49 B10 L100 C0 D10 M100 E49 F10 N100\nM1006 A0 B10 L100 C0 D10 M100 E0 F10 N100\nM1006 A48 B10 L100 C44 D10 M60 E39 F10 N100\nM1006 A0 B10 L100 C0 D10 M60 E0 F10 N100\nM1006 A44 B10 L100 C0 D10 M90 E39 F10 N100\nM1006 A0 B10 L100 C0 D10 M60 E0 F10 N100\nM1006 A46 B10 L100 C43 D10 M60 E39 F10 N100\nM1006 W\n;===== turn on the HB fan =================\nM104 S75 ;set extruder temp to turn on the HB fan and prevent filament oozing from nozzle\n;===== reset machine status =================\nM290 X40 Y40 Z2.6666666\nG91\nM17 Z0.4 ; lower the z-motor current\nG380 S2 Z30 F300 ; G380 is same as G38; lower the hotbed , to prevent the nozzle is below the hotbed\nG380 S2 Z-25 F300 ;\nG1 Z5 F300;\nG90\nM17 X1.2 Y1.2 Z0.75 ; reset motor current to default\nM960 S5 P1 ; turn on logo lamp\nG90\nM220 S100 ;Reset Feedrate\nM221 S100 ;Reset Flowrate\nM73.2   R1.0 ;Reset left time magnitude\nM1002 set_gcode_claim_speed_level : 5\nM221 X0 Y0 Z0 ; turn off soft endstop to prevent protential logic problem\nG29.1 Z{+0.0} ; clear z-trim value first\nM204 S10000 ; init ACC set to 10m/s^2\n\n;===== heatbed preheat ====================\nM1002 gcode_claim_action : 2\nM140 S[bed_temperature_initial_layer_single] ;set bed temp\nM190 S[bed_temperature_initial_layer_single] ;wait for bed temp\n\n{if scan_first_layer}\n;=========register first layer scan=====\nM977 S1 P60\n{endif}\n\n;=============turn on fans to prevent PLA jamming=================\n{if filament_type[initial_no_support_extruder]=="PLA"}\n    {if (bed_temperature[initial_no_support_extruder] >45)||(bed_temperature_initial_layer[initial_no_support_extruder] >45)}\n    M106 P3 S180\n    {endif};Prevent PLA from jamming\n    M142 P1 R35 S40\n{endif}\nM106 P2 S100 ; turn on big fan ,to cool down toolhead\n\n;===== prepare print temperature and material ==========\nM104 S[nozzle_temperature_initial_layer] ;set extruder temp\nG91\nG0 Z10 F1200\nG90\nG28 X\nM975 S1 ; turn on\nG1 X60 F12000\nG1 Y245\nG1 Y265 F3000\nM620 M\nM620 S[initial_no_support_extruder]A   ; switch material if AMS exist\n    M109 S[nozzle_temperature_initial_layer]\n    G1 X120 F12000\n\n    G1 X20 Y50 F12000\n    G1 Y-3\n    T[initial_no_support_extruder]\n    G1 X54 F12000\n    G1 Y265\n    M400\nM621 S[initial_no_support_extruder]A\nM620.1 E F{filament_max_volumetric_speed[initial_no_support_extruder]/2.4053*60} T{nozzle_temperature_range_high[initial_no_support_extruder]}\n\nM412 S1 ; ===turn on filament runout detection===\n\nM109 S250 ;set nozzle to common flush temp\nM106 P1 S0\nG92 E0\nG1 E50 F200\nM400\nM104 S[nozzle_temperature_initial_layer]\nG92 E0\nG1 E50 F200\nM400\nM106 P1 S255\nG92 E0\nG1 E5 F300\nM109 S{nozzle_temperature_initial_layer[initial_no_support_extruder]-20} ; drop nozzle temp, make filament shink a bit\nG92 E0\nG1 E-0.5 F300\n\nG1 X70 F9000\nG1 X76 F15000\nG1 X65 F15000\nG1 X76 F15000\nG1 X65 F15000; shake to put down garbage\nG1 X80 F6000\nG1 X95 F15000\nG1 X80 F15000\nG1 X165 F15000; wipe and shake\nM400\nM106 P1 S0\n;===== prepare print temperature and material end =====\n\n\n;===== wipe nozzle ===============================\nM1002 gcode_claim_action : 14\nM975 S1\nM106 S255\nG1 X65 Y230 F18000\nG1 Y264 F6000\nM109 S{nozzle_temperature_initial_layer[initial_no_support_extruder]-20}\nG1 X100 F18000 ; first wipe mouth\n\nG0 X135 Y253 F20000  ; move to exposed steel surface edge\nG28 Z P0 T300; home z with low precision,permit 300deg temperature\nG29.2 S0 ; turn off ABL\nG0 Z5 F20000\n\nG1 X60 Y265\nG92 E0\nG1 E-0.5 F300 ; retrack more\nG1 X100 F5000; second wipe mouth\nG1 X70 F15000\nG1 X100 F5000\nG1 X70 F15000\nG1 X100 F5000\nG1 X70 F15000\nG1 X100 F5000\nG1 X70 F15000\nG1 X90 F5000\nG0 X128 Y261 Z-1.5 F20000  ; move to exposed steel surface and stop the nozzle\nM104 S140 ; set temp down to heatbed acceptable\nM106 S255 ; turn on fan (G28 has turn off fan)\n\nM221 S; push soft endstop status\nM221 Z0 ;turn off Z axis endstop\nG0 Z0.5 F20000\nG0 X125 Y259.5 Z-1.01\nG0 X131 F211\nG0 X124\nG0 Z0.5 F20000\nG0 X125 Y262.5\nG0 Z-1.01\nG0 X131 F211\nG0 X124\nG0 Z0.5 F20000\nG0 X125 Y260.0\nG0 Z-1.01\nG0 X131 F211\nG0 X124\nG0 Z0.5 F20000\nG0 X125 Y262.0\nG0 Z-1.01\nG0 X131 F211\nG0 X124\nG0 Z0.5 F20000\nG0 X125 Y260.5\nG0 Z-1.01\nG0 X131 F211\nG0 X124\nG0 Z0.5 F20000\nG0 X125 Y261.5\nG0 Z-1.01\nG0 X131 F211\nG0 X124\nG0 Z0.5 F20000\nG0 X125 Y261.0\nG0 Z-1.01\nG0 X131 F211\nG0 X124\nG0 X128\nG2 I0.5 J0 F300\nG2 I0.5 J0 F300\nG2 I0.5 J0 F300\nG2 I0.5 J0 F300\n\nM109 S140 ; wait nozzle temp down to heatbed acceptable\nG2 I0.5 J0 F3000\nG2 I0.5 J0 F3000\nG2 I0.5 J0 F3000\nG2 I0.5 J0 F3000\n\nM221 R; pop softend status\nG1 Z10 F1200\nM400\nG1 Z10\nG1 F30000\nG1 X128 Y128\nG29.2 S1 ; turn on ABL\n;G28 ; home again after hard wipe mouth\nM106 S0 ; turn off fan , too noisy\n;===== wipe nozzle end ================================\n\n;===== check scanner clarity ===========================\nG1 X128 Y128 F24000\nG28 Z P0\nM972 S5 P0\nG1 X230 Y15 F24000\n;===== check scanner clarity end =======================\n\n;===== bed leveling ==================================\nM1002 judge_flag g29_before_print_flag\nM622 J1\n\n    M1002 gcode_claim_action : 1\n    G29 A X{first_layer_print_min[0]} Y{first_layer_print_min[1]} I{first_layer_print_size[0]} J{first_layer_print_size[1]}\n    M400\n    M500 ; save cali data\n\nM623\n;===== bed leveling end ================================\n\n;===== home after wipe mouth============================\nM1002 judge_flag g29_before_print_flag\nM622 J0\n\n    M1002 gcode_claim_action : 13\n    G28\n\nM623\n;===== home after wipe mouth end =======================\n\nM975 S1 ; turn on vibration supression\n\n;=============turn on fans to prevent PLA jamming=================\n{if filament_type[initial_no_support_extruder]=="PLA"}\n    {if (bed_temperature[initial_no_support_extruder] >45)||(bed_temperature_initial_layer[initial_no_support_extruder] >45)}\n    M106 P3 S180\n    {endif};Prevent PLA from jamming\n    M142 P1 R35 S40\n{endif}\nM106 P2 S100 ; turn on big fan ,to cool down toolhead\n\nM104 S{nozzle_temperature_initial_layer[initial_no_support_extruder]} ; set extrude temp earlier, to reduce wait time\n\n;===== mech mode fast check============================\nG1 X128 Y128 Z10 F20000\nM400 P200\nM970.3 Q1 A7 B30 C80  H15 K0\nM974 Q1 S2 P0\n\nG1 X128 Y128 Z10 F20000\nM400 P200\nM970.3 Q0 A7 B30 C90 Q0 H15 K0\nM974 Q0 S2 P0\n\nM975 S1\nG1 F30000\nG1 X230 Y15\nG28 X ; re-home XY\n;===== mech mode fast check============================\n\n{if scan_first_layer}\n;start heatbed  scan====================================\nM976 S2 P1\nG90\nG1 X128 Y128 F20000\nM976 S3 P2  ;register void printing detection\n{endif}\n\n;===== nozzle load line ===============================\nM975 S1\nG90\nM83\nT1000\nG1 X18.0 Y1.0 Z0.8 F18000;Move to start position\nM109 S{nozzle_temperature[initial_no_support_extruder]}\nG1 Z0.2\nG0 E2 F300\nG0 X240 E15 F{outer_wall_volumetric_speed/(0.3*0.5)     * 60}\nG0 Y11 E0.700 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\nG0 X239.5\nG0 E0.2\nG0 Y1.5 E0.700\nG0 X231 E0.700 F{outer_wall_volumetric_speed/(0.3*0.5)     * 60}\nM400\n\n;===== for Textured PEI Plate , lower the nozzle as the nozzle was touching topmost of the texture when homing ==\n;curr_bed_type={curr_bed_type}\n{if curr_bed_type=="Textured PEI Plate"}\nG29.1 Z{-0.04} ; for Textured PEI Plate\n{endif}\n\n;===== draw extrinsic para cali paint =================\nM1002 judge_flag extrude_cali_flag\nM622 J1\n\n    M1002 gcode_claim_action : 8\n\n    T1000\n\n    G0 F1200.0 X231 Y15   Z0.2 E0.741\n    G0 F1200.0 X226 Y15   Z0.2 E0.275\n    G0 F1200.0 X226 Y8    Z0.2 E0.384\n    G0 F1200.0 X216 Y8    Z0.2 E0.549\n    G0 F1200.0 X216 Y1.5  Z0.2 E0.357\n\n    G0 X48.0 E12.0 F{outer_wall_volumetric_speed/(0.3*0.5)     * 60}\n    G0 X48.0 Y14 E0.92 F1200.0\n    G0 X35.0 Y6.0 E1.03 F1200.0\n\n    ;=========== extruder cali extrusion ==================\n    T1000\n    M83\n    {if default_acceleration > 0}\n        {if outer_wall_acceleration > 0}\n            M204 S[outer_wall_acceleration]\n        {else}\n            M204 S[default_acceleration]\n        {endif}\n    {endif}\n    G0 X35.000 Y6.000 Z0.300 F30000 E0\n    G1 F1500.000 E0.800\n    M106 S0 ; turn off fan\n    G0 X185.000 E9.35441 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G0 X187 Z0\n    G1 F1500.000 E-0.800\n    G0 Z1\n    G0 X180 Z0.3 F18000\n\n    M900 L1000.0 M1.0\n    M900 K0.040\n    G0 X45.000 F30000\n    G0 Y8.000 F30000\n    G1 F1500.000 E0.800\n    G1 X65.000 E1.24726 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X70.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X75.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X80.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X85.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X90.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X95.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X100.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X105.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X110.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X115.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X120.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X125.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X130.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X135.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X140.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X145.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X150.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X155.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X160.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X165.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X170.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X175.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X180.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 F1500.000 E-0.800\n    G1 X183 Z0.15 F30000\n    G1 X185\n    G1 Z1.0\n    G0 Y6.000 F30000 ; move y to clear pos\n    G1 Z0.3\n    M400\n\n    G0 X45.000 F30000\n    M900 K0.020\n    G0 X45.000 F30000\n    G0 Y10.000 F30000\n    G1 F1500.000 E0.800\n    G1 X65.000 E1.24726 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X70.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X75.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X80.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X85.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X90.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X95.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X100.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X105.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X110.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X115.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X120.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X125.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X130.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X135.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X140.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X145.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X150.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X155.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X160.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X165.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X170.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X175.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X180.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 F1500.000 E-0.800\n    G1 X183 Z0.15 F30000\n    G1 X185\n    G1 Z1.0\n    G0 Y6.000 F30000 ; move y to clear pos\n    G1 Z0.3\n    M400\n\n    G0 X45.000 F30000\n    M900 K0.000\n    G0 X45.000 F30000\n    G0 Y12.000 F30000\n    G1 F1500.000 E0.800\n    G1 X65.000 E1.24726 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X70.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X75.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X80.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X85.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X90.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X95.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X100.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X105.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X110.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X115.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X120.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X125.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X130.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X135.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X140.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X145.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X150.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X155.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X160.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X165.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X170.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X175.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X180.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 F1500.000 E-0.800\n    G1 X183 Z0.15 F30000\n    G1 X185\n    G1 Z1.0\n    G0 Y6.000 F30000 ; move y to clear pos\n    G1 Z0.3\n\n    G0 X45.000 F30000 ; move to start point\n\nM623 ; end of "draw extrinsic para cali paint"\n\n\nM1002 judge_flag extrude_cali_flag\nM622 J0\n    G0 X231 Y1.5 F30000\n    G0 X18 E14.3 F{outer_wall_volumetric_speed/(0.3*0.5)     * 60}\nM623\n\nM104 S140\n\n\n;=========== laser and rgb calibration ===========\nM400\nM18 E\nM500 R\n\nM973 S3 P14\n\nG1 X120 Y1.0 Z0.3 F18000.0;Move to first extrude line pos\nT1100\nG1 X235.0 Y1.0 Z0.3 F18000.0;Move to first extrude line pos\nM400 P100\nM960 S1 P1\nM400 P100\nM973 S6 P0; use auto exposure for horizontal laser by xcam\nM960 S0 P0\n\nG1 X240.0 Y6.0 Z0.3 F18000.0;Move to vertical extrude line pos\nM960 S2 P1\nM400 P100\nM973 S6 P1; use auto exposure for vertical laser by xcam\nM960 S0 P0\n\n;=========== handeye calibration ======================\nM1002 judge_flag extrude_cali_flag\nM622 J1\n\n    M973 S3 P1 ; camera start stream\n    M400 P500\n    M973 S1\n    G0 F6000 X228.500 Y4.500 Z0.000\n    M960 S0 P1\n    M973 S1\n    M400 P800\n    M971 S6 P0\n    M973 S2 P0\n    M400 P500\n    G0 Z0.000 F12000\n    M960 S0 P0\n    M960 S1 P1\n    G0 X221.00 Y4.50\n    M400 P200\n    M971 S5 P1\n    M973 S2 P1\n    M400 P500\n    M960 S0 P0\n    M960 S2 P1\n    G0 X228.5 Y11.0\n    M400 P200\n    M971 S5 P3\n    G0 Z0.500 F12000\n    M960 S0 P0\n    M960 S2 P1\n    G0 X228.5 Y11.0\n    M400 P200\n    M971 S5 P4\n    M973 S2 P0\n    M400 P500\n    M960 S0 P0\n    M960 S1 P1\n    G0 X221.00 Y4.50\n    M400 P500\n    M971 S5 P2\n    M963 S1\n    M400 P1500\n    M964\n    T1100\n    G0 F6000 X228.500 Y4.500 Z0.000\n    M960 S0 P1\n    M973 S1\n    M400 P800\n    M971 S6 P0\n    M973 S2 P0\n    M400 P500\n    G0 Z0.000 F12000\n    M960 S0 P0\n    M960 S1 P1\n    G0 X221.00 Y4.50\n    M400 P200\n    M971 S5 P1\n    M973 S2 P1\n    M400 P500\n    M960 S0 P0\n    M960 S2 P1\n    G0 X228.5 Y11.0\n    M400 P200\n    M971 S5 P3\n    G0 Z0.500 F12000\n    M960 S0 P0\n    M960 S2 P1\n    G0 X228.5 Y11.0\n    M400 P200\n    M971 S5 P4\n    M973 S2 P0\n    M400 P500\n    M960 S0 P0\n    M960 S1 P1\n    G0 X221.00 Y4.50\n    M400 P500\n    M971 S5 P2\n    M963 S1\n    M400 P1500\n    M964\n    T1100\n    G1 Z3 F3000\n\n    M400\n    M500 ; save cali data\n\n    M104 S{nozzle_temperature[initial_no_support_extruder]} ; rise nozzle temp now ,to reduce temp waiting time.\n\n    T1100\n    M400 P400\n    M960 S0 P0\n    G0 F30000.000 Y10.000 X65.000 Z0.000\n    M400 P400\n    M960 S1 P1\n    M400 P50\n\n    M969 S1 N3 A2000\n    G0 F360.000 X181.000 Z0.000\n    M980.3 A70.000 B{outer_wall_volumetric_speed/(1.75*1.75/4*3.14)*60/4} C5.000 D{outer_wall_volumetric_speed/(1.75*1.75/4*3.14)*60} E5.000 F175.000 H1.000 I0.000 J0.020 K0.040\n    M400 P100\n    G0 F20000\n    G0 Z1 ; rise nozzle up\n    T1000 ; change to nozzle space\n    G0 X45.000 Y4.000 F30000 ; move to test line pos\n    M969 S0 ; turn off scanning\n    M960 S0 P0\n\n\n    G1 Z2 F20000\n    T1000\n    G0 X45.000 Y4.000 F30000 E0\n    M109 S{nozzle_temperature[initial_no_support_extruder]}\n    G0 Z0.3\n    G1 F1500.000 E3.600\n    G1 X65.000 E1.24726 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X70.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X75.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X80.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X85.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X90.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X95.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X100.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X105.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X110.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X115.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X120.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X125.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X130.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X135.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n\n    ; see if extrude cali success, if not ,use default value\n    M1002 judge_last_extrude_cali_success\n    M622 J0\n        M400\n        M900 K0.02 M{outer_wall_volumetric_speed/(1.75*1.75/4*3.14)*0.02}\n    M623\n\n    G1 X140.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X145.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X150.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X155.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X160.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X165.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X170.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X175.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X180.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X185.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X190.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X195.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X200.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X205.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X210.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X215.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    G1 X220.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)/ 4 * 60}\n    G1 X225.000 E0.31181 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\n    M973 S4\n\nM623\n\n;========turn off light and wait extrude temperature =============\nM1002 gcode_claim_action : 0\nM973 S4 ; turn off scanner\nM400 ; wait all motion done before implement the emprical L parameters\n;M900 L500.0 ; Empirical parameters\nM109 S[nozzle_temperature_initial_layer]\nM960 S1 P0 ; turn off laser\nM960 S2 P0 ; turn off laser\nM106 S0 ; turn off fan\nM106 P2 S0 ; turn off big fan\nM106 P3 S0 ; turn off chamber fan\n\nM975 S1 ; turn on mech mode supression\nG90\nM83\nT1000\n;===== purge line to wipe the nozzle ============================\nG1 E{-retraction_length[initial_no_support_extruder]} F1800\nG1 X18.0 Y2.5 Z0.8 F18000.0;Move to start position\nG1 E{retraction_length[initial_no_support_extruder]} F1800\nM109 S{nozzle_temperature_initial_layer[initial_no_support_extruder]}\nG1 Z0.2\nG0 X239 E15 F{outer_wall_volumetric_speed/(0.3*0.5)    * 60}\nG0 Y12 E0.7 F{outer_wall_volumetric_speed/(0.3*0.5)/4* 60}\n
; machine_unload_filament_time = 28
; max_bridge_length = 0
; max_layer_height = 0.28
; max_travel_detour_distance = 0
; min_bead_width = 85%
; min_feature_size = 25%
; min_layer_height = 0.08
; minimum_sparse_infill_area = 15
; mmu_segmented_region_interlocking_depth = 0
; mmu_segmented_region_max_width = 0
; nozzle_diameter = 0.4
; nozzle_height = 4.2
; nozzle_temperature = 230
; nozzle_temperature_initial_layer = 230
; nozzle_temperature_range_high = 250
; nozzle_temperature_range_low = 210
; nozzle_type = hardened_steel
; nozzle_volume = 107
; only_one_wall_first_layer = 0
; ooze_prevention = 0
; other_layers_print_sequence = 0
; other_layers_print_sequence_nums = 0
; outer_wall_acceleration = 5000
; outer_wall_jerk = 9
; outer_wall_line_width = 0.42
; outer_wall_speed = 200
; overhang_1_4_speed = 0
; overhang_2_4_speed = 50
; overhang_3_4_speed = 30
; overhang_4_4_speed = 10
; overhang_fan_speed = 100
; overhang_fan_threshold = 50%
; overhang_threshold_participating_cooling = 95%
; overhang_totally_speed = 50
; post_process = 
; precise_z_height = 0
; pressure_advance = 0.02
; prime_tower_brim_width = 3
; prime_tower_width = 35
; prime_volume = 45
; print_compatible_printers = "Bambu Lab X1 Carbon 0.4 nozzle";"Bambu Lab X1 0.4 nozzle";"Bambu Lab P1S 0.4 nozzle";"Bambu Lab X1E 0.4 nozzle"
; print_flow_ratio = 1
; print_sequence = by layer
; print_settings_id = 0.20mm Standard @BBL X1C
; printable_area = 0x0,256x0,256x256,0x256
; printable_height = 250
; printer_model = Bambu Lab X1 Carbon
; printer_notes = 
; printer_settings_id = Bambu Lab X1 Carbon 0.4 nozzle
; printer_structure = corexy
; printer_technology = FFF
; printer_variant = 0.4
; printhost_authorization_type = key
; printhost_ssl_ignore_revoke = 0
; printing_by_object_gcode = 
; process_notes = 
; raft_contact_distance = 0.1
; raft_expansion = 1.5
; raft_first_layer_density = 90%
; raft_first_layer_expansion = 2
; raft_layers = 0
; reduce_crossing_wall = 0
; reduce_fan_stop_start_freq = 1
; reduce_infill_retraction = 1
; required_nozzle_HRC = 40
; resolution = 0.012
; retract_before_wipe = 0%
; retract_length_toolchange = 2
; retract_lift_above = 0
; retract_lift_below = 249
; retract_restart_extra = 0
; retract_restart_extra_toolchange = 0
; retract_when_changing_layer = 1
; retraction_distances_when_cut = 18
; retraction_length = 0.8
; retraction_minimum_travel = 1
; retraction_speed = 30
; role_base_wipe_speed = 1
; scan_first_layer = 1
; scarf_angle_threshold = 155
; seam_gap = 15%
; seam_position = aligned
; seam_slope_conditional = 1
; seam_slope_entire_loop = 0
; seam_slope_inner_walls = 1
; seam_slope_steps = 10
; silent_mode = 0
; single_extruder_multi_material = 1
; skirt_distance = 2
; skirt_height = 1
; skirt_loops = 0
; slice_closing_radius = 0.049
; slicing_mode = regular
; slow_down_for_layer_cooling = 1
; slow_down_layer_time = 8
; slow_down_min_speed = 20
; small_perimeter_speed = 50%
; small_perimeter_threshold = 0
; smooth_coefficient = 150
; smooth_speed_discontinuity_area = 1
; solid_infill_filament = 1
; sparse_infill_acceleration = 100%
; sparse_infill_anchor = 400%
; sparse_infill_anchor_max = 20
; sparse_infill_density = 10%
; sparse_infill_filament = 1
; sparse_infill_line_width = 0.45
; sparse_infill_pattern = cubic
; sparse_infill_speed = 270
; spiral_mode = 0
; spiral_mode_max_xy_smoothing = 200%
; spiral_mode_smooth = 0
; standby_temperature_delta = -5
; start_end_points = 30x-3,54x245
; supertack_plate_temp = 50
; supertack_plate_temp_initial_layer = 50
; support_air_filtration = 0
; support_angle = 0
; support_base_pattern = default
; support_base_pattern_spacing = 2.5
; support_bottom_interface_spacing = 0.5
; support_bottom_z_distance = 0.2
; support_chamber_temp_control = 0
; support_critical_regions_only = 0
; support_expansion = 0
; support_filament = 0
; support_interface_bottom_layers = 2
; support_interface_filament = 0
; support_interface_loop_pattern = 0
; support_interface_not_for_body = 1
; support_interface_pattern = auto
; support_interface_spacing = 0.5
; support_interface_speed = 80
; support_interface_top_layers = 2
; support_line_width = 0.42
; support_object_first_layer_gap = 0.2
; support_object_xy_distance = 0.35
; support_on_build_plate_only = 1
; support_remove_small_overhang = 1
; support_speed = 150
; support_style = default
; support_threshold_angle = 30
; support_top_z_distance = 0.2
; support_type = normal(auto)
; temperature_vitrification = 45
; template_custom_gcode = 
; textured_plate_temp = 55
; textured_plate_temp_initial_layer = 55
; thick_bridges = 0
; thumbnail_size = 50x50
; time_lapse_gcode = 
; timelapse_type = 0
; top_area_threshold = 100%
; top_one_wall_type = all top
; top_shell_layers = 5
; top_shell_thickness = 1
; top_solid_infill_flow_ratio = 1
; top_surface_acceleration = 2000
; top_surface_jerk = 9
; top_surface_line_width = 0.42
; top_surface_pattern = monotonicline
; top_surface_speed = 200
; travel_jerk = 9
; travel_speed = 500
; travel_speed_z = 0
; tree_support_branch_angle = 45
; tree_support_branch_diameter = 2
; tree_support_branch_diameter_angle = 5
; tree_support_branch_distance = 5
; tree_support_wall_count = 0
; upward_compatible_machine = "Bambu Lab P1S 0.4 nozzle";"Bambu Lab P1P 0.4 nozzle";"Bambu Lab X1 0.4 nozzle";"Bambu Lab X1E 0.4 nozzle";"Bambu Lab A1 0.4 nozzle"
; use_firmware_retraction = 0
; use_relative_e_distances = 1
; wall_distribution_count = 1
; wall_filament = 1
; wall_generator = classic
; wall_loops = 2
; wall_sequence = inner wall/outer wall
; wall_transition_angle = 10
; wall_transition_filter_deviation = 25%
; wall_transition_length = 100%
; wipe = 1
; wipe_distance = 2
; wipe_speed = 80%
; wipe_tower_no_sparse_layers = 0
; wipe_tower_rotation_angle = 0
; wipe_tower_x = 165
; wipe_tower_y = 250
; xy_contour_compensation = 0
; xy_hole_compensation = 0
; z_hop = 0.4
; z_hop_types = Auto Lift
; CONFIG_BLOCK_END
; --- Ausschnitt Layer 1 ---
; CHANGE_LAYER
; Z_HEIGHT: 0.2
; LAYER_HEIGHT: 0.2
G1 E-.8 F1800
; layer num/total_layer_count: 1/841
M622.1 S1 ; for prev firware, default turned on
M1002 judge_flag timelapse_record_flag
M622 J1
 ; timelapse without wipe tower
M971 S11 C10 O0

M623
; update layer progress
M73 L1
M991 S0 P0 ;notify layer change
M106 S0
M106 P2 S0
M204 S500
G1 X122.951 Y96.395 F30000
G1 Z.4
G1 Z.2
G1 E.8 F1800
; FEATURE: Support interface
; LINE_WIDTH: 0.42
G1 F3000
G1 X122.262 Y96.395 E.02116
G1 X122.262 Y99.273 E.08841
G1 X122.951 Y99.273 E.02116
; WIPE_START
G1 X122.262 Y99.273 E-.26165
G1 X122.262 Y97.961 E-.49835
; WIPE_END
G1 E-.04 F1800
G1 X123.441 Y98.28 Z.6 F30000
G1 Z.2
G1 E.8 F1800
G1 F3000
G1 X124.017 Y98.872 E.02537
G1 X124.017 Y99.273 E.0123
G1 X123.139 Y99.273 E.02695
G1 X123.139 Y96.395 E.08841
G1 X124.017 Y96.395 E.02695
G1 X124.045 Y97.15 E.0232
G3 X124.894 Y97.355 I-.014 J1.921 E.02707
G1 X124.894 Y96.395 E.02947
; WIPE_START
G1 X124.894 Y97.355 E-.36447
G1 X124.401 Y97.182 E-.19823
G1 X124.045 Y97.15 E-.13604
G1 X124.039 Y96.989 E-.06126
; WIPE_END
G1 E-.04 F1800
G1 X129.499 Y91.655 Z.6 F30000
G1 X141.357 Y80.072 Z.6
G1 Z.2
G1 E.8 F1800
; FEATURE: Support
; LINE_WIDTH: 0.5
G1 F3000
G1 X144.234 Y80.072 E.10716
G1 X144.234 Y89.703 E.35872
G1 X138.48 Y89.703 E.21432
G1 X138.48 Y91.58 E.06992
G1 X141.357 Y91.58 E.10716
G1 X141.357 Y94.457 E.10716
G1 X144.234 Y94.457 E.10716
G1 X144.234 Y97.334 E.10716
G1 X147.111 Y97.334 E.10716
G1 X147.111 Y100.211 E.10716
G1 X149.988 Y100.211 E.10716
G1 X149.988 Y103.088 E.10716
G1 X152.865 Y103.088 E.10716
G1 X152.865 Y105.965 E.10716
G1 X155.742 Y105.965 E.10716
G1 X155.742 Y108.842 E.10716
G1 X158.619 Y108.842 E.10716
G1 X158.619 Y111.719 E.10716
G1 X161.497 Y111.719 E.10716
G1 X161.497 Y114.597 E.10716
G1 X163.374 Y114.597 E.06992
G1 X163.374 Y108.842 E.21432
G1 X173.005 Y108.842 E.35872
G1 X173.005 Y111.719 E.10716
G1 X175.882 Y111.719 E.10716
G1 X175.882 Y121.35 E.35872
G1 X166.251 Y121.35 E.35872
G1 X166.251 Y115.596 E.21432
G1 X164.374 Y115.596 E.06992
G1 X164.374 Y129.982 E.5358
G1 X157.62 Y129.982 E.25156
G1 X157.62 Y127.105 E.10716
G1 X157.12 Y127.105 E.01862
G1 X157.12 Y124.728 E.08854
G1 X153.365 Y124.728 E.13984
G1 X153.365 Y125.895 E.04348
G1 X150.698 Y123.228 E.14049
G1 X154.743 Y123.228 E.15064
G1 X154.743 Y118.473 E.17708
G1 X151.866 Y118.473 E.10716
G1 X151.866 Y115.596 E.10716
G1 X148.988 Y115.596 E.10716
G1 X148.988 Y112.719 E.10716
G1 X146.111 Y112.719 E.10716
G1 X146.111 Y109.842 E.10716
G1 X143.234 Y109.842 E.10716
M73 P4 R158
G1 X143.234 Y106.965 E.10716
G1 X140.357 Y106.965 E.10716
G1 X140.357 Y104.088 E.10716
G1 X137.48 Y104.088 E.10716
G1 X137.48 Y101.211 E.10716
G1 X134.603 Y101.211 E.10716
G1 X134.603 Y98.334 E.10716
G1 X131.726 Y98.334 E.10716
G1 X131.726 Y95.457 E.10716
G1 X123.095 Y95.457 E.32148
G1 X123.095 Y85.826 E.35872
G1 X129.849 Y85.826 E.25156
G1 X129.849 Y88.703 E.10716
G1 X134.603 Y88.703 E.17708
G1 X134.603 Y83.948 E.17708
G1 X131.726 Y83.948 E.10716
G1 X131.726 Y77.194 E.25156
G1 X141.357 Y77.194 E.35872
G1 X141.357 Y80.003 E.10461
; WIPE_START
G1 X141.357 Y78.003 E-.76
; WIPE_END
G1 E-.04 F1800
G1 X146.077 Y84.001 Z.6 F30000
G1 X175.309 Y121.145 Z.6
G1 Z.2
G1 E.8 F1800
G1 F3000
G1 X175.309 Y112.131 E.33574
G1 X174.802 Y112.131 E.01892
G1 X174.802 Y120.939 E.32808
G1 X174.294 Y120.939 E.01892
G1 X174.294 Y112.131 E.32808
G1 X173.786 Y112.131 E.01892
G1 X173.786 Y120.939 E.32808
G1 X173.278 Y120.939 E.01892
G1 X173.278 Y112.131 E.32808
G1 X172.77 Y112.131 E.01892
G1 X172.77 Y120.939 E.32808
G1 X172.262 Y120.939 E.01892
G1 X172.262 Y109.254 E.43524
G1 X171.754 Y109.254 E.01892
G1 X171.754 Y120.939 E.43524
G1 X171.246 Y120.939 E.01892
G1 X171.246 Y109.254 E.43524
G1 X170.739 Y109.254 E.01892
G1 X170.739 Y120.939 E.43524
G1 X170.231 Y120.939 E.01892
G1 X170.231 Y109.254 E.43524
G1 X169.723 Y109.254 E.01892
G1 X169.723 Y120.939 E.43524
G1 X169.215 Y120.939 E.01892
G1 X169.215 Y109.254 E.43524
G1 X168.707 Y109.254 E.01892
G1 X168.707 Y120.939 E.43524
G1 X168.199 Y120.939 E.01892
G1 X168.199 Y109.254 E.43524
G1 X167.691 Y109.254 E.01892
G1 X167.691 Y120.939 E.43524
G1 X167.184 Y120.939 E.01892
G1 X167.184 Y109.254 E.43524
G1 X166.676 Y109.254 E.01892
G1 X166.662 Y120.939 E.43524
G1 X166.662 Y115.185 E.21432
G1 X166.168 Y115.185 E.01842
G1 X166.168 Y109.254 E.22092
G1 X165.66 Y109.254 E.01892
G1 X165.66 Y115.185 E.22092
G1 X165.152 Y115.185 E.01892
G1 X165.152 Y109.254 E.22092
G1 X164.644 Y109.254 E.01892
G1 X164.644 Y115.185 E.22092
G1 X164.136 Y115.185 E.01892
G1 X164.136 Y109.254 E.22092
G1 X163.785 Y109.254 E.01308
G1 X163.785 Y115.008 E.21432
G1 X163.628 Y115.008 E.00584
G1 X163.628 Y129.57 E.5424
G1 X163.121 Y129.57 E.01892
G1 X163.121 Y115.008 E.5424
G1 X162.613 Y115.008 E.01892
G1 X162.613 Y129.57 E.5424
G1 X162.105 Y129.57 E.01892
G1 X162.105 Y115.008 E.5424
G1 X161.597 Y115.008 E.01892
G1 X161.597 Y129.57 E.5424
G1 X161.089 Y129.57 E.01892
G1 X161.085 Y112.131 E.64956
G1 X160.581 Y112.131 E.01877
G1 X160.581 Y129.57 E.64956
G1 X160.073 Y129.57 E.01892
G1 X160.073 Y112.131 E.64956
G1 X159.566 Y112.131 E.01892
G1 X159.566 Y129.57 E.64956
G1 X159.058 Y129.57 E.01892
G1 X159.058 Y112.131 E.64956
G1 X158.55 Y112.131 E.01892
G1 X158.55 Y129.57 E.64956
G1 X158.042 Y129.57 E.01892
G1 X158.042 Y109.254 E.75672
G1 X157.534 Y109.254 E.01892
G1 X157.531 Y126.693 E.64956
G1 X157.531 Y124.316 E.08854
G1 X157.026 Y124.316 E.0188
G1 X157.026 Y109.254 E.56102
G1 X156.518 Y109.254 E.01892
G1 X156.518 Y124.316 E.56102
G1 X156.01 Y124.316 E.01892
G1 X156.01 Y109.254 E.56102
G1 X155.503 Y109.254 E.01892
G1 X155.503 Y124.316 E.56102
G1 X154.995 Y124.316 E.01892
G1 X154.995 Y106.377 E.66818
G1 X154.487 Y106.377 E.01892
G1 X154.487 Y118.062 E.43524
G1 X153.979 Y118.062 E.01892
G1 X153.979 Y106.377 E.43524
G1 X153.471 Y106.377 E.01892
G1 X153.471 Y118.062 E.43524
G1 X152.963 Y118.062 E.01892
G1 X152.963 Y106.377 E.43524
G1 X152.455 Y106.377 E.01892
G1 X152.455 Y118.062 E.43524
G1 X152.277 Y118.062 E.00665
G1 X152.277 Y115.185 E.10716
G1 X151.948 Y115.185 E.01227
G1 X151.948 Y103.5 E.43524
G1 X151.44 Y103.5 E.01892
G1 X151.44 Y115.185 E.43524
G1 X150.932 Y115.185 E.01892
G1 X150.932 Y103.5 E.43524
G1 X150.424 Y103.5 E.01892
G1 X150.424 Y115.185 E.43524
G1 X149.916 Y115.185 E.01892
M73 P4 R157
G1 X149.916 Y103.5 E.43524
G1 X149.577 Y103.5 E.01264
G1 X149.577 Y100.623 E.10716
G1 X149.408 Y100.623 E.00628
G1 X149.4 Y115.185 E.5424
G1 X149.4 Y112.308 E.10716
G1 X148.9 Y112.308 E.0186
G1 X148.9 Y100.623 E.43524
G1 X148.392 Y100.623 E.01892
G1 X148.392 Y112.308 E.43524
G1 X147.885 Y112.308 E.01892
G1 X147.885 Y100.623 E.43524
G1 X147.377 Y100.623 E.01892
G1 X147.377 Y112.308 E.43524
G1 X146.869 Y112.308 E.01892
G1 X146.869 Y100.623 E.43524
G1 X146.7 Y100.623 E.0063
G1 X146.7 Y97.745 E.10716
G1 X146.361 Y97.745 E.01262
G1 X146.361 Y109.431 E.43524
G1 X145.853 Y109.431 E.01892
G1 X145.853 Y97.745 E.43524
G1 X145.345 Y97.745 E.01892
G1 X145.345 Y109.431 E.43524
G1 X144.837 Y109.431 E.01892
G1 X144.837 Y97.745 E.43524
G1 X144.33 Y97.745 E.01892
G1 X144.33 Y109.431 E.43524
G1 X143.822 Y109.431 E.01892
G1 X143.822 Y94.868 E.5424
G1 X143.314 Y94.868 E.01892
G1 X143.314 Y106.554 E.43524
G1 X142.806 Y106.554 E.01892
G1 X142.806 Y94.868 E.43524
G1 X142.298 Y94.868 E.01892
G1 X142.298 Y106.554 E.43524
G1 X141.79 Y106.554 E.01892
G1 X141.79 Y94.868 E.43524
G1 X141.282 Y94.868 E.01892
G1 X141.282 Y106.554 E.43524
G1 X140.775 Y106.554 E.01892
G1 X140.775 Y91.991 E.5424
G1 X140.267 Y91.991 E.01892
G1 X140.267 Y103.677 E.43524
G1 X139.759 Y103.677 E.01892
G1 X139.759 Y91.991 E.43524
G1 X139.251 Y91.991 E.01892
G1 X139.251 Y103.677 E.43524
G1 X138.743 Y103.677 E.01892
G1 X138.743 Y91.786 E.4429
; WIPE_START
G1 X138.743 Y93.786 E-.76
; WIPE_END
G1 E-.04 F1800
G1 X142.223 Y100.579 Z.6 F30000
G1 X154.487 Y124.522 Z.6
G1 Z.2
G1 E.8 F1800
G1 F3000
G1 X154.487 Y123.639 E.03288
G1 X153.979 Y123.639 E.01892
G1 X153.979 Y124.316 E.02522
G1 X153.471 Y124.316 E.01892
G1 X153.471 Y123.639 E.02522
G1 X152.963 Y123.639 E.01892
G1 X152.954 Y124.902 E.04703
G1 X152.455 Y124.403 E.02626
G1 X152.455 Y123.639 E.02846
G1 X151.948 Y123.639 E.01892
G1 X151.948 Y124.186 E.02038
; WIPE_START
G1 X151.948 Y123.639 E-.2079
G1 X152.455 Y123.639 E-.19299
G1 X152.455 Y124.403 E-.29036
G1 X152.583 Y124.531 E-.06875
; WIPE_END
G1 E-.04 F1800
G1 X150.732 Y117.127 Z.6 F30000
G1 X143.822 Y89.497 Z.6
G1 Z.2
G1 E.8 F1800
G1 F3000
G1 X143.822 Y80.483 E.33574
G1 X143.314 Y80.483 E.01892
G1 X143.314 Y89.291 E.32808
G1 X142.806 Y89.291 E.01892
G1 X142.806 Y80.483 E.32808
G1 X142.298 Y80.483 E.01892
G1 X142.298 Y89.291 E.32808
G1 X141.79 Y89.291 E.01892
G1 X141.79 Y80.483 E.32808
G1 X141.282 Y80.483 E.01892
G1 X141.282 Y89.291 E.32808
G1 X140.775 Y89.291 E.01892
G1 X140.775 Y77.606 E.43524
G1 X140.267 Y77.606 E.01892
G1 X140.267 Y89.291 E.43524
G1 X139.759 Y89.291 E.01892
G1 X139.759 Y77.606 E.43524
G1 X139.251 Y77.606 E.01892
G1 X139.251 Y89.291 E.43524
G1 X138.743 Y89.291 E.01892
G1 X138.743 Y77.606 E.43524
G1 X138.235 Y77.606 E.01892
G1 X138.235 Y103.677 E.97104
G1 X137.891 Y103.677 E.0128
G1 X137.891 Y100.8 E.10716
G1 X137.727 Y100.8 E.00611
G1 X137.727 Y77.606 E.86388
G1 X137.219 Y77.606 E.01892
G1 X137.219 Y100.8 E.86388
G1 X136.712 Y100.8 E.01892
G1 X136.712 Y77.606 E.86388
G1 X136.204 Y77.606 E.01892
G1 X136.204 Y100.8 E.86388
G1 X135.696 Y100.8 E.01892
G1 X135.696 Y77.606 E.86388
G1 X135.188 Y77.606 E.01892
G1 X135.188 Y100.8 E.86388
G1 X135.014 Y100.8 E.00647
G1 X135.014 Y97.922 E.10716
G1 X134.68 Y97.922 E.01245
G1 X134.68 Y89.114 E.32808
G1 X134.172 Y89.114 E.01892
G1 X134.172 Y97.922 E.32808
G1 X133.664 Y97.922 E.01892
G1 X133.664 Y89.114 E.32808
G1 X133.157 Y89.114 E.01892
G1 X133.157 Y97.922 E.32808
G1 X132.649 Y97.922 E.01892
G1 X132.649 Y89.114 E.32808
G1 X132.141 Y89.114 E.01892
G1 X132.137 Y97.922 E.32808
G1 X132.137 Y95.045 E.10716
G1 X131.633 Y95.045 E.01879
G1 X131.633 Y89.114 E.22092
G1 X131.125 Y89.114 E.01892
G1 X131.125 Y95.045 E.22092
G1 X130.617 Y95.045 E.01892
G1 X130.617 Y89.114 E.22092
G1 X130.109 Y89.114 E.01892
G1 X130.109 Y95.045 E.22092
G1 X129.601 Y95.045 E.01892
G1 X129.601 Y89.114 E.22092
G1 X129.437 Y89.114 E.00611
G1 X129.437 Y86.237 E.10716
G1 X129.094 Y86.237 E.0128
G1 X129.094 Y95.045 E.32808
G1 X128.586 Y95.045 E.01892
G1 X128.586 Y86.237 E.32808
G1 X128.078 Y86.237 E.01892
G1 X128.078 Y95.045 E.32808
G1 X127.57 Y95.045 E.01892
G1 X127.57 Y86.237 E.32808
G1 X127.062 Y86.237 E.01892
G1 X127.062 Y95.045 E.32808
G1 X126.554 Y95.045 E.01892
G1 X126.554 Y86.237 E.32808
G1 X126.046 Y86.237 E.01892
G1 X126.046 Y95.045 E.32808
G1 X125.539 Y95.045 E.01892
G1 X125.539 Y86.237 E.32808
G1 X125.031 Y86.237 E.01892
G1 X125.031 Y95.045 E.32808
G1 X124.523 Y95.045 E.01892
G1 X124.523 Y86.237 E.32808
G1 X124.015 Y86.237 E.01892
G1 X124.015 Y95.045 E.32808
G1 X123.507 Y95.045 E.01892
G1 X123.507 Y86.031 E.33574
; WIPE_START
G1 X123.507 Y88.031 E-.76
; WIPE_END
G1 E-.04 F1800
G1 X130.633 Y85.296 Z.6 F30000
G1 X134.68 Y83.743 Z.6
G1 Z.2
G1 E.8 F1800
G1 F3000
G1 X134.68 Y77.606 E.22858
G1 X134.172 Y77.606 E.01892
G1 X134.172 Y83.537 E.22092
G1 X133.664 Y83.537 E.01892
G1 X133.664 Y77.606 E.22092
G1 X133.157 Y77.606 E.01892
G1 X133.157 Y83.537 E.22092
G1 X132.649 Y83.537 E.01892
G1 X132.649 Y77.606 E.22092
G1 X132.141 Y77.606 E.01892
G1 X132.141 Y83.743 E.22858
; WIPE_START
G1 X132.141 Y81.743 E-.76
; WIPE_END
G1 E-.04 F1800
G1 X137.376 Y76.189 Z.6 F30000
G1 X149.988 Y62.809 Z.6
G1 Z.2
G1 E.8 F1800
G1 F3000
G1 X152.865 Y62.809 E.10716
G1 X152.865 Y65.686 E.10716
G1 X155.742 Y65.686 E.10716
G1 X155.742 Y68.563 E.10716
G1 X158.619 Y68.563 E.10716
G1 X158.619 Y71.44 E.10716
G1 X161.497 Y71.44 E.10716
G1 X161.497 Y74.317 E.10716
G1 X164.374 Y74.317 E.10716
G1 X164.374 Y77.194 E.10716
G1 X167.251 Y77.194 E.10716
G1 X167.251 Y80.072 E.10716
G1 X170.128 Y80.072 E.10716
G1 X170.128 Y82.949 E.10716
G1 X173.005 Y82.949 E.10716
G1 X173.005 Y85.826 E.10716
G1 X175.882 Y85.826 E.10716
G1 X175.882 Y88.703 E.10716
G1 X178.759 Y88.703 E.10716
G1 X178.759 Y91.58 E.10716
G1 X181.636 Y91.58 E.10716
G1 X181.636 Y94.457 E.10716
G1 X184.513 Y94.457 E.10716
G1 X184.513 Y97.334 E.10716
G1 X187.39 Y97.334 E.10716
G1 X187.39 Y100.211 E.10716
G1 X190.267 Y100.211 E.10716
G1 X190.267 Y109.842 E.35872
G1 X180.636 Y109.842 E.35872
G1 X180.636 Y106.965 E.10716
G1 X177.759 Y106.965 E.10716
G1 X177.759 Y104.088 E.10716
G1 X174.882 Y104.088 E.10716
G1 X174.882 Y101.211 E.10716
G1 X172.005 Y101.211 E.10716
G1 X172.005 Y98.334 E.10716
G1 X169.128 Y98.334 E.10716
G1 X169.128 Y95.457 E.10716
G1 X167.251 Y95.457 E.06992
G1 X167.251 Y98.334 E.10716
G1 X164.374 Y98.334 E.10716
G1 X164.374 Y101.211 E.10716
G1 X154.743 Y101.211 E.35872
G1 X154.743 Y98.334 E.10716
G1 X151.866 Y98.334 E.10716
G1 X151.866 Y85.826 E.46588
G1 X154.743 Y85.826 E.10716
G1 X154.743 Y81.071 E.17708
G1 X151.866 Y81.071 E.10716
G1 X151.866 Y78.194 E.10716
G1 X148.988 Y78.194 E.10716
G1 X148.988 Y75.317 E.10716
G1 X146.111 Y75.317 E.10716
G1 X146.111 Y72.44 E.10716
G1 X143.234 Y72.44 E.10716
G1 X143.234 Y69.563 E.10716
G1 X140.357 Y69.563 E.10716
G1 X140.357 Y59.932 E.35872
G1 X149.988 Y59.932 E.35872
G1 X149.988 Y62.741 E.10461
G1 X189.53 Y109.636 F30000
G1 F3000
G1 X189.53 Y100.623 E.33574
G1 X189.022 Y100.623 E.01892
G1 X189.022 Y109.431 E.32808
G1 X188.514 Y109.431 E.01892
G1 X188.514 Y100.623 E.32808
G1 X188.006 Y100.623 E.01892
G1 X188.006 Y109.431 E.32808
G1 X187.498 Y109.431 E.01892
G1 X187.498 Y100.623 E.32808
G1 X186.99 Y100.623 E.01892
G1 X186.99 Y109.431 E.32808
G1 X186.482 Y109.431 E.01892
G1 X186.482 Y97.745 E.43524
G1 X185.975 Y97.745 E.01892
G1 X185.975 Y109.431 E.43524
G1 X185.467 Y109.431 E.01892
G1 X185.467 Y97.745 E.43524
G1 X184.959 Y97.745 E.01892
G1 X184.959 Y109.431 E.43524
G1 X184.451 Y109.431 E.01892
G1 X184.451 Y97.745 E.43524
G1 X184.102 Y97.745 E.01301
G1 X184.102 Y94.868 E.10716
G1 X183.943 Y94.868 E.00591
G1 X183.943 Y109.431 E.5424
G1 X183.435 Y109.431 E.01892
G1 X183.435 Y94.868 E.5424
G1 X182.927 Y94.868 E.01892
G1 X182.927 Y109.431 E.5424
G1 X182.42 Y109.431 E.01892
G1 X182.42 Y94.868 E.5424
G1 X181.912 Y94.868 E.01892
G1 X181.912 Y109.431 E.5424
G1 X181.404 Y109.431 E.01892
G1 X181.404 Y94.868 E.5424
G1 X181.225 Y94.868 E.00667
G1 X181.225 Y91.991 E.10716
G1 X180.896 Y91.991 E.01225
G1 X180.896 Y106.554 E.5424
G1 X180.388 Y106.554 E.01892
G1 X180.388 Y91.991 E.5424
G1 X179.88 Y91.991 E.01892
G1 X179.88 Y106.554 E.5424
G1 X179.372 Y106.554 E.01892
G1 X179.372 Y91.991 E.5424
G1 X178.864 Y91.991 E.01892
G1 X178.864 Y106.554 E.5424
G1 X178.357 Y106.554 E.01892
G1 X178.348 Y89.114 E.64956
G1 X177.849 Y89.114 E.01858
G1 X177.849 Y103.677 E.5424
G1 X177.341 Y103.677 E.01892
G1 X177.341 Y89.114 E.5424
G1 X176.833 Y89.114 E.01892
G1 X176.833 Y103.677 E.5424
G1 X176.325 Y103.677 E.01892
G1 X176.325 Y89.114 E.5424
G1 X175.817 Y89.114 E.01892
G1 X175.817 Y103.677 E.5424
G1 X175.309 Y103.677 E.01892
G1 X175.309 Y86.237 E.64956
G1 X174.802 Y86.237 E.01892
G1 X174.802 Y100.8 E.5424
G1 X174.294 Y100.8 E.01892
G1 X174.294 Y86.237 E.5424
G1 X173.786 Y86.237 E.01892
G1 X173.786 Y100.8 E.5424
G1 X173.278 Y100.8 E.01892
G1 X173.278 Y86.237 E.5424
G1 X172.77 Y86.237 E.01892
G1 X172.77 Y100.8 E.5424
G1 X172.416 Y100.8 E.01317
G1 X172.416 Y97.922 E.10716
G1 X172.262 Y97.922 E.00574
G1 X172.262 Y83.36 E.5424
G1 X171.754 Y83.36 E.01892
G1 X171.754 Y97.922 E.5424
G1 X171.246 Y97.922 E.01892
G1 X171.246 Y83.36 E.5424
G1 X170.739 Y83.36 E.01892
G1 X170.739 Y97.922 E.5424
G1 X170.231 Y97.922 E.01892
G1 X170.231 Y83.36 E.5424
G1 X169.723 Y83.36 E.01892
G1 X169.723 Y97.922 E.5424
G1 X169.539 Y97.922 E.00684
G1 X169.539 Y95.045 E.10716
G1 X169.215 Y95.045 E.01208
G1 X169.215 Y80.483 E.5424
G1 X168.707 Y80.483 E.01892
G1 X168.707 Y95.045 E.5424
G1 X168.199 Y95.045 E.01892
G1 X168.199 Y80.483 E.5424
G1 X167.691 Y80.483 E.01892
G1 X167.691 Y95.045 E.5424
G1 X167.184 Y95.045 E.01892
G1 X167.184 Y80.483 E.5424
G1 X166.839 Y80.483 E.01282
G1 X166.839 Y77.606 E.10716
G1 X166.676 Y77.606 E.0061
G1 X166.676 Y97.922 E.75672
G1 X166.168 Y97.922 E.01892
G1 X166.168 Y77.606 E.75672
G1 X165.66 Y77.606 E.01892
G1 X165.66 Y97.922 E.75672
G1 X165.152 Y97.922 E.01892
G1 X165.152 Y77.606 E.75672
G1 X164.644 Y77.606 E.01892
G1 X164.644 Y97.922 E.75672
G1 X164.136 Y97.922 E.01892
G1 X164.136 Y77.606 E.75672
G1 X163.962 Y77.606 E.00648
G1 X163.962 Y74.729 E.10716
G1 X163.628 Y74.729 E.01243
G1 X163.628 Y100.8 E.97104
G1 X163.121 Y100.8 E.01892
G1 X163.121 Y74.729 E.97104
G1 X162.613 Y74.729 E.01892
G1 X162.613 Y100.8 E.97104
G1 X162.105 Y100.8 E.01892
G1 X162.105 Y74.729 E.97104
G1 X161.597 Y74.729 E.01892
G1 X161.597 Y100.8 E.97104
G1 X161.089 Y100.8 E.01892
G1 X161.085 Y71.852 E1.0782
G1 X160.581 Y71.852 E.01877
G1 X160.581 Y100.8 E1.0782
G1 X160.073 Y100.8 E.01892
G1 X160.073 Y71.852 E1.0782
G1 X159.566 Y71.852 E.01892
G1 X159.566 Y100.8 E1.0782
G1 X159.058 Y100.8 E.01892
G1 X159.058 Y71.852 E1.0782
G1 X158.55 Y71.852 E.01892
G1 X158.55 Y100.8 E1.0782
G1 X158.042 Y100.8 E.01892
G1 X158.042 Y68.975 E1.18536
G1 X157.534 Y68.975 E.01892
G1 X157.534 Y100.8 E1.18536
G1 X157.026 Y100.8 E.01892
G1 X157.026 Y68.975 E1.18536
G1 X156.518 Y68.975 E.01892
G1 X156.518 Y100.8 E1.18536
G1 X156.01 Y100.8 E.01892
M73 P4 R156
G1 X156.01 Y68.975 E1.18536
G1 X155.503 Y68.975 E.01892
G1 X155.503 Y100.8 E1.18536
G1 X155.154 Y100.8 E.01299
G1 X155.154 Y97.922 E.10716
G1 X154.995 Y97.922 E.00593
G1 X154.995 Y66.098 E1.18536
G1 X154.487 Y66.098 E.01892
G1 X154.487 Y80.66 E.5424
G1 X153.979 Y80.66 E.01892
G1 X153.979 Y66.098 E.5424
G1 X153.471 Y66.098 E.01892
G1 X153.471 Y80.66 E.5424
G1 X152.963 Y80.66 E.01892
G1 X152.963 Y66.098 E.5424
G1 X152.455 Y66.098 E.01892
G1 X152.455 Y80.66 E.5424
G1 X152.277 Y80.66 E.00665
G1 X152.277 Y77.783 E.10716
G1 X151.948 Y77.783 E.01227
G1 X151.948 Y63.22 E.5424
G1 X151.44 Y63.22 E.01892
G1 X151.44 Y77.783 E.5424
G1 X150.932 Y77.783 E.01892
G1 X150.932 Y63.22 E.5424
G1 X150.424 Y63.22 E.01892
G1 X150.424 Y77.783 E.5424
G1 X149.916 Y77.783 E.01892
G1 X149.916 Y63.22 E.5424
G1 X149.577 Y63.22 E.01264
G1 X149.577 Y60.343 E.10716
G1 X149.408 Y60.343 E.00628
G1 X149.4 Y77.783 E.64956
G1 X149.4 Y74.906 E.10716
G1 X148.9 Y74.906 E.0186
G1 X148.9 Y60.343 E.5424
G1 X148.393 Y60.343 E.01892
G1 X148.393 Y74.906 E.5424
G1 X147.885 Y74.906 E.01892
G1 X147.885 Y60.343 E.5424
G1 X147.377 Y60.343 E.01892
G1 X147.377 Y74.906 E.5424
G1 X146.869 Y74.906 E.01892
G1 X146.869 Y60.343 E.5424
G1 X146.361 Y60.343 E.01892
G1 X146.361 Y72.029 E.43524
G1 X145.853 Y72.029 E.01892
G1 X145.853 Y60.343 E.43524
G1 X145.345 Y60.343 E.01892
G1 X145.345 Y72.029 E.43524
G1 X144.837 Y72.029 E.01892
G1 X144.837 Y60.343 E.43524
G1 X144.33 Y60.343 E.01892
G1 X144.33 Y72.029 E.43524
G1 X143.822 Y72.029 E.01892
G1 X143.822 Y60.343 E.43524
G1 X143.314 Y60.343 E.01892
G1 X143.314 Y69.152 E.32808
G1 X142.806 Y69.152 E.01892
G1 X142.806 Y60.343 E.32808
G1 X142.298 Y60.343 E.01892
G1 X142.298 Y69.152 E.32808
G1 X141.79 Y69.152 E.01892
G1 X141.79 Y60.343 E.32808
G1 X141.282 Y60.343 E.01892
G1 X141.282 Y69.152 E.32808
G1 X140.775 Y69.152 E.01892
G1 X140.775 Y60.138 E.33574
; WIPE_START
G1 X140.775 Y62.138 E-.76
; WIPE_END
G1 E-.04 F1800
G1 X143.492 Y69.27 Z.6 F30000
G1 X154.487 Y98.128 Z.6
G1 Z.2
G1 E.8 F1800
G1 F3000
G1 X154.487 Y86.237 E.4429
G1 X153.979 Y86.237 E.01892
G1 X153.979 Y97.922 E.43524
G1 X153.471 Y97.922 E.01892
G1 X153.471 Y86.237 E.43524
G1 X152.963 Y86.237 E.01892
G1 X152.963 Y97.922 E.43524
G1 X152.455 Y97.922 E.01892
G1 X152.455 Y86.031 E.4429
; WIPE_START
G1 X152.455 Y88.031 E-.76
; WIPE_END
G1 E-.04 F1800
G1 X152.739 Y95.659 Z.6 F30000
G1 X153.837 Y125.166 Z.6
G1 Z.2
G1 E.8 F1800
; FEATURE: Support interface
; LINE_WIDTH: 0.42
M73 P5 R156
G1 F3000
G1 X153.837 Y126.167 E.03074
G3 X154.232 Y126.849 I-1.345 J1.234 E.02441
G3 X153.842 Y128.17 I-.846 J.469 E.04712
G1 X153.837 Y130.92 E.08451
G1 X154.714 Y130.92 E.02695
; --- Ausschnitt Layer 2 ---
; CHANGE_LAYER
; Z_HEIGHT: 0.4
; LAYER_HEIGHT: 0.2
; WIPE_START
G1 F3000
G1 X126.118 Y99.673 E-.76
; WIPE_END
G1 E-.04 F1800
; layer num/total_layer_count: 2/841
M622.1 S1 ; for prev firware, default turned on
M1002 judge_flag timelapse_record_flag
M622 J1
 ; timelapse without wipe tower
M971 S11 C10 O0

M623
; update layer progress
M73 L2
M991 S0 P1 ;notify layer change
M106 S255
; open powerlost recovery
M1003 S1
M976 S1 P1 ; scan model before printing 2nd layer
M400 P100
G1 E.8
M204 S10000
G1 E-.8
G1 X124.505 Y98.514 Z.6 F30000
G1 Z.4
G1 E.8 F1800
M204 S5000
; LINE_WIDTH: 0.42
G1 F600
G1 X123.985 Y97.994 E.02259
G1 F898.089
G1 X123.945 Y97.952 E.00177
; FEATURE: Overhang wall
; LINE_WIDTH: 0.45
G1 F3000
G1 X123.94 Y97.946 E.00027
G3 X123.89 Y97.802 I.048 J-.097 E.00562
G1 X123.91 Y97.788 E.00079
G3 X124.039 Y97.751 I.171 J.351 E.00448
; FEATURE: Outer wall
; LINE_WIDTH: 0.42
G1 F600
G1 X124.07 Y97.748 E.00095
G1 X124.124 Y97.747 E.00167
G1 F1080
G1 X124.274 Y97.767 E.00463
G1 F1441
G1 X124.431 Y97.808 E.00498
G1 X124.578 Y97.865 E.00486
G3 X124.955 Y98.124 I-.599 J1.274 E.01412
G1 X153.35 Y126.519 E1.23387
G3 X153.539 Y126.761 I-.879 J.88 E.00948
G1 X153.609 Y126.895 E.00465
G1 X153.665 Y127.042 E.00483
G1 F1080
G1 X153.706 Y127.2 E.00502
G1 F600
G1 X153.727 Y127.358 E.00489
G1 F1021.091
G1 X153.722 Y127.436 E.00242
; FEATURE: Overhang wall
; LINE_WIDTH: 0.45
G1 F3000
G3 X153.638 Y127.6 I-.147 J.028 E.00656
G1 X153.62 Y127.594 E.0006
G3 X153.522 Y127.529 I.303 J-.559 E.00394
; FEATURE: Outer wall
; LINE_WIDTH: 0.42
G1 F600
G1 X124.547 Y98.556 E1.25904
M204 S10000
G1 X124.57 Y98.18 F30000
; FEATURE: Gap infill
; LINE_WIDTH: 0.197317
G1 F1441
G1 X124.3 Y97.981 E.00423
G1 X124.291 Y97.995 F30000
; LINE_WIDTH: 0.110058
G1 F1441
G1 X124.895 Y98.341 E.00381
G1 X124.57 Y98.18 F30000
; LINE_WIDTH: 0.244916
G1 F1441
G3 X124.752 Y98.341 I-1.225 J1.563 E.00399
G1 X153.133 Y126.722 E.66066
G3 X153.296 Y126.907 I-1.404 J1.408 E.00406
; LINE_WIDTH: 0.196873
G1 X153.493 Y127.174 E.00416
G1 X153.479 Y127.183 F30000
; LINE_WIDTH: 0.110315
G1 F1441
G1 X153.132 Y126.578 E.00383
; --- Ausschnitt erster Düsenwechsel ---
; filament end gcode 
M106 P3 S0
;===== date: 20240528 =====================
M400 ; wait for buffer to clear
G92 E0 ; zero the extruder
G1 E-0.8 F1800 ; retract
G1 Z116.337 F900 ; lower z a little
G1 X65 Y245 F12000 ; move to safe pos
G1 Y265 F3000

G1 X65 Y245 F12000
G1 Y265 F3000
M140 S0 ; turn off bed
M106 S0 ; turn off fan
M106 P2 S0 ; turn off remote part cooling fan
M106 P3 S0 ; turn off chamber cooling fan

G1 X100 F12000 ; wipe
; pull back filament to AMS
M620 S255
G1 X20 Y50 F12000
G1 Y-3
T255
G1 X65 F12000
G1 Y265
G1 X100 F12000 ; wipe
M621 S255
